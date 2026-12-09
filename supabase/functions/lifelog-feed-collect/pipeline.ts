// 한 번 실행: 목록 수집 → (필요하면) 취향 갱신 → 쌓인 글 판단 → 오래된 글 정리.

import type { FeedConfig } from "./config.ts";
import {
  type FeedJudge,
  type JudgeInput,
  JudgeUnavailableError,
  loadJudgeImages,
} from "./judges/judge.ts";
import { type FeedSource, PostGoneError } from "./sources/source.ts";
import type { FeedStore, QueuedPost } from "./store.ts";

export type RunReport = {
  collected: number;
  judged: number;
  failed: number;
  gone: number;
  listError: string | null;
  judgeError: string | null;
  tasteUpdated: boolean;
};

export type RunDeps = {
  cfg: FeedConfig;
  sources: FeedSource[];
  judge: FeedJudge;
  store: FeedStore;
  now: () => number;
};

/** 취향 요약은 좋아요가 이만큼은 있어야 만든다. */
export const minLikedForTaste = 3;
const likedForTasteLimit = 50;
const cleanupDays = 14;

const message = (e: unknown) => e instanceof Error ? e.message : String(e);

export async function runOnce(deps: RunDeps): Promise<RunReport> {
  const { cfg, sources, judge, store, now } = deps;
  const startedAt = now();
  const report: RunReport = {
    collected: 0,
    judged: 0,
    failed: 0,
    gone: 0,
    listError: null,
    judgeError: null,
    tasteUpdated: false,
  };
  const listErrors: string[] = [];

  // 1. 소스마다 목록 1쪽
  for (const source of sources) {
    try {
      const items = await source.fetchList(1);
      report.collected += await store.insertNew(items);
    } catch (e) {
      listErrors.push(`${source.id}: ${message(e)}`);
    }
  }
  if (listErrors.length > 0) report.listError = listErrors.join("; ");

  // 2. 취향 갱신(좋아요가 바뀌었고 충분할 때만)
  let judgeAvailable = true;
  try {
    if (await store.tasteNeedsUpdate()) {
      const liked = await store.likedForTaste(likedForTasteLimit);
      if (liked.length >= minLikedForTaste) {
        const summary = await judge.summarizeTaste(
          liked.map((l) => l.judgement),
          liked.map((l) => l.title),
        );
        await store.saveTaste(summary, liked.length);
        report.tasteUpdated = true;
      }
    }
  } catch (e) {
    report.judgeError = `taste: ${message(e)}`;
    if (e instanceof JudgeUnavailableError) judgeAvailable = false;
  }

  // 3. 쌓인 글 판단 — 글마다 한 번씩 불러 중간에 멈춰도 앞 결과는 남는다
  if (judgeAvailable) {
    const taste = await store.tasteSummary();
    const queue = await store.nextToJudge(cfg.judgeBatch, cfg.maxAttempts);
    const byId = new Map(sources.map((s) => [s.id, s]));
    for (const post of queue) {
      if (now() - startedAt >= cfg.timeBudgetMs) break;
      const source = byId.get(post.sourceId);
      if (!source) continue; // 설정에서 빠진 소스의 글은 건드리지 않는다
      const outcome = await judgeOne(post, source, judge, store, taste);
      if (typeof outcome === "object") {
        report.judgeError = outcome.unavailable;
        break; // 남은 글은 손대지 않는다
      }
      report[outcome]++;
    }
  }

  // 4. 오래된 글 정리(실패해도 보고는 돌려준다)
  try {
    await store.cleanup(cleanupDays);
  } catch (e) {
    console.error(`lifelog-feed cleanup failed: ${message(e)}`);
  }

  return report;
}

type Outcome = "judged" | "failed" | "gone" | { unavailable: string };

async function judgeOne(
  post: QueuedPost,
  source: FeedSource,
  judge: FeedJudge,
  store: FeedStore,
  taste: string | null,
): Promise<Outcome> {
  let detail = post.detail;
  if (detail === null) {
    try {
      detail = await source.fetchDetail(post.postNo);
    } catch (e) {
      if (e instanceof PostGoneError) {
        await store.markGone(post);
        return "gone";
      }
      console.error(
        `lifelog-feed detail failed ${post.sourceId}:${post.postNo} (attempt ${
          post.attempts + 1
        }): ${message(e)}`,
      );
      await store.markJudgeFailed(post);
      return "failed";
    }
    await store.saveDetail(post, detail);
  }

  const key = `${post.sourceId}:${post.postNo}`;
  const input: JudgeInput = {
    key,
    title: post.title,
    board: post.board,
    bodyText: detail.bodyText,
    bestComments: detail.bestComments,
    images: judge.usesImages === false ? [] : await loadJudgeImages(
      detail.imageUrls,
      source.imageHeaders,
      source.imageFetch,
    ),
    upvotes: post.upvotes,
    commentCount: post.commentCount,
  };

  let result;
  try {
    result = (await judge.judge([input], taste)).get(key) ?? null;
  } catch (e) {
    if (e instanceof JudgeUnavailableError) {
      return { unavailable: message(e) };
    }
    // 그 밖의 오류는 이 글만 실패로 본다
    console.error(
      `lifelog-feed judge threw on ${key} (attempt ${post.attempts + 1}): ${
        message(e)
      }`,
    );
    result = null;
  }
  if (result === null) {
    console.warn(
      `lifelog-feed judge gave no result key=${key} attempt=${
        post.attempts + 1
      }`,
    );
    await store.markJudgeFailed(post);
    return "failed";
  }
  await store.saveJudgement(post, { ...result, key }, judge.name);
  return "judged";
}

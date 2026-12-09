// 수집 · 판정 결과 저장소. 파이프라인은 FeedStore 만 알고,
// SupabaseFeedStore 는 service_role 키로 lifelog_feed_* 테이블을 얇게 옮긴다.

import type { SupabaseClient } from "@supabase/supabase-js";
import type { RunLease } from "./guard.ts";
import type { Judgement } from "./judges/judge.ts";
import type { Settlement, UsageLedger } from "./judges/usage.ts";
import type { BestComment, ListItem, PostDetail } from "./sources/source.ts";

export type QueuedPost = {
  sourceId: string;
  postNo: number;
  title: string;
  board: string | null;
  /** 목록의 추천 · 댓글 수(rules 판단기 입력) */
  upvotes: number;
  commentCount: number;
  attempts: number;
  detail: PostDetail | null;
};

export interface FeedStore extends UsageLedger {
  /** 이미 있으면 무시한다. 새로 넣은 수. */
  insertNew(items: ListItem[]): Promise<number>;
  /** collected · judge_failed(attempts < maxAttempts), 최신 먼저 */
  nextToJudge(limit: number, maxAttempts: number): Promise<QueuedPost[]>;
  saveDetail(p: QueuedPost, d: PostDetail): Promise<void>;
  markGone(p: QueuedPost): Promise<void>;
  /** status = judged */
  saveJudgement(p: QueuedPost, j: Judgement, judge: string): Promise<void>;
  /** status = judge_failed, attempts + 1 */
  markJudgeFailed(p: QueuedPost): Promise<void>;
  /** 좋아요 반응의 최신 updated_at 이 취향 updated_at 보다 나중인가 */
  tasteNeedsUpdate(): Promise<boolean>;
  /** 좋아요한 판정 글, 최근 좋아요 먼저 */
  likedForTaste(
    limit: number,
  ): Promise<{ judgement: Judgement; title: string }[]>;
  saveTaste(summary: string, likedCount: number): Promise<void>;
  tasteSummary(): Promise<string | null>;
  /** olderThanDays 보다 오래된 글 중 좋아요 · 북마크 없는 것만 지운다. 지운 수. */
  cleanup(olderThanDays: number): Promise<number>;
}

const posts = "lifelog_feed_posts";
const reactions = "lifelog_feed_reactions";
const taste = "lifelog_feed_taste";
const dayMs = 24 * 60 * 60 * 1000;

type PostRow = {
  source_id: string;
  post_no: number;
  title: string;
  board: string | null;
  upvotes: number | null;
  comment_count: number | null;
  attempts: number;
  body_text: string | null;
  image_urls: string[];
  best_comments: BestComment[];
};

const keyOf = (sourceId: string, postNo: number) => `${sourceId}:${postNo}`;

function check<T>(
  res: { data: T; error: { message: string } | null },
  what: string,
): T {
  if (res.error) throw new Error(`${what}: ${res.error.message}`);
  return res.data;
}

export class SupabaseFeedStore implements FeedStore, RunLease {
  constructor(private readonly db: SupabaseClient) {}

  async insertNew(items: ListItem[]): Promise<number> {
    if (items.length === 0) return 0;
    const unique = new Map(
      items.map((i) => [keyOf(i.sourceId, i.postNo), i]),
    );
    const rows = [...unique.values()].map((i) => ({
      source_id: i.sourceId,
      post_no: i.postNo,
      title: i.title,
      board: i.board,
      url: i.url,
      posted_at: i.postedAt,
      upvotes: i.upvotes,
      comment_count: i.commentCount,
      thumbnail_url: i.thumbnailUrl,
    }));
    // on conflict do nothing + returning → 새로 들어간 행만 돌아온다
    const data = check(
      await this.db.from(posts)
        .upsert(rows, {
          onConflict: "source_id,post_no",
          ignoreDuplicates: true,
        })
        .select("post_no"),
      "insertNew",
    );
    return data?.length ?? 0;
  }

  async nextToJudge(limit: number, maxAttempts: number): Promise<QueuedPost[]> {
    if (limit <= 0) return [];
    const data = check(
      await this.db.from(posts)
        .select(
          "source_id,post_no,title,board,upvotes,comment_count,attempts,body_text,image_urls,best_comments",
        )
        .or(
          `status.eq.collected,and(status.eq.judge_failed,attempts.lt.${maxAttempts})`,
        )
        .order("created_at", { ascending: false })
        .order("post_no", { ascending: false })
        .limit(limit),
      "nextToJudge",
    ) as PostRow[];
    return data.map((r) => ({
      sourceId: r.source_id,
      postNo: r.post_no,
      title: r.title,
      board: r.board,
      upvotes: r.upvotes ?? 0,
      commentCount: r.comment_count ?? 0,
      attempts: r.attempts,
      detail: r.body_text === null ? null : {
        bodyText: r.body_text,
        imageUrls: r.image_urls ?? [],
        bestComments: r.best_comments ?? [],
      },
    }));
  }

  private async update(
    p: QueuedPost,
    values: Record<string, unknown>,
    what: string,
  ): Promise<void> {
    check(
      await this.db.from(posts)
        .update(values)
        .eq("source_id", p.sourceId)
        .eq("post_no", p.postNo),
      what,
    );
  }

  saveDetail(p: QueuedPost, d: PostDetail): Promise<void> {
    return this.update(p, {
      body_text: d.bodyText,
      image_urls: d.imageUrls,
      best_comments: d.bestComments,
    }, "saveDetail");
  }

  markGone(p: QueuedPost): Promise<void> {
    return this.update(p, { status: "gone" }, "markGone");
  }

  saveJudgement(p: QueuedPost, j: Judgement, judge: string): Promise<void> {
    return this.update(p, {
      status: "judged",
      funny: j.funny,
      types: j.types,
      tags: j.tags,
      reason: j.reason,
      judge,
      judged_at: new Date().toISOString(),
    }, "saveJudgement");
  }

  markJudgeFailed(p: QueuedPost): Promise<void> {
    return this.update(
      p,
      { status: "judge_failed", attempts: p.attempts + 1 },
      "markJudgeFailed",
    );
  }

  async tasteNeedsUpdate(): Promise<boolean> {
    const liked = check(
      await this.db.from(reactions)
        .select("updated_at")
        .eq("liked", true)
        .order("updated_at", { ascending: false })
        .limit(1),
      "tasteNeedsUpdate(reactions)",
    ) as { updated_at: string }[];
    if (liked.length === 0) return false;
    const t = check(
      await this.db.from(taste).select("updated_at").eq("id", 1).maybeSingle(),
      "tasteNeedsUpdate(taste)",
    ) as { updated_at: string } | null;
    if (t === null) return true;
    return Date.parse(liked[0].updated_at) > Date.parse(t.updated_at);
  }

  async likedForTaste(
    limit: number,
  ): Promise<{ judgement: Judgement; title: string }[]> {
    type Row = {
      source_id: string;
      post_no: number;
      lifelog_feed_posts: {
        title: string;
        status: string;
        funny: number | null;
        types: string[];
        tags: string[];
        reason: string | null;
      } | null;
    };
    const data = check(
      await this.db.from(reactions)
        .select(
          "source_id,post_no,lifelog_feed_posts!inner(title,status,funny,types,tags,reason)",
        )
        .eq("liked", true)
        .eq("lifelog_feed_posts.status", "judged")
        .order("updated_at", { ascending: false })
        .limit(limit),
      "likedForTaste",
    ) as unknown as Row[];
    return data.flatMap((r) => {
      const p = r.lifelog_feed_posts;
      if (p === null || p.funny === null) return [];
      return [{
        title: p.title,
        judgement: {
          key: keyOf(r.source_id, r.post_no),
          funny: p.funny,
          types: p.types,
          tags: p.tags,
          reason: p.reason ?? "",
        },
      }];
    });
  }

  async saveTaste(summary: string, likedCount: number): Promise<void> {
    check(
      await this.db.from(taste)
        .update({
          summary,
          liked_count: likedCount,
          updated_at: new Date().toISOString(),
        })
        .eq("id", 1),
      "saveTaste",
    );
  }

  async tasteSummary(): Promise<string | null> {
    const t = check(
      await this.db.from(taste).select("summary").eq("id", 1).maybeSingle(),
      "tasteSummary",
    ) as { summary: string | null } | null;
    return t?.summary ?? null;
  }

  async reserve(
    model: string,
    postKey: string | null,
    worstCostUsd: number,
    budgetUsd: number,
  ): Promise<number | null> {
    const id = check(
      await this.db.rpc("lifelog_feed_reserve", {
        p_model: model,
        p_post_key: postKey,
        p_worst_cost: worstCostUsd,
        p_budget: budgetUsd,
      }),
      "reserveUsage",
    ) as number | string | null;
    return id === null ? null : Number(id);
  }

  async settle(id: number, s: Settlement): Promise<void> {
    check(
      await this.db.rpc("lifelog_feed_settle", {
        p_id: id,
        p_input_tokens: s.inputTokens,
        p_output_tokens: s.outputTokens,
        p_actual_cost: s.costUsd,
      }),
      "settleUsage",
    );
  }

  async acquireRun(ttlSeconds: number): Promise<string | null> {
    const token = check(
      await this.db.rpc("lifelog_feed_acquire_run", {
        p_ttl_seconds: ttlSeconds,
      }),
      "acquireRun",
    ) as string | null;
    return token ?? null;
  }

  async releaseRun(token: string): Promise<void> {
    check(
      await this.db.rpc("lifelog_feed_release_run", { p_holder: token }),
      "releaseRun",
    );
  }

  async cleanup(olderThanDays: number): Promise<number> {
    const cutoff = new Date(Date.now() - olderThanDays * dayMs).toISOString();
    const old = check(
      await this.db.from(posts)
        .select("source_id,post_no")
        .lt("created_at", cutoff),
      "cleanup(old)",
    ) as { source_id: string; post_no: number }[];
    if (old.length === 0) return 0;

    const oldBySource = new Map<string, number[]>();
    for (const r of old) {
      const list = oldBySource.get(r.source_id) ?? [];
      list.push(r.post_no);
      oldBySource.set(r.source_id, list);
    }
    let n = 0;
    for (const [sourceId, oldNos] of oldBySource) {
      // URL 길이를 넘지 않게 나눠 본다 · 지운다
      for (let i = 0; i < oldNos.length; i += 200) {
        const candidates = oldNos.slice(i, i + 200);
        const kept = check(
          await this.db.from(reactions)
            .select("post_no")
            .eq("source_id", sourceId)
            .in("post_no", candidates)
            .or("liked.eq.true,bookmarked.eq.true"),
          "cleanup(kept)",
        ) as { post_no: number }[];
        const keep = new Set(kept.map((r) => r.post_no));
        const chunk = candidates.filter((no) => !keep.has(no));
        if (chunk.length === 0) continue;
        check(
          await this.db.from(posts)
            .delete()
            .eq("source_id", sourceId)
            .in("post_no", chunk),
          "cleanup(delete)",
        );
        n += chunk.length;
      }
    }
    return n;
  }
}

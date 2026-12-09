// 테스트 전용 메모리 FeedStore. SupabaseFeedStore 와 같은 규칙을 흉내 낸다.

import type { Judgement } from "../judges/judge.ts";
import {
  maxMonthlyBudgetUsd,
  seoulMonthStart,
  type Settlement,
} from "../judges/usage.ts";
import type { ListItem, PostDetail } from "../sources/source.ts";
import type { FeedStore, QueuedPost } from "../store.ts";

export type FakeRow = {
  item: ListItem;
  status: "collected" | "judged" | "judge_failed" | "gone";
  attempts: number;
  detail: PostDetail | null;
  judgement: Judgement | null;
  judge: string | null;
  createdAt: number;
};

export type FakeUsage = Settlement & {
  id: number;
  model: string;
  postKey: string | null;
  at: number;
};

export type FakeReaction = {
  liked: boolean;
  bookmarked: boolean;
  updatedAt: number;
};

const dayMs = 24 * 60 * 60 * 1000;

export const keyOf = (sourceId: string, postNo: number) =>
  `${sourceId}:${postNo}`;

export class FakeFeedStore implements FeedStore {
  readonly rows = new Map<string, FakeRow>();
  readonly reactions = new Map<string, FakeReaction>();
  taste: { summary: string | null; likedCount: number; updatedAt: number } = {
    summary: null,
    likedCount: 0,
    updatedAt: 0,
  };
  /** 사용량 장부(예약 · 정산 행). at 은 예약 시점의 now(). */
  readonly usage: FakeUsage[] = [];
  /** 테스트가 장부 실패를 흉내 낼 때 켠다. */
  failReserve = false;
  failSettle = false;
  private usageSeq = 0;
  /** createdAt 순서를 가르는 증가 값(같은 now 에서도 나중 것이 최신). */
  private seq = 0;

  constructor(readonly now: () => number = () => 0) {}

  row(sourceId: string, postNo: number): FakeRow {
    const r = this.rows.get(keyOf(sourceId, postNo));
    if (!r) throw new Error(`no row ${sourceId}:${postNo}`);
    return r;
  }

  insertNew(items: ListItem[]): Promise<number> {
    let n = 0;
    for (const item of items) {
      const k = keyOf(item.sourceId, item.postNo);
      if (this.rows.has(k)) continue;
      this.rows.set(k, {
        item,
        status: "collected",
        attempts: 0,
        detail: null,
        judgement: null,
        judge: null,
        createdAt: this.now() + (this.seq++) / 1000,
      });
      n++;
    }
    return Promise.resolve(n);
  }

  nextToJudge(limit: number, maxAttempts: number): Promise<QueuedPost[]> {
    const picked = [...this.rows.values()]
      .filter((r) =>
        r.status === "collected" ||
        (r.status === "judge_failed" && r.attempts < maxAttempts)
      )
      .sort((a, b) => b.createdAt - a.createdAt)
      .slice(0, limit)
      .map((r): QueuedPost => ({
        sourceId: r.item.sourceId,
        postNo: r.item.postNo,
        title: r.item.title,
        board: r.item.board,
        upvotes: r.item.upvotes,
        commentCount: r.item.commentCount,
        attempts: r.attempts,
        detail: r.detail,
      }));
    return Promise.resolve(picked);
  }

  saveDetail(p: QueuedPost, d: PostDetail): Promise<void> {
    this.row(p.sourceId, p.postNo).detail = d;
    return Promise.resolve();
  }

  markGone(p: QueuedPost): Promise<void> {
    this.row(p.sourceId, p.postNo).status = "gone";
    return Promise.resolve();
  }

  saveJudgement(p: QueuedPost, j: Judgement, judge: string): Promise<void> {
    const r = this.row(p.sourceId, p.postNo);
    r.status = "judged";
    r.judgement = j;
    r.judge = judge;
    return Promise.resolve();
  }

  markJudgeFailed(p: QueuedPost): Promise<void> {
    const r = this.row(p.sourceId, p.postNo);
    r.status = "judge_failed";
    r.attempts = p.attempts + 1;
    return Promise.resolve();
  }

  tasteNeedsUpdate(): Promise<boolean> {
    const latest = Math.max(
      -Infinity,
      ...[...this.reactions.values()].filter((r) => r.liked).map((r) =>
        r.updatedAt
      ),
    );
    return Promise.resolve(latest > this.taste.updatedAt);
  }

  likedForTaste(
    limit: number,
  ): Promise<{ judgement: Judgement; title: string }[]> {
    const out = [...this.reactions.entries()]
      .filter(([, r]) => r.liked)
      .sort(([, a], [, b]) => b.updatedAt - a.updatedAt)
      .map(([k]) => this.rows.get(k))
      .filter((r): r is FakeRow => r !== undefined && r.judgement !== null)
      .slice(0, limit)
      .map((r) => ({ judgement: r.judgement!, title: r.item.title }));
    return Promise.resolve(out);
  }

  saveTaste(summary: string, likedCount: number): Promise<void> {
    this.taste = { summary, likedCount, updatedAt: this.now() };
    return Promise.resolve();
  }

  tasteSummary(): Promise<string | null> {
    return Promise.resolve(this.taste.summary);
  }

  reserve(
    model: string,
    postKey: string | null,
    worstCostUsd: number,
    budgetUsd: number,
  ): Promise<number | null> {
    if (this.failReserve) return Promise.reject(new Error("reserve down"));
    const budget = Math.min(budgetUsd, maxMonthlyBudgetUsd);
    if (!(budget > 0) || worstCostUsd < 0) return Promise.resolve(null);
    const since = seoulMonthStart(this.now()).getTime();
    const spent = this.usage
      .filter((u) => u.at >= since)
      .reduce((sum, u) => sum + u.costUsd, 0);
    if (spent + worstCostUsd > budget) return Promise.resolve(null);
    const id = ++this.usageSeq;
    this.usage.push({
      id,
      model,
      postKey,
      inputTokens: 0,
      outputTokens: 0,
      costUsd: worstCostUsd,
      at: this.now(),
    });
    return Promise.resolve(id);
  }

  settle(id: number, s: Settlement): Promise<void> {
    if (this.failSettle) return Promise.reject(new Error("settle down"));
    const row = this.usage.find((u) => u.id === id);
    if (row) Object.assign(row, s);
    return Promise.resolve();
  }

  cleanup(olderThanDays: number): Promise<number> {
    const cutoff = this.now() - olderThanDays * dayMs;
    let n = 0;
    for (const [k, r] of this.rows) {
      const re = this.reactions.get(k);
      if (r.createdAt >= cutoff || re?.liked || re?.bookmarked) continue;
      this.rows.delete(k);
      this.reactions.delete(k);
      n++;
    }
    return Promise.resolve(n);
  }
}

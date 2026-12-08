// 모델 없이 목록 숫자만으로 매기는 판단기. 기본값이자 모델이 없을 때 내려가는 곳.

import type { FeedJudge, JudgeInput, Judgement } from "./types.ts";

// 이 정도면 1 로 본다. 실베 글의 추천 · 댓글 수 상단 근처.
const upvoteCap = 1000;
const commentCap = 500;
const maxTags = 5;
const topN = 3;

export class RulesJudge implements FeedJudge {
  readonly name = "rules";
  readonly usesImages = false;

  judge(
    posts: JudgeInput[],
    _tasteSummary: string | null,
  ): Promise<Map<string, Judgement | null>> {
    const out = new Map<string, Judgement | null>();
    for (const p of posts) {
      out.set(p.key, {
        key: p.key,
        funny: rulesFunny(p.upvotes ?? 0, p.commentCount ?? 0),
        types: p.images.length > 0 ? ["짤"] : ["기타"],
        tags: titleTags(p.title),
        reason: "규칙",
      });
    }
    return Promise.resolve(out);
  }

  summarizeTaste(liked: Judgement[], _titles: string[]): Promise<string> {
    if (liked.length === 0) return Promise.resolve("아직 좋아한 글이 없다.");
    const types = mostFrequent(liked.flatMap((j) => j.types), topN);
    const tags = mostFrequent(liked.flatMap((j) => j.tags), topN);
    const t = types.join(" · ");
    const g = tags.join(" · ");
    let s: string;
    if (t && g) s = `좋아한 글은 주로 ${t} 유형이고, ${g} 이야기가 많다.`;
    else if (t) s = `좋아한 글은 주로 ${t} 유형이다.`;
    else if (g) s = `좋아한 글은 ${g} 이야기가 많다.`;
    else s = "좋아한 글에서 뚜렷한 유형 · 주제를 찾지 못했다.";
    return Promise.resolve(s);
  }
}

/** 추천 · 댓글 수를 각각 log 로 0~1 에 펴서 평균(추천에 더 무게). */
export function rulesFunny(upvotes: number, comments: number): number {
  const norm = (n: number, cap: number) =>
    Math.min(1, Math.log1p(Math.max(0, n)) / Math.log1p(cap));
  const v = 0.7 * norm(upvotes, upvoteCap) + 0.3 * norm(comments, commentCap);
  return Math.round(v * 1000) / 1000;
}

/** 제목에서 2글자 이상 토큰, 중복 없이 앞에서 5개. */
function titleTags(title: string): string[] {
  const out: string[] = [];
  for (const t of title.split(/[^\p{L}\p{N}]+/u)) {
    if ([...t].length < 2 || out.includes(t)) continue;
    out.push(t);
    if (out.length === maxTags) break;
  }
  return out;
}

/** 많이 나온 순, 같으면 먼저 나온 순. */
function mostFrequent(items: string[], n: number): string[] {
  const counts = new Map<string, number>();
  for (const it of items) counts.set(it, (counts.get(it) ?? 0) + 1);
  return [...counts.entries()]
    .sort((a, b) => b[1] - a[1])
    .slice(0, n)
    .map(([k]) => k);
}

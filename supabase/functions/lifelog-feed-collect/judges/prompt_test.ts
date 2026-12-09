import { assert } from "@std/assert";
import { buildJudgePrompt } from "./prompt.ts";

const post = {
  key: "k",
  title: "제목",
  board: null,
  bodyText: "본문",
  bestComments: [{ text: "댓글", replies: 2 }],
  images: [],
};

Deno.test("buildJudgePrompt: 비꼬기 · 분노는 웃음이 아니라고 알려 준다", () => {
  const p = buildJudgePrompt(post, null);
  assert(p.includes("비꼬기 · 분노 · 논쟁 · 푸념 자체는 웃음이 아니다"));
  assert(p.includes("실제 웃음 포인트"));
  assert(p.includes("정치적인지는 따지지 말고"));
});

Deno.test("buildJudgePrompt: 짤 · 본문 먼저, 댓글은 보조", () => {
  const p = buildJudgePrompt(post, null);
  assert(p.includes("이미지(짤)와 본문을 먼저"));
  assert(p.includes("댓글은 보조"));
});

Deno.test("buildJudgePrompt: 점수 기준과 구체적 이유 요구, 댓글은 추천이 아니라 답글 수", () => {
  const p = buildJudgePrompt(post, null);
  assert(p.includes("0.9 이상"));
  assert(p.includes("0.2 이하"));
  assert(p.includes("구체적으로"));
  assert(p.includes("(답글 2개)"));
  assert(!p.includes("추천"));
});

import { assert, assertEquals } from "@std/assert";
import type { JudgeInput, Judgement } from "./judge.ts";
import { RulesJudge } from "./rules.ts";

const input = (over: Partial<JudgeInput> = {}): JudgeInput => ({
  key: "dc_best:1",
  title: "회사 탕비실 고양이 사건 ㅋ",
  board: "부갤",
  bodyText: "본문",
  bestComments: [],
  images: [],
  ...over,
});

Deno.test("RulesJudge: 이름 rules", () => {
  assertEquals(new RulesJudge().name, "rules");
});

Deno.test("RulesJudge: 추천 · 댓글 수를 로그 정규화한 0~1", async () => {
  const res = await new RulesJudge().judge([
    input({ key: "a", upvotes: 0, commentCount: 0 }),
    input({ key: "b", upvotes: 50, commentCount: 20 }),
    input({ key: "c", upvotes: 300, commentCount: 150 }),
    input({ key: "d", upvotes: 100000, commentCount: 100000 }),
    input({ key: "e" }),
  ], null);
  const f = (k: string) => res.get(k)!.funny;
  assertEquals(f("a"), 0);
  assert(f("b") > 0 && f("b") < f("c"));
  assert(f("c") < 1);
  assertEquals(f("d"), 1);
  assertEquals(f("e"), 0);
});

Deno.test("RulesJudge: types · tags · reason", async () => {
  const res = await new RulesJudge().judge([
    input({ key: "img", images: [{ mime: "image/png", base64: "AA==" }] }),
    input({
      key: "txt",
      title: "아 진짜 너무 웃긴 회사 회사 이야기 모음 대방출",
    }),
  ], "고양이 좋아함");
  assertEquals(res.get("img")!.key, "img");
  assertEquals(res.get("img")!.types, ["짤"]);
  assertEquals(res.get("img")!.tags, ["회사", "탕비실", "고양이", "사건"]);
  assertEquals(res.get("img")!.reason, "규칙");
  assertEquals(res.get("txt")!.types, ["기타"]);
  // 1글자 토큰 빼고, 중복 빼고, 5개까지
  assertEquals(res.get("txt")!.tags, [
    "진짜",
    "너무",
    "웃긴",
    "회사",
    "이야기",
  ]);
});

Deno.test("RulesJudge.summarizeTaste: 자주 나온 유형 · 태그로 만든 문장", async () => {
  const liked: Judgement[] = [
    {
      key: "1",
      funny: 0.9,
      types: ["짤", "동물"],
      tags: ["고양이", "회사"],
      reason: "",
    },
    { key: "2", funny: 0.8, types: ["동물"], tags: ["고양이"], reason: "" },
    {
      key: "3",
      funny: 0.7,
      types: ["드립"],
      tags: ["게임", "고양이", "회사"],
      reason: "",
    },
  ];
  const s = await new RulesJudge().summarizeTaste(liked, ["a", "b", "c"]);
  assertEquals(
    s,
    "좋아한 글은 주로 동물 · 짤 · 드립 유형이고, 고양이 · 회사 · 게임 이야기가 많다.",
  );
});

Deno.test("RulesJudge.summarizeTaste: 좋아한 글이 없으면 고정 문장", async () => {
  assertEquals(
    await new RulesJudge().summarizeTaste([], []),
    "아직 좋아한 글이 없다.",
  );
});

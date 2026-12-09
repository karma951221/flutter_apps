import { assertEquals } from "@std/assert";
import { parseJudgement } from "./parse.ts";

Deno.test("parseJudgement: 코드펜스 속 JSON", () => {
  const raw =
    '```json\n{"funny":0.8,"types":["짤","드립"],"tags":["고양이"],"reason":"웃김"}\n```';
  assertEquals(parseJudgement("k", raw), {
    key: "k",
    funny: 0.8,
    types: ["짤", "드립"],
    tags: ["고양이"],
    reason: "웃김",
  });
});

Deno.test("parseJudgement: 앞뒤 잡문 속 JSON · 문자열 안 중괄호", () => {
  const raw =
    '판단: {"funny":0.5,"types":["상황"],"tags":["회사"],"reason":"말투 {진지}함"} 끝.';
  const j = parseJudgement("k", raw);
  assertEquals(j?.funny, 0.5);
  assertEquals(j?.reason, "말투 {진지}함");
});

Deno.test("parseJudgement: 앞의 깨진 중괄호는 건너뛰고 다음 JSON", () => {
  const raw = '생각 {중간} 결과 {"funny":0.4,"types":["공감"]}';
  assertEquals(parseJudgement("k", raw)?.funny, 0.4);
});

Deno.test("parseJudgement: funny 범위 고정 · 문자열 숫자", () => {
  assertEquals(parseJudgement("k", '{"funny":1.4,"types":["짤"]}')?.funny, 1);
  assertEquals(parseJudgement("k", '{"funny":-0.2,"types":["짤"]}')?.funny, 0);
  assertEquals(
    parseJudgement("k", '{"funny":"0.7","types":["짤"]}')?.funny,
    0.7,
  );
});

Deno.test("parseJudgement: funny 없거나 숫자가 아니면 null", () => {
  assertEquals(parseJudgement("k", '{"types":["짤"]}'), null);
  assertEquals(parseJudgement("k", '{"funny":"많이"}'), null);
  assertEquals(parseJudgement("k", '{"funny":""}'), null);
});

Deno.test("parseJudgement: 모르는 types 버림, 전부 버려지면 기타", () => {
  assertEquals(
    parseJudgement("k", '{"funny":0.3,"types":["짤","슬픔","짤"]}')?.types,
    ["짤"],
  );
  assertEquals(
    parseJudgement("k", '{"funny":0.3,"types":["슬픔"]}')?.types,
    ["기타"],
  );
  assertEquals(parseJudgement("k", '{"funny":0.3}')?.types, ["기타"]);
});

Deno.test("parseJudgement: tags 는 5개까지, reason 없으면 빈 문자열", () => {
  const j = parseJudgement(
    "k",
    '{"funny":0.3,"tags":["a1","b2","c3","d4","e5","f6"]}',
  );
  assertEquals(j?.tags, ["a1", "b2", "c3", "d4", "e5"]);
  assertEquals(j?.reason, "");
});

Deno.test("parseJudgement: JSON 없음 → null", () => {
  assertEquals(parseJudgement("k", "잘 모르겠어요"), null);
  assertEquals(parseJudgement("k", "{깨진 json"), null);
  assertEquals(parseJudgement("k", "[0.5]"), null);
  assertEquals(parseJudgement("k", ""), null);
});

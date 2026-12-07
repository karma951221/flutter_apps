import { assert, assertEquals, assertRejects } from "@std/assert";
import type { JudgeInput, Judgement } from "./judge.ts";
import { JudgeUnavailableError } from "./judge.ts";
import { OllamaJudge } from "./ollama.ts";
import { fakeFetch, json } from "./test_helpers.ts";

const url = "http://ollama.test:11434";

const post = (key: string, over: Partial<JudgeInput> = {}): JudgeInput => ({
  key,
  title: `제목 ${key}`,
  board: "부갤",
  bodyText: "본문 내용",
  bestComments: [{ text: "베댓 ㅋㅋ", replies: 7 }],
  images: [],
  ...over,
});

const answer = (content: string) =>
  json({
    model: "gemma4",
    message: { role: "assistant", content },
    done: true,
  });

const good =
  '{"funny":0.6,"types":["댓글"],"tags":["회사"],"reason":"베댓이 웃김"}';

type Body = {
  model: string;
  stream: boolean;
  format: string;
  think: boolean;
  messages: { role: string; content: string; images: string[] }[];
};

Deno.test("OllamaJudge: 이름에 모델", () => {
  assertEquals(new OllamaJudge(url, "gemma4").name, "ollama:gemma4");
});

Deno.test("OllamaJudge.judge: 글마다 /api/chat 한 번, 바디 모양", async () => {
  const { fn, calls } = fakeFetch(() => answer(good));
  const judge = new OllamaJudge(url, "gemma4", fn);
  const res = await judge.judge([
    post("a", { images: [{ mime: "image/jpeg", base64: "QUJD" }] }),
    post("b"),
  ], "이 사용자는 동물 짤을 좋아함");

  assertEquals(calls.length, 2);
  assertEquals(calls[0].url, `${url}/api/chat`);
  assertEquals(calls[0].method, "POST");
  const body = calls[0].body as Body;
  assertEquals(body.model, "gemma4");
  assertEquals(body.stream, false);
  assertEquals(body.format, "json");
  // thinking 모델(gemma4 등)은 생각을 끄지 않으면 글당 5배쯤 느리다
  assertEquals(body.think, false);
  assertEquals(body.messages.length, 1);
  assertEquals(body.messages[0].role, "user");
  assertEquals(body.messages[0].images, ["QUJD"]);
  const content = body.messages[0].content;
  assert(content.includes("제목 a"));
  assert(content.includes("이 사용자는 동물 짤을 좋아함"));
  // 디시 댓글엔 추천이 없다: 답글 수로만 부른다
  assert(content.includes("답글 7"));
  assert(!content.includes("추천 7"));
  assertEquals((calls[1].body as Body).messages[0].images, []);

  assertEquals(res.get("a"), {
    key: "a",
    funny: 0.6,
    types: ["댓글"],
    tags: ["회사"],
    reason: "베댓이 웃김",
  });
  assertEquals(res.get("b")?.key, "b");
});

Deno.test("OllamaJudge.judge: 한 글 응답이 엉망이면 그 키만 null", async () => {
  const { fn } = fakeFetch((_req, n) => answer(n === 0 ? "모르겠다" : good));
  const res = await new OllamaJudge(url, "gemma4", fn).judge(
    [post("a"), post("b")],
    null,
  );
  assertEquals(res.get("a"), null);
  assertEquals(res.get("b")?.funny, 0.6);
});

Deno.test("OllamaJudge.judge: 연결 거부 → JudgeUnavailableError", async () => {
  const fn =
    (() => Promise.reject(new TypeError("Connection refused"))) as typeof fetch;
  await assertRejects(
    () => new OllamaJudge(url, "gemma4", fn).judge([post("a")], null),
    JudgeUnavailableError,
  );
});

Deno.test("OllamaJudge.judge: 404(모델 없음) · 5xx → JudgeUnavailableError", async () => {
  for (const status of [404, 500, 503]) {
    const { fn } = fakeFetch(() =>
      json({ error: "model 'gemma4' not found" }, status)
    );
    await assertRejects(
      () => new OllamaJudge(url, "gemma4", fn).judge([post("a")], null),
      JudgeUnavailableError,
    );
  }
});

Deno.test("OllamaJudge.judge: 400 같은 글 탓 오류는 그 키만 null", async () => {
  const { fn } = fakeFetch((_req, n) =>
    n === 0 ? json({ error: "bad image" }, 400) : answer(good)
  );
  const res = await new OllamaJudge(url, "gemma4", fn).judge(
    [post("a"), post("b")],
    null,
  );
  assertEquals(res.get("a"), null);
  assertEquals(res.get("b")?.funny, 0.6);
});

Deno.test("OllamaJudge.summarizeTaste: 한 번 요청, 모델 글을 다듬어 돌려준다", async () => {
  const { fn, calls } = fakeFetch(() =>
    answer("  동물 짤과 회사 이야기를 좋아한다.\n")
  );
  const liked: Judgement[] = [
    { key: "1", funny: 0.9, types: ["동물"], tags: ["고양이"], reason: "" },
  ];
  const s = await new OllamaJudge(url, "gemma4", fn).summarizeTaste(liked, [
    "고양이 출근함",
  ]);
  assertEquals(s, "동물 짤과 회사 이야기를 좋아한다.");
  assertEquals(calls.length, 1);
  const body = calls[0].body as Body;
  assertEquals(body.stream, false);
  assertEquals(body.format, undefined);
  assertEquals(body.think, false);
  assert(body.messages[0].content.includes("고양이 출근함"));
  assert(body.messages[0].content.includes("고양이"));
});

Deno.test("OllamaJudge.summarizeTaste: 서버 꺼짐 → JudgeUnavailableError", async () => {
  const fn = (() => Promise.reject(new TypeError("refused"))) as typeof fetch;
  await assertRejects(
    () => new OllamaJudge(url, "gemma4", fn).summarizeTaste([], []),
    JudgeUnavailableError,
  );
});

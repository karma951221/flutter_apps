import { assert, assertEquals, assertRejects } from "@std/assert";
import { ClaudeJudge } from "./claude.ts";
import type { JudgeInput, Judgement } from "./judge.ts";
import { JudgeUnavailableError } from "./judge.ts";
import { fakeFetch, json } from "./test_helpers.ts";
import { FakeFeedStore } from "../testing/fake_store.ts";
import type { ClaudeBudget } from "./claude.ts";

const M = "claude-haiku-5-5";
const t0 = Date.parse("2026-12-15T03:00:00Z");

const budget = (
  over: Partial<ClaudeBudget> = {},
  store = new FakeFeedStore(() => t0),
): ClaudeBudget => ({
  ledger: store,
  monthlyBudgetUsd: 30,
  now: () => t0,
  ...over,
});

const post = (key: string, over: Partial<JudgeInput> = {}): JudgeInput => ({
  key,
  title: `제목 ${key}`,
  board: null,
  bodyText: "본문",
  bestComments: [{ text: "베댓", replies: 3 }],
  images: [],
  ...over,
});

const answer = (text: string) =>
  json({
    id: "msg_1",
    type: "message",
    role: "assistant",
    content: [{ type: "text", text }],
    stop_reason: "end_turn",
  });

const good = '{"funny":0.9,"types":["짤"],"tags":["강아지"],"reason":"표정"}';

type Block =
  | { type: "text"; text: string }
  | {
    type: "image";
    source: { type: string; media_type: string; data: string };
  };
type Body = {
  model: string;
  thinking: unknown;
  output_config: unknown;
  max_tokens: number;
  messages: { role: string; content: Block[] }[];
};

Deno.test("ClaudeJudge: 이름에 모델", () => {
  assertEquals(new ClaudeJudge("key", M, budget()).name, `claude:${M}`);
});

Deno.test("ClaudeJudge.judge: messages API · 헤더 · 이미지 블록", async () => {
  const { fn, calls } = fakeFetch(() => answer(good));
  const res = await new ClaudeJudge("sk-test", M, budget(), fn).judge([
    post("a", { images: [{ mime: "image/png", base64: "QUJD" }] }),
    post("b"),
  ], null);

  assertEquals(calls.length, 2);
  assertEquals(calls[0].url, "https://api.anthropic.com/v1/messages");
  assertEquals(calls[0].method, "POST");
  assertEquals(calls[0].headers.get("x-api-key"), "sk-test");
  assertEquals(calls[0].headers.get("anthropic-version"), "2023-06-01");
  assertEquals(calls[0].headers.get("content-type"), "application/json");
  const body = calls[0].body as Body;
  assertEquals(body.model, M);
  assertEquals(body.thinking, { type: "disabled" });
  assertEquals(body.output_config, { effort: "low" });
  assert(body.max_tokens > 0 && body.max_tokens <= 1024);
  assertEquals(body.messages.length, 1);
  assertEquals(body.messages[0].role, "user");
  assertEquals(body.messages[0].content[0], {
    type: "image",
    source: { type: "base64", media_type: "image/png", data: "QUJD" },
  });
  const text = body.messages[0].content.at(-1) as {
    type: string;
    text: string;
  };
  assertEquals(text.type, "text");
  assert(text.text.includes("제목 a"));
  assert(text.text.includes("답글 3"));
  assertEquals((calls[1].body as Body).messages[0].content.length, 1);

  assertEquals(res.get("a"), {
    key: "a",
    funny: 0.9,
    types: ["짤"],
    tags: ["강아지"],
    reason: "표정",
  });
});

Deno.test("ClaudeJudge.judge: 401 · 403 · 5xx · 연결 실패 → JudgeUnavailableError", async () => {
  for (const status of [401, 403, 500, 529]) {
    const { fn } = fakeFetch(() => json({ type: "error" }, status));
    await assertRejects(
      () => new ClaudeJudge("bad", M, budget(), fn).judge([post("a")], null),
      JudgeUnavailableError,
    );
  }
  const refused = (() => Promise.reject(new TypeError("dns"))) as typeof fetch;
  await assertRejects(
    () => new ClaudeJudge("k", M, budget(), refused).judge([post("a")], null),
    JudgeUnavailableError,
  );
});

Deno.test("ClaudeJudge.judge: 엉망 응답 · 400 은 그 키만 null", async () => {
  const { fn } = fakeFetch((_req, n) =>
    n === 0
      ? answer("판단 불가")
      : n === 1
      ? json({ type: "error" }, 400)
      : answer(good)
  );
  const res = await new ClaudeJudge("k", M, budget(), fn).judge(
    [post("a"), post("b"), post("c")],
    "이 사용자는 강아지를 좋아함",
  );
  assertEquals(res.get("a"), null);
  assertEquals(res.get("b"), null);
  assertEquals(res.get("c")?.funny, 0.9);
});

Deno.test("ClaudeJudge.summarizeTaste: 한 번 요청, 모델 글을 다듬어 돌려준다", async () => {
  const { fn, calls } = fakeFetch(() => answer("\n강아지 짤을 좋아한다.  "));
  const liked: Judgement[] = [
    { key: "1", funny: 0.9, types: ["짤"], tags: ["강아지"], reason: "" },
  ];
  const s = await new ClaudeJudge("k", M, budget(), fn).summarizeTaste(liked, [
    "강아지 산책 거부",
  ]);
  assertEquals(s, "강아지 짤을 좋아한다.");
  assertEquals(calls.length, 1);
  const text = (calls[0].body as Body).messages[0].content[0] as {
    text: string;
  };
  assert(text.text.includes("강아지 산책 거부"));
});

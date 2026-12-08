// ClaudeJudge 의 모델 제한 · 요청 모양 · 예약/정산 · 월 예산 상한.

import { assert, assertEquals, assertRejects, assertThrows } from "@std/assert";
import { FakeFeedStore } from "../testing/fake_store.ts";
import { type ClaudeBudget, ClaudeJudge } from "./claude.ts";
import { JudgeUnavailableError } from "./judge.ts";
import type { JudgeInput } from "./judge.ts";
import { buildJudgePrompt } from "./prompt.ts";
import { fakeFetch, json } from "./test_helpers.ts";
import { FeedConfigError } from "./usage.ts";

const M = "claude-haiku-5-5";
const t0 = Date.parse("2026-12-15T03:00:00Z");
const good = '{"funny":0.9,"types":["짤"],"tags":["강아지"],"reason":"표정"}';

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
  json({ content: [{ type: "text", text }], stop_reason: "end_turn" });

const withUsage = (input: number, output: number, text = good) =>
  json({
    content: [{ type: "text", text }],
    stop_reason: "end_turn",
    usage: { input_tokens: input, output_tokens: output },
  });

const budget = (
  over: Partial<ClaudeBudget> = {},
  store = new FakeFeedStore(() => t0),
): ClaudeBudget => ({
  ledger: store,
  monthlyBudgetUsd: 30,
  ...over,
});

type Body = { thinking: unknown; output_config: unknown };

/** 이미 쓴 돈(다른 호출의 정산된 행). */
const spend = (store: FakeFeedStore, usd: number, at = t0) =>
  store.usage.push({
    id: 1000 + store.usage.length,
    model: M,
    inputTokens: 0,
    outputTokens: 0,
    costUsd: usd,
    postKey: null,
    at,
  });

/** 프롬프트 글자 수 * 2 + 500 입력 추정(haiku)과 max_tokens 400 의 최악 비용. */
const worstOf = (p: JudgeInput) => {
  const text = buildJudgePrompt(p, null);
  return ((text.length * 2 + 500) * 0.10 + 400 * 0.50) / 1_000_000;
};

Deno.test("ClaudeJudge: 허용 밖 모델은 만들 때 거부", () => {
  for (
    const m of ["claude-opus-5-5", "claude-fable-5", "claude-mythos-5", "x"]
  ) {
    assertThrows(() => new ClaudeJudge("k", m, budget()), FeedConfigError);
  }
});

Deno.test("ClaudeJudge: sonnet-5-5 는 thinking between_tools 만, 그 밖은 disabled", async () => {
  for (
    const [m, thinking] of [
      ["claude-sonnet-5-5", { type: "between_tools" }],
      ["claude-sonnet-5", { type: "disabled" }],
      ["claude-haiku-5-5", { type: "disabled" }],
    ] as const
  ) {
    const { fn, calls } = fakeFetch(() => answer(good));
    await new ClaudeJudge("k", m, budget(), fn).judge([post("a")], null);
    const body = calls[0].body as Body;
    assertEquals(body.thinking, thinking);
    assertEquals(body.output_config, { effort: "low" });
  }
});

Deno.test("정산: 예약 행이 실제 비용으로 바뀐다(캐시 토큰은 입력 단가)", async () => {
  const store = new FakeFeedStore(() => t0);
  const { fn } = fakeFetch(() =>
    json({
      content: [{ type: "text", text: good }],
      usage: {
        input_tokens: 1000,
        output_tokens: 200,
        cache_creation_input_tokens: 500,
        cache_read_input_tokens: 500,
      },
    })
  );
  await new ClaudeJudge("k", "claude-sonnet-5", budget({}, store), fn)
    .judge([post("a")], null);
  assertEquals(store.usage.length, 1); // 예약 한 행이 정산됐다(새 행이 아니다)
  const u = store.usage[0];
  assertEquals(
    [u.model, u.inputTokens, u.outputTokens, u.postKey],
    ["claude-sonnet-5", 2000, 200, "a"],
  );
  // 2000 * 2.00/1M + 200 * 10.00/1M = 0.004 + 0.002
  assert(Math.abs(u.costUsd - 0.006) < 1e-12);
});

Deno.test("HTTP 오류여도 usage 가 있으면 정산, 없으면 예약이 최악 비용으로 남는다", async () => {
  const store = new FakeFeedStore(() => t0);
  const { fn } = fakeFetch((_r, n) =>
    n === 0
      ? json(
        { type: "error", usage: { input_tokens: 10, output_tokens: 0 } },
        400,
      )
      : json({ type: "error" }, 400)
  );
  const res = await new ClaudeJudge("k", M, budget({}, store), fn)
    .judge([post("a"), post("b")], null);
  assertEquals(res.get("a"), null);
  assertEquals(store.usage.length, 2);
  assertEquals(store.usage[0].inputTokens, 10);
  assert(store.usage[0].costUsd < 1e-5); // 실제 비용
  assertEquals(store.usage[1].inputTokens, 0); // 정산 안 됨
  assert(Math.abs(store.usage[1].costUsd - worstOf(post("b"))) < 1e-12);
});

Deno.test("refusal 은 예외 없이 그 글만 null, usage 는 정산", async () => {
  const store = new FakeFeedStore(() => t0);
  const { fn } = fakeFetch(() =>
    json({
      content: [],
      stop_reason: "refusal",
      usage: { input_tokens: 100, output_tokens: 3 },
    })
  );
  const res = await new ClaudeJudge("k", M, budget({}, store), fn)
    .judge([post("a")], null);
  assertEquals(res.get("a"), null);
  assertEquals(store.usage.length, 1);
  assertEquals(store.usage[0].inputTokens, 100);
});

Deno.test("판단 실패는 글 key 와 이유를 warn 한 줄로(키 · 이미지 없이)", async () => {
  const lines: string[] = [];
  const orig = console.warn;
  console.warn = (...a: unknown[]) => lines.push(a.join(" "));
  try {
    const { fn } = fakeFetch((_r, n) =>
      n === 0 ? json({ type: "error" }, 400) : answer("판단 불가")
    );
    await new ClaudeJudge("sk-secret", M, budget(), fn).judge([
      post("a", { images: [{ mime: "image/png", base64: "QUJDREVG" }] }),
      post("b"),
    ], null);
  } finally {
    console.warn = orig;
  }
  assertEquals(lines.length, 2);
  assert(lines[0].includes("key=a") && lines[0].includes("http 400"));
  assert(lines[1].includes("key=b") && lines[1].includes("parse failed"));
  assert(
    lines.every((l) => !l.includes("sk-secret") && !l.includes("QUJDREVG")),
  );
});

Deno.test("예산 경계: 예산 = 누적 + 최악이면 통과, 조금이라도 모자라면 호출 없이 거부", async () => {
  const p = post("a");
  const worst = worstOf(p);

  const ok = new FakeFeedStore(() => t0);
  spend(ok, 1);
  const pass = fakeFetch(() => withUsage(1, 1));
  await new ClaudeJudge(
    "k",
    M,
    budget({ monthlyBudgetUsd: 1 + worst }, ok),
    pass.fn,
  ).judge([p], null);
  assertEquals(pass.calls.length, 1);

  const over = new FakeFeedStore(() => t0);
  spend(over, 1);
  const none = fakeFetch(() => withUsage(1, 1));
  await assertRejects(
    () =>
      new ClaudeJudge(
        "k",
        M,
        budget({ monthlyBudgetUsd: 1 + worst - 1e-6 }, over),
        none.fn,
      ).judge([p], null),
    JudgeUnavailableError,
    "budget",
  );
  assertEquals(none.calls.length, 0);
  assertEquals(over.usage.length, 1); // 예약도 안 남는다
});

Deno.test("예약이 null(예산 초과)이면 fetch 하지 않는다", async () => {
  const store = new FakeFeedStore(() => t0);
  spend(store, 29.9999999);
  const none = fakeFetch(() => answer(good));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({}, store), none.fn).judge(
        [post("a")],
        null,
      ),
    JudgeUnavailableError,
    "budget",
  );
  assertEquals(none.calls.length, 0);
});

Deno.test("예약이 오류면 fetch 하지 않는다", async () => {
  const store = new FakeFeedStore(() => t0);
  store.failReserve = true;
  const none = fakeFetch(() => answer(good));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({}, store), none.fn).judge(
        [post("a")],
        null,
      ),
    JudgeUnavailableError,
    "reserve failed",
  );
  assertEquals(none.calls.length, 0);
});

Deno.test("예산 0 이면 예약 시도 없이 호출 없음", async () => {
  const store = new FakeFeedStore(() => t0);
  const none = fakeFetch(() => answer(good));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({ monthlyBudgetUsd: 0 }, store), none.fn)
        .judge([post("a")], null),
    JudgeUnavailableError,
  );
  assertEquals(none.calls.length, 0);
  assertEquals(store.usage.length, 0);
});

Deno.test("호출이 쌓이다 소진되면 멈춘다", async () => {
  const store = new FakeFeedStore(() => t0);
  const { fn, calls } = fakeFetch(() => withUsage(1_000_000, 0)); // 호출당 $0.10
  const judge = new ClaudeJudge(
    "k",
    M,
    budget({ monthlyBudgetUsd: 0.25 }, store),
    fn,
  );
  await judge.judge([post("a")], null);
  await judge.judge([post("b")], null);
  await judge.judge([post("c")], null); // 누적 0.20 + 최악(약 0.0003) 은 0.25 안
  await assertRejects(
    () => judge.judge([post("d")], null),
    JudgeUnavailableError,
    "budget",
  );
  assertEquals(calls.length, 3);
});

Deno.test("월 경계는 Asia/Seoul", async () => {
  // 2026-12-15 기준 월 시작은 2026-11-30T15:00:00Z(KST 12월 1일 0시). 그 전 지출은 안 센다.
  const store = new FakeFeedStore(() => t0);
  spend(store, 100, Date.parse("2026-11-30T14:59:59Z"));
  const { fn, calls } = fakeFetch(() => answer(good));
  await new ClaudeJudge("k", M, budget({ monthlyBudgetUsd: 1 }, store), fn)
    .judge([post("a")], null);
  assertEquals(calls.length, 1);
  spend(store, 1, Date.parse("2026-11-30T15:00:00Z"));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({ monthlyBudgetUsd: 1 }, store), fn)
        .judge([post("a")], null),
    JudgeUnavailableError,
  );
  assertEquals(calls.length, 1);
});

Deno.test("시간 초과 · 연결 실패: 예약이 최악 비용으로 남고 정산하지 않는다", async () => {
  const store = new FakeFeedStore(() => t0);
  const timedOut = (() =>
    Promise.reject(
      new DOMException("timeout", "TimeoutError"),
    )) as typeof fetch;
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({}, store), timedOut).judge(
        [post("a")],
        null,
      ),
    JudgeUnavailableError,
  );
  assertEquals(store.usage.length, 1);
  assertEquals(store.usage[0].inputTokens, 0);
  assert(Math.abs(store.usage[0].costUsd - worstOf(post("a"))) < 1e-12);
});

Deno.test("읽을 수 없는 본문(200): 정산 없이 예약이 남고 그 글만 null", async () => {
  const store = new FakeFeedStore(() => t0);
  const { fn } = fakeFetch(() => new Response("<<garbage>>", { status: 200 }));
  const res = await new ClaudeJudge("k", M, budget({}, store), fn)
    .judge([post("a")], null);
  assertEquals(res.get("a"), null);
  assertEquals(store.usage.length, 1);
  assertEquals(store.usage[0].inputTokens, 0);
  assert(store.usage[0].costUsd > 0);
});

Deno.test("정산이 실패해도 판단은 버리지 않고 예약이 남는다", async () => {
  const store = new FakeFeedStore(() => t0);
  store.failSettle = true;
  const { fn } = fakeFetch(() => withUsage(100, 10));
  const err = console.error;
  console.error = () => {};
  try {
    const res = await new ClaudeJudge("k", M, budget({}, store), fn)
      .judge([post("a")], null);
    assertEquals(res.get("a")?.funny, 0.9);
  } finally {
    console.error = err;
  }
  assertEquals(store.usage.length, 1);
  assertEquals(store.usage[0].inputTokens, 0); // 정산 안 됨
  assert(Math.abs(store.usage[0].costUsd - worstOf(post("a"))) < 1e-12);
});

Deno.test("정산 실패가 새 인스턴스(다음 cron)의 예산 계산에 최악 비용으로 남는다", async () => {
  const store = new FakeFeedStore(() => t0);
  store.failSettle = true;
  const { fn } = fakeFetch(() => withUsage(100, 10));
  const err = console.error;
  console.error = () => {};
  const worst = worstOf(post("a"));
  try {
    // 예산이 최악 비용 1.5배: 첫 호출은 되고, 새 인스턴스의 둘째 호출은 예약이 남아 거부된다
    await new ClaudeJudge(
      "k",
      M,
      budget({ monthlyBudgetUsd: worst * 1.5 }, store),
      fn,
    )
      .judge([post("a")], null);
    await assertRejects(
      () =>
        new ClaudeJudge(
          "k",
          M,
          budget({ monthlyBudgetUsd: worst * 1.5 }, store),
          fn,
        ).judge([post("a")], null),
      JudgeUnavailableError,
      "budget",
    );
  } finally {
    console.error = err;
  }
});

Deno.test("summarizeTaste 도 같은 예약을 거친다", async () => {
  const none = fakeFetch(() => answer("요약"));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({ monthlyBudgetUsd: 0 }), none.fn)
        .summarizeTaste([], ["제목"]),
    JudgeUnavailableError,
  );
  assertEquals(none.calls.length, 0);
});

Deno.test("4xx 는 오류 본문의 type · message 를 300자까지 warn 에 남긴다(키 · 헤더 없이)", async () => {
  const lines: string[] = [];
  const orig = console.warn;
  console.warn = (...a: unknown[]) => lines.push(a.join(" "));
  try {
    const { fn } = fakeFetch(() =>
      json({
        type: "error",
        error: {
          type: "invalid_request_error",
          message: "image dimensions exceed max allowed size: 8000 pixels " +
            "x".repeat(600),
        },
      }, 400)
    );
    await new ClaudeJudge("sk-secret", M, budget(), fn).judge(
      [post("a")],
      null,
    );
  } finally {
    console.warn = orig;
  }
  assertEquals(lines.length, 1);
  assert(lines[0].includes("http 400 type=invalid_request_error"));
  assert(lines[0].includes("8000 pixels"));
  assert(lines[0].length < 450);
  assert(!lines[0].includes("sk-secret"));
});

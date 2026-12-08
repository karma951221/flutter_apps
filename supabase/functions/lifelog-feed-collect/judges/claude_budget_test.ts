// ClaudeJudge 의 모델 제한 · 요청 모양 · 비용 기록 · 월 예산 상한.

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
  now: () => t0,
  ...over,
});

type Body = { thinking: unknown; output_config: unknown };

const spend = (store: FakeFeedStore, usd: number, at = t0) =>
  store.usage.push({
    model: M,
    inputTokens: 0,
    outputTokens: 0,
    costUsd: usd,
    postKey: null,
    at,
  });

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

Deno.test("ClaudeJudge: 호출 뒤 usage 로 비용을 기록한다(캐시 토큰은 입력 단가)", async () => {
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
  assertEquals(store.usage.length, 1);
  const u = store.usage[0];
  assertEquals(
    [u.model, u.inputTokens, u.outputTokens, u.postKey],
    ["claude-sonnet-5", 2000, 200, "a"],
  );
  // 2000 * 2.00/1M + 200 * 10.00/1M = 0.004 + 0.002
  assert(Math.abs(u.costUsd - 0.006) < 1e-12);
});

Deno.test("ClaudeJudge: HTTP 오류여도 usage 가 있으면 기록, 없으면 기록 없음", async () => {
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
  assertEquals(store.usage.length, 1);
  assertEquals(store.usage[0].inputTokens, 10);
});

Deno.test("ClaudeJudge: refusal 은 예외 없이 그 글만 null, usage 는 기록", async () => {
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
});

Deno.test("ClaudeJudge: 판단 실패는 글 key 와 이유를 warn 한 줄로(키 · 이미지 없이)", async () => {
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

Deno.test("예산 경계: 직전은 통과, 넘으면 호출 없이 JudgeUnavailableError", async () => {
  const p = post("a");
  // 최악 비용(haiku) = (프롬프트 글자 수 + 500) * 0.10/1M + 400 * 0.50/1M
  const text = buildJudgePrompt(p, null);
  const worst = ((text.length + 500) * 0.10 + 400 * 0.50) / 1_000_000;

  // 예산 = 누적 + 최악 → 통과(경계 포함)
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

  // 예산이 그보다 조금이라도 작으면 거부, 호출 없음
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
});

Deno.test("예산: 호출이 쌓이다 소진되면 멈춘다", async () => {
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
  // 누적 0.20 + 최악(약 0.0002) 은 0.25 안: 셋째도 나간다
  await judge.judge([post("c")], null);
  await assertRejects(
    () => judge.judge([post("d")], null),
    JudgeUnavailableError,
    "budget",
  );
  assertEquals(calls.length, 3);
});

Deno.test("예산 0 이면 호출 없음, 월 경계는 Asia/Seoul", async () => {
  const none = fakeFetch(() => answer(good));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({ monthlyBudgetUsd: 0 }), none.fn)
        .judge([post("a")], null),
    JudgeUnavailableError,
  );
  assertEquals(none.calls.length, 0);

  // 2026-12-15 기준 월 시작은 2026-11-30T15:00:00Z(KST 12월 1일 0시). 그 전 지출은 안 센다.
  const store = new FakeFeedStore(() => t0);
  spend(store, 100, Date.parse("2026-11-30T14:59:59Z"));
  const { fn, calls } = fakeFetch(() => answer(good));
  await new ClaudeJudge("k", M, budget({ monthlyBudgetUsd: 1 }, store), fn)
    .judge([post("a")], null);
  assertEquals(calls.length, 1);
  // 그 시각 이후 지출은 센다
  spend(store, 1, Date.parse("2026-11-30T15:00:00Z"));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({ monthlyBudgetUsd: 1 }, store), fn)
        .judge([post("a")], null),
    JudgeUnavailableError,
  );
  assertEquals(calls.length, 1);
});

Deno.test("누적을 못 읽으면 호출하지 않는다", async () => {
  const store = new FakeFeedStore(() => t0);
  store.failSpendRead = true;
  const { fn, calls } = fakeFetch(() => answer(good));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({}, store), fn).judge([post("a")], null),
    JudgeUnavailableError,
    "usage read failed",
  );
  assertEquals(calls.length, 0);
});

Deno.test("기록이 실패하면 이 결과는 살리고 다음 호출은 막는다", async () => {
  const store = new FakeFeedStore(() => t0);
  store.failRecord = true;
  const { fn, calls } = fakeFetch(() => withUsage(100, 10));
  const judge = new ClaudeJudge("k", M, budget({}, store), fn);
  const err = console.error;
  console.error = () => {};
  try {
    const res = await judge.judge([post("a")], null);
    assertEquals(res.get("a")?.funny, 0.9);
    await assertRejects(
      () => judge.judge([post("b")], null),
      JudgeUnavailableError,
      "ledger broken",
    );
  } finally {
    console.error = err;
  }
  assertEquals(calls.length, 1);
});

Deno.test("summarizeTaste 도 같은 예산 검사를 거친다", async () => {
  const none = fakeFetch(() => answer("요약"));
  await assertRejects(
    () =>
      new ClaudeJudge("k", M, budget({ monthlyBudgetUsd: 0 }), none.fn)
        .summarizeTaste([], ["제목"]),
    JudgeUnavailableError,
  );
  assertEquals(none.calls.length, 0);
});

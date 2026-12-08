import { assertEquals, assertThrows } from "@std/assert";
import { FeedConfigError } from "./judges/usage.ts";
import { loadConfig } from "./config.ts";

const envOf = (m: Record<string, string>) => (k: string) => m[k];

Deno.test("빈 env 는 기본값", () => {
  assertEquals(loadConfig(envOf({})), {
    judge: "rules",
    judgeModel: null,
    ollamaUrl: "http://host.docker.internal:11434",
    anthropicKey: null,
    monthlyBudgetUsd: 30,
    sources: ["dc_best"],
    judgeBatch: 5,
    timeBudgetMs: 120000,
    maxAttempts: 3,
    requestGapMs: 1000,
  });
});

Deno.test("claude 인데 키가 없으면 rules 로 내려간다", () => {
  assertEquals(loadConfig(envOf({ FEED_JUDGE: "claude" })).judge, "rules");
  const c = loadConfig(envOf({ FEED_JUDGE: "claude", ANTHROPIC_API_KEY: "k" }));
  assertEquals(c.judge, "claude");
  assertEquals(c.anthropicKey, "k");
});

Deno.test("모르는 FEED_JUDGE 는 rules", () => {
  assertEquals(loadConfig(envOf({ FEED_JUDGE: "bogus" })).judge, "rules");
});

Deno.test("FEED_SOURCES 는 쉼표로 나누고 공백을 자른다", () => {
  assertEquals(
    loadConfig(envOf({ FEED_SOURCES: "dc_best, x" })).sources,
    ["dc_best", "x"],
  );
});

Deno.test("숫자 env 는 양의 정수가 아니면 기본값", () => {
  const c = loadConfig(envOf({
    FEED_JUDGE_BATCH: "0",
    FEED_TIME_BUDGET_MS: "abc",
    FEED_MAX_ATTEMPTS: "-2",
    FEED_REQUEST_GAP_MS: "2500",
  }));
  assertEquals(c.judgeBatch, 5);
  assertEquals(c.timeBudgetMs, 120000);
  assertEquals(c.maxAttempts, 3);
  assertEquals(c.requestGapMs, 2500);
});

Deno.test("FEED_MONTHLY_BUDGET_USD: 기본 30, 30 초과는 30, 잘못된 값은 0", () => {
  const b = (v?: string) =>
    loadConfig(envOf(v === undefined ? {} : { FEED_MONTHLY_BUDGET_USD: v }))
      .monthlyBudgetUsd;
  assertEquals(b(), 30);
  assertEquals(b("12.5"), 12.5);
  assertEquals(b("500"), 30);
  assertEquals(b("abc"), 0);
  assertEquals(b("-1"), 0);
  assertEquals(b("0"), 0);
});

Deno.test("FEED_JUDGE=claude 인데 모델이 허용 밖이면 키가 없어도 설정 오류", () => {
  assertThrows(
    () =>
      loadConfig(
        envOf({ FEED_JUDGE: "claude", FEED_JUDGE_MODEL: "claude-opus-5-5" }),
      ),
    FeedConfigError,
  );
  // ollama 의 모델 이름은 자유
  assertEquals(
    loadConfig(envOf({ FEED_JUDGE: "ollama", FEED_JUDGE_MODEL: "qwen3" }))
      .judgeModel,
    "qwen3",
  );
});

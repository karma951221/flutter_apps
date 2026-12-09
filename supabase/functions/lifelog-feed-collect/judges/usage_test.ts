import { assertEquals } from "@std/assert";
import {
  claudePrices,
  isAllowedClaudeModel,
  parseMonthlyBudget,
  seoulMonthStart,
  usageCostUsd,
  worstCaseCostUsd,
} from "./usage.ts";

Deno.test("가격표 = 허용 목록", () => {
  assertEquals(Object.keys(claudePrices).sort(), [
    "claude-haiku-5-5",
    "claude-sonnet-5",
    "claude-sonnet-5-5",
  ]);
  assertEquals(isAllowedClaudeModel("claude-haiku-5-5"), true);
  assertEquals(isAllowedClaudeModel("claude-opus-5-5"), false);
  assertEquals(isAllowedClaudeModel(""), false);
});

Deno.test("비용 계산: 입력 · 출력 단가, 캐시는 입력 단가", () => {
  assertEquals(
    usageCostUsd("claude-haiku-5-5", {
      input_tokens: 1_000_000,
      output_tokens: 1_000_000,
    }),
    0.6,
  );
  assertEquals(
    usageCostUsd("claude-sonnet-5-5", {
      input_tokens: 500_000,
      cache_creation_input_tokens: 250_000,
      cache_read_input_tokens: 250_000,
      output_tokens: 100_000,
    }),
    3,
  );
  assertEquals(usageCostUsd("claude-haiku-5-5", {}), 0);
  assertEquals(worstCaseCostUsd("claude-haiku-5-5", 0, 1_000_000), 0.5);
});

Deno.test("월 예산: 기본 30, 30 초과는 30, 이상한 값은 0", () => {
  assertEquals(parseMonthlyBudget(undefined), 30);
  assertEquals(parseMonthlyBudget(""), 30);
  assertEquals(parseMonthlyBudget("30"), 30);
  assertEquals(parseMonthlyBudget("100"), 30);
  assertEquals(parseMonthlyBudget("5"), 5);
  assertEquals(parseMonthlyBudget(" 2.5 "), 2.5);
  for (
    const bad of ["abc", "0", "-3", "NaN", "Infinity", "1e3x", "$5", "5 usd"]
  ) {
    assertEquals(parseMonthlyBudget(bad), 0, bad);
  }
});

Deno.test("월 시작은 Asia/Seoul 달력 월", () => {
  // KST 12월 1일 0시 = 11월 30일 15:00 UTC
  const start = "2026-11-30T15:00:00.000Z";
  assertEquals(
    seoulMonthStart(Date.parse("2026-12-15T03:00:00Z")).toISOString(),
    start,
  );
  assertEquals(
    seoulMonthStart(Date.parse("2026-11-30T15:00:00Z")).toISOString(),
    start,
  );
  assertEquals(
    seoulMonthStart(Date.parse("2026-11-30T14:59:59Z")).toISOString(),
    "2026-10-31T15:00:00.000Z",
  );
  assertEquals(
    seoulMonthStart(Date.parse("2026-12-31T14:59:59Z")).toISOString(),
    start,
  );
});

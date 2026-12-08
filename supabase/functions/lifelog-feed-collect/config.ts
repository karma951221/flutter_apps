// 수집 함수 설정. env 는 getter 로 받아 테스트가 Deno.env 를 건드리지 않게 한다.

import {
  assertAllowedClaudeModel,
  parseMonthlyBudget,
} from "./judges/usage.ts";

export type FeedJudgeKind = "ollama" | "claude" | "rules";

export type FeedConfig = {
  judge: FeedJudgeKind;
  judgeModel: string | null;
  ollamaUrl: string;
  anthropicKey: string | null;
  /** Claude 월 예산(USD). 0 이면 호출하지 않는다. 30 이 상한. */
  monthlyBudgetUsd: number;
  sources: string[];
  judgeBatch: number;
  timeBudgetMs: number;
  maxAttempts: number;
  requestGapMs: number;
};

const defaultOllamaUrl = "http://host.docker.internal:11434";

function positiveInt(raw: string | undefined, fallback: number): number {
  if (raw === undefined || !/^\d+$/.test(raw.trim())) return fallback;
  const n = Number(raw.trim());
  return Number.isSafeInteger(n) && n > 0 ? n : fallback;
}

function nonEmpty(raw: string | undefined): string | null {
  const v = raw?.trim();
  return v ? v : null;
}

export function loadConfig(env: (k: string) => string | undefined): FeedConfig {
  const anthropicKey = nonEmpty(env("ANTHROPIC_API_KEY"));
  const requested = env("FEED_JUDGE")?.trim();

  const judgeModel = nonEmpty(env("FEED_JUDGE_MODEL"));
  // 키가 없어 rules 로 내려가더라도 허용 밖 Claude 모델은 조용히 넘기지 않는다
  if (requested === "claude" && judgeModel !== null) {
    assertAllowedClaudeModel(judgeModel);
  }

  let judge: FeedJudgeKind = "rules";
  if (requested === "ollama") judge = "ollama";
  if (requested === "claude" && anthropicKey !== null) judge = "claude";

  const sources = (env("FEED_SOURCES") ?? "")
    .split(",")
    .map((s) => s.trim())
    .filter((s) => s.length > 0);

  return {
    judge,
    judgeModel,
    ollamaUrl: nonEmpty(env("OLLAMA_URL")) ?? defaultOllamaUrl,
    anthropicKey,
    monthlyBudgetUsd: parseMonthlyBudget(env("FEED_MONTHLY_BUDGET_USD")),
    sources: sources.length > 0 ? sources : ["dc_best"],
    judgeBatch: positiveInt(env("FEED_JUDGE_BATCH"), 5),
    timeBudgetMs: positiveInt(env("FEED_TIME_BUDGET_MS"), 120000),
    maxAttempts: positiveInt(env("FEED_MAX_ATTEMPTS"), 3),
    requestGapMs: positiveInt(env("FEED_REQUEST_GAP_MS"), 1000),
  };
}

// 판단기 진입점: 공통 타입을 다시 내보내고, 설정대로 구현을 고른다.

import type { FeedConfig } from "../config.ts";
import {
  defaultClaudeModel,
  FeedConfigError,
  type UsageLedger,
} from "./usage.ts";
import { ClaudeJudge } from "./claude.ts";
import { OllamaJudge } from "./ollama.ts";
import { RulesJudge } from "./rules.ts";
import type { FeedJudge } from "./types.ts";

export {
  type FeedJudge,
  FUNNY_TYPES,
  type FunnyType,
  type JudgeImage,
  type JudgeInput,
  type Judgement,
  JudgeUnavailableError,
} from "./types.ts";
export { parseJudgement } from "./parse.ts";
export { loadJudgeImages } from "./images.ts";

export const defaultOllamaModel = "gemma4";

/**
 * cfg.judge 대로 판단기를 만든다. ollama 는 모델이 비면 gemma4. claude 는 모델이 비면
 * claude-haiku-5-5, 허용 목록 밖의 모델이면 FeedConfigError(조용히 rules 로 내려가지 않는다),
 * 키가 없으면 rules(loadConfig 가 이미 그렇게 내린다). claude 는 사용량 장부가 있어야 한다.
 */
export function createJudge(
  cfg: FeedConfig,
  http?: typeof fetch,
  ledger?: UsageLedger,
  now?: () => number,
): FeedJudge {
  switch (cfg.judge) {
    case "ollama":
      return new OllamaJudge(
        cfg.ollamaUrl,
        cfg.judgeModel ?? defaultOllamaModel,
        http,
      );
    case "claude":
      if (cfg.anthropicKey === null) return new RulesJudge();
      if (ledger === undefined) {
        throw new FeedConfigError("claude judge needs a usage ledger");
      }
      return new ClaudeJudge(
        cfg.anthropicKey,
        cfg.judgeModel ?? defaultClaudeModel, // 허용 목록 검사는 ClaudeJudge 가 한다
        { ledger, monthlyBudgetUsd: cfg.monthlyBudgetUsd, now },
        http,
      );
    case "rules":
      return new RulesJudge();
  }
}

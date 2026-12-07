// 판단기 진입점: 공통 타입을 다시 내보내고, 설정대로 구현을 고른다.

import type { FeedConfig } from "../config.ts";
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
 * cfg.judge 대로 판단기를 만든다. ollama 는 모델이 비면 gemma4,
 * claude 는 모델이나 키가 비면 rules 로 내려간다(claude 모델은 원격 단계에서 고른다).
 */
export function createJudge(cfg: FeedConfig, http?: typeof fetch): FeedJudge {
  switch (cfg.judge) {
    case "ollama":
      return new OllamaJudge(
        cfg.ollamaUrl,
        cfg.judgeModel ?? defaultOllamaModel,
        http,
      );
    case "claude":
      if (cfg.judgeModel === null || cfg.anthropicKey === null) {
        return new RulesJudge();
      }
      return new ClaudeJudge(cfg.anthropicKey, cfg.judgeModel, http);
    case "rules":
      return new RulesJudge();
  }
}

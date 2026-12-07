import { assertEquals, assertInstanceOf } from "@std/assert";
import { type FeedConfig, loadConfig } from "../config.ts";
import { ClaudeJudge } from "./claude.ts";
import { createJudge } from "./judge.ts";
import { OllamaJudge } from "./ollama.ts";
import { RulesJudge } from "./rules.ts";

const cfg = (over: Partial<FeedConfig>): FeedConfig => ({
  ...loadConfig(() => undefined),
  ...over,
});

Deno.test("createJudge: rules", () => {
  assertInstanceOf(createJudge(cfg({ judge: "rules" })), RulesJudge);
});

Deno.test("createJudge: ollama, 모델이 비면 gemma4", () => {
  const j = createJudge(cfg({ judge: "ollama", judgeModel: null }));
  assertInstanceOf(j, OllamaJudge);
  assertEquals(j.name, "ollama:gemma4");
  assertEquals(
    createJudge(cfg({ judge: "ollama", judgeModel: "qwen3" })).name,
    "ollama:qwen3",
  );
});

Deno.test("createJudge: claude, 모델 · 키가 있어야 한다", () => {
  const j = createJudge(
    cfg({ judge: "claude", judgeModel: "claude-x", anthropicKey: "k" }),
  );
  assertInstanceOf(j, ClaudeJudge);
  assertEquals(j.name, "claude:claude-x");
  // claude 모델은 원격 단계에서 고른다: 비면 rules 로 내려간다
  assertInstanceOf(
    createJudge(cfg({ judge: "claude", judgeModel: null, anthropicKey: "k" })),
    RulesJudge,
  );
  assertInstanceOf(
    createJudge(
      cfg({ judge: "claude", judgeModel: "claude-x", anthropicKey: null }),
    ),
    RulesJudge,
  );
});

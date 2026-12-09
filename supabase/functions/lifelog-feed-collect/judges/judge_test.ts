import { assertEquals, assertInstanceOf, assertThrows } from "@std/assert";
import { FakeFeedStore } from "../testing/fake_store.ts";
import { FeedConfigError } from "./usage.ts";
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

const ledger = new FakeFeedStore();

Deno.test("createJudge: claude, 모델이 비면 haiku · 키가 없으면 rules", () => {
  const j = createJudge(
    cfg({ judge: "claude", judgeModel: "claude-sonnet-5", anthropicKey: "k" }),
    undefined,
    ledger,
  );
  assertInstanceOf(j, ClaudeJudge);
  assertEquals(j.name, "claude:claude-sonnet-5");
  assertEquals(
    createJudge(
      cfg({ judge: "claude", judgeModel: null, anthropicKey: "k" }),
      undefined,
      ledger,
    ).name,
    "claude:claude-haiku-5-5",
  );
  assertInstanceOf(
    createJudge(
      cfg({ judge: "claude", judgeModel: null, anthropicKey: null }),
      undefined,
      ledger,
    ),
    RulesJudge,
  );
});

Deno.test("createJudge: 허용 3개는 통과", () => {
  for (
    const m of ["claude-haiku-5-5", "claude-sonnet-5-5", "claude-sonnet-5"]
  ) {
    const j = createJudge(
      cfg({ judge: "claude", judgeModel: m, anthropicKey: "k" }),
      undefined,
      ledger,
    );
    assertEquals(j.name, `claude:${m}`);
  }
});

Deno.test("createJudge: opus · fable · mythos · 임의 문자열은 rules 로 숨지 않고 실패", () => {
  for (
    const m of [
      "claude-opus-5-5",
      "claude-opus-4-1",
      "claude-fable-5",
      "claude-mythos-5",
      "claude-haiku-5-5-20261201", // 날짜 접미사
      "claude-haiku",
      "claude-",
      "claude-haiku-5-",
      "gpt-5",
      "__proto__",
      "toString",
    ]
  ) {
    assertThrows(
      () =>
        createJudge(
          cfg({ judge: "claude", judgeModel: m, anthropicKey: "k" }),
          undefined,
          ledger,
        ),
      FeedConfigError,
      "not allowed",
    );
  }
});

Deno.test("createJudge: claude 는 장부가 없으면 만들지 않는다", () => {
  assertThrows(
    () => createJudge(cfg({ judge: "claude", anthropicKey: "k" })),
    FeedConfigError,
  );
});

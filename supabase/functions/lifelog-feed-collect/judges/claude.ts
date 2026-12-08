// Claude(Messages API) 판단기. 글마다 한 번 부른다. 이미지는 base64 image 블록으로.
// 비용 상한: 호출 전에 이번 달 누적 + 최악 비용이 예산을 넘는지 보고(넘으면 호출하지 않는다),
// 호출 후에 응답 usage 로 실제 비용을 장부에 적는다.

import { postModel } from "./model_http.ts";
import { parseJudgement } from "./parse.ts";
import { buildJudgePrompt, buildTastePrompt } from "./prompt.ts";
import {
  type FeedJudge,
  type JudgeImage,
  type JudgeInput,
  type Judgement,
  JudgeUnavailableError,
} from "./types.ts";
import {
  assertAllowedClaudeModel,
  inputTokensOf,
  outputTokensOf,
  seoulMonthStart,
  type TokenUsage,
  usageCostUsd,
  type UsageLedger,
  worstCaseCostUsd,
} from "./usage.ts";

const endpoint = "https://api.anthropic.com/v1/messages";
const apiVersion = "2023-06-01";
const maxTokens = 400;
const timeoutMs = 60_000;
/** 호출 전 입력 토큰 추정: 글자 하나 = 토큰 하나(한글 기준 넉넉히) + 이미지 한 장 6000 + 고정 여유. */
const imageTokenEstimate = 6000;
const overheadTokens = 500;

export type ClaudeBudget = {
  ledger: UsageLedger;
  /** 월 예산(USD). 0 이하면 호출하지 않는다. */
  monthlyBudgetUsd: number;
  now?: () => number;
};

type ContentBlock =
  | { type: "text"; text: string }
  | {
    type: "image";
    source: { type: "base64"; media_type: string; data: string };
  };

/**
 * 생각 설정. sonnet-5-5 는 disabled 가 400 이라 between_tools 만 보낸다.
 * 그 밖(haiku-5-5 · sonnet-5)은 disabled.
 */
export function thinkingFor(model: string): { type: string } {
  return model === "claude-sonnet-5-5"
    ? { type: "between_tools" }
    : { type: "disabled" };
}

export class ClaudeJudge implements FeedJudge {
  readonly name: string;
  private readonly http: typeof fetch;
  private readonly now: () => number;
  /** 사용량 기록이 실패하면 이유를 담는다. 이후 호출은 모두 막는다(비용을 모르는 채 쓰지 않는다). */
  private ledgerBroken: string | null = null;
  private lastReason = "unknown";

  constructor(
    private readonly apiKey: string,
    private readonly model: string,
    private readonly budget: ClaudeBudget,
    http?: typeof fetch,
  ) {
    assertAllowedClaudeModel(model);
    this.name = `claude:${model}`;
    this.http = http ?? fetch;
    this.now = budget.now ?? (() => Date.now());
  }

  async judge(
    posts: JudgeInput[],
    tasteSummary: string | null,
  ): Promise<Map<string, Judgement | null>> {
    const out = new Map<string, Judgement | null>();
    for (const p of posts) {
      const text = await this.message(
        buildJudgePrompt(p, tasteSummary),
        p.images,
        p.key,
      );
      let result: Judgement | null = null;
      if (text === null) {
        this.warnFailed(p.key, this.lastReason);
      } else {
        result = parseJudgement(p.key, text);
        if (result === null) this.warnFailed(p.key, "parse failed");
      }
      out.set(p.key, result);
    }
    return out;
  }

  async summarizeTaste(liked: Judgement[], titles: string[]): Promise<string> {
    const text = await this.message(
      buildTastePrompt(liked, titles),
      [],
      null,
    );
    if (text === null || !text.trim()) {
      throw new JudgeUnavailableError("claude gave no taste summary");
    }
    return text.trim();
  }

  private warnFailed(key: string, reason: string): void {
    console.warn(
      `lifelog-feed claude judge failed key=${key} reason=${reason}`,
    );
  }

  /** 호출 전 예산 확인. 못 부르면 JudgeUnavailableError. */
  private async assertBudget(
    prompt: string,
    images: JudgeImage[],
  ): Promise<void> {
    if (this.ledgerBroken !== null) {
      throw new JudgeUnavailableError(
        `claude usage ledger broken: ${this.ledgerBroken}`,
      );
    }
    const estimate = prompt.length + images.length * imageTokenEstimate +
      overheadTokens;
    const worst = worstCaseCostUsd(this.model, estimate, maxTokens);
    let spent: number;
    try {
      spent = await this.budget.ledger.spendSince(
        seoulMonthStart(this.now()),
      );
    } catch (e) {
      throw new JudgeUnavailableError(
        `claude usage read failed: ${e instanceof Error ? e.message : e}`,
        { cause: e },
      );
    }
    const limit = this.budget.monthlyBudgetUsd;
    if (!(limit > 0) || spent + worst > limit + 1e-9) {
      throw new JudgeUnavailableError(
        `claude monthly budget exhausted: spent $${
          spent.toFixed(4)
        } + next up to $${worst.toFixed(4)} > $${limit}`,
      );
    }
  }

  private async record(usage: TokenUsage, postKey: string | null) {
    try {
      await this.budget.ledger.record({
        model: this.model,
        inputTokens: inputTokensOf(usage),
        outputTokens: outputTokensOf(usage),
        costUsd: usageCostUsd(this.model, usage),
        postKey,
      });
    } catch (e) {
      this.ledgerBroken = e instanceof Error ? e.message : String(e);
      console.error(
        `lifelog-feed claude usage record failed: ${this.ledgerBroken}`,
      );
    }
  }

  /** 모델 답 글. 글 탓 실패면 null(이유는 lastReason). */
  private async message(
    prompt: string,
    images: JudgeImage[],
    postKey: string | null,
  ): Promise<string | null> {
    await this.assertBudget(prompt, images);
    this.lastReason = "unknown";
    const content: ContentBlock[] = [
      ...images.map((i): ContentBlock => ({
        type: "image",
        source: { type: "base64", media_type: i.mime, data: i.base64 },
      })),
      { type: "text", text: prompt },
    ];
    const data = await postModel({
      http: this.http,
      url: endpoint,
      headers: { "x-api-key": this.apiKey, "anthropic-version": apiVersion },
      body: {
        model: this.model,
        max_tokens: maxTokens,
        thinking: thinkingFor(this.model),
        output_config: { effort: "low" },
        messages: [{ role: "user", content }],
      },
      timeoutMs,
      // 키 오류 · 권한 · 모델 없음 · 한도 초과는 글 탓이 아니다
      unavailableStatuses: [401, 403, 404, 429],
      // HTTP 오류여도 usage 가 있으면 기록한다
      inspect: async (_status, body) => {
        const usage = (body as { usage?: unknown } | null)?.usage;
        if (usage && typeof usage === "object") {
          await this.record(usage as TokenUsage, postKey);
        }
      },
      onUnusable: (reason) => this.lastReason = reason,
    }) as
      | { content?: unknown; stop_reason?: unknown }
      | null;
    if (data?.stop_reason === "refusal") {
      this.lastReason = "refusal";
      return null;
    }
    const blocks = data?.content;
    if (!Array.isArray(blocks)) {
      if (this.lastReason === "unknown") this.lastReason = "no content";
      return null;
    }
    const text = blocks
      .filter((b) => b?.type === "text" && typeof b.text === "string")
      .map((b) => b.text as string)
      .join("");
    if (!text) this.lastReason = "empty answer";
    return text || null;
  }
}

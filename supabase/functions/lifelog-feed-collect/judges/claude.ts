// Claude(Messages API) 판단기. 글마다 한 번 부른다. 이미지는 base64 image 블록으로.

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

const endpoint = "https://api.anthropic.com/v1/messages";
const apiVersion = "2023-06-01";
const maxTokens = 400;
const timeoutMs = 60_000;

type ContentBlock =
  | { type: "text"; text: string }
  | {
    type: "image";
    source: { type: "base64"; media_type: string; data: string };
  };

export class ClaudeJudge implements FeedJudge {
  readonly name: string;
  private readonly http: typeof fetch;

  constructor(
    private readonly apiKey: string,
    private readonly model: string,
    http?: typeof fetch,
  ) {
    this.name = `claude:${model}`;
    this.http = http ?? fetch;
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
      );
      out.set(p.key, text === null ? null : parseJudgement(p.key, text));
    }
    return out;
  }

  async summarizeTaste(liked: Judgement[], titles: string[]): Promise<string> {
    const text = await this.message(buildTastePrompt(liked, titles), []);
    if (text === null || !text.trim()) {
      throw new JudgeUnavailableError("claude gave no taste summary");
    }
    return text.trim();
  }

  /** 모델 답 글. 글 탓 실패면 null. */
  private async message(
    prompt: string,
    images: JudgeImage[],
  ): Promise<string | null> {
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
        messages: [{ role: "user", content }],
      },
      timeoutMs,
      // 키 오류 · 권한 · 모델 없음 · 한도 초과는 글 탓이 아니다
      unavailableStatuses: [401, 403, 404, 429],
    });
    const blocks = (data as { content?: unknown } | null)?.content;
    if (!Array.isArray(blocks)) return null;
    const text = blocks
      .filter((b) => b?.type === "text" && typeof b.text === "string")
      .map((b) => b.text as string)
      .join("");
    return text || null;
  }
}

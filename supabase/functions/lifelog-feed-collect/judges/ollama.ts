// Ollama(/api/chat) 판단기. 글마다 한 번 부른다. 이미지는 base64 로 messages[].images 에.

import { postModel } from "./model_http.ts";
import { parseJudgement } from "./parse.ts";
import { buildJudgePrompt, buildTastePrompt } from "./prompt.ts";
import {
  type FeedJudge,
  type JudgeInput,
  type Judgement,
  JudgeUnavailableError,
} from "./types.ts";

// 로컬 모델은 첫 로드가 느리다.
const timeoutMs = 120_000;

export class OllamaJudge implements FeedJudge {
  readonly name: string;
  private readonly http: typeof fetch;

  constructor(
    private readonly baseUrl: string,
    private readonly model: string,
    http?: typeof fetch,
  ) {
    this.name = `ollama:${model}`;
    this.http = http ?? fetch;
  }

  async judge(
    posts: JudgeInput[],
    tasteSummary: string | null,
  ): Promise<Map<string, Judgement | null>> {
    const out = new Map<string, Judgement | null>();
    for (const p of posts) {
      const text = await this.chat(
        buildJudgePrompt(p, tasteSummary),
        p.images.map((i) => i.base64),
        true,
      );
      out.set(p.key, text === null ? null : parseJudgement(p.key, text));
    }
    return out;
  }

  async summarizeTaste(liked: Judgement[], titles: string[]): Promise<string> {
    const text = await this.chat(buildTastePrompt(liked, titles), [], false);
    if (text === null || !text.trim()) {
      throw new JudgeUnavailableError("ollama gave no taste summary");
    }
    return text.trim();
  }

  /** 모델 답 글. 글 탓 실패면 null. */
  private async chat(
    content: string,
    images: string[],
    jsonFormat: boolean,
  ): Promise<string | null> {
    const data = await postModel({
      http: this.http,
      url: `${this.baseUrl.replace(/\/+$/, "")}/api/chat`,
      body: {
        model: this.model,
        stream: false,
        // gemma4 같은 thinking 모델은 생각을 켜면 글당 ~30초, 끄면 ~6초다(짤 3개 측정).
        think: false,
        ...(jsonFormat ? { format: "json" } : {}),
        messages: [{ role: "user", content, images }],
      },
      timeoutMs,
      // 404 = 모델을 아직 안 받음
      unavailableStatuses: [404],
    });
    const text = (data as { message?: { content?: unknown } } | null)?.message
      ?.content;
    return typeof text === "string" ? text : null;
  }
}

// 모델 API 한 번 부르기. 글 탓이 아닌 실패는 JudgeUnavailableError 로, 글 탓일 수 있는
// 실패(그 밖의 4xx · JSON 아닌 응답)는 null 로 돌려준다. ollama · claude 가 함께 쓴다.

import { JudgeUnavailableError } from "./types.ts";

export type PostModelOptions = {
  http: typeof fetch;
  url: string;
  headers?: Record<string, string>;
  body: unknown;
  timeoutMs: number;
  /** 이 상태 코드면 서버 · 모델 · 키 문제로 본다(5xx 는 항상). */
  unavailableStatuses: number[];
  /**
   * 응답을 받은 직후(오류 응답 포함) 상태와 읽은 JSON(못 읽으면 null)을 본다.
   * claude 가 오류 응답에 usage 가 있으면 비용을 기록하는 데 쓴다. 던지면 호출이 던진다.
   */
  inspect?: (status: number, data: unknown | null) => void | Promise<void>;
  /** 글 탓 실패(null 반환)의 이유를 로그 한 줄로 남기는 데 쓴다. 키 · 본문은 넘기지 않는다. */
  onUnusable?: (reason: string) => void;
};

export async function postModel(
  opts: PostModelOptions,
): Promise<unknown | null> {
  let res: Response;
  try {
    res = await opts.http(opts.url, {
      method: "POST",
      headers: { "content-type": "application/json", ...opts.headers },
      body: JSON.stringify(opts.body),
      signal: AbortSignal.timeout(opts.timeoutMs),
    });
  } catch (e) {
    throw new JudgeUnavailableError(
      `model request failed: ${e instanceof Error ? e.message : e}`,
      { cause: e },
    );
  }
  let text = "";
  try {
    text = await res.text();
  } catch {
    // 본문을 못 읽으면 빈 본문으로 본다
  }
  let data: unknown | null = null;
  try {
    data = JSON.parse(text);
  } catch {
    // JSON 이 아니다
  }
  if (opts.inspect) await opts.inspect(res.status, data);

  if (res.status >= 500 || opts.unavailableStatuses.includes(res.status)) {
    throw new JudgeUnavailableError(
      `model returned ${res.status}: ${text.slice(0, 200)}`,
    );
  }
  if (!res.ok) {
    opts.onUnusable?.(`http ${res.status}${errorDetail(data, text)}`);
    return null;
  }
  if (data === null) opts.onUnusable?.("response not json");
  return data;
}

const maxDetailChars = 300;

/** 오류 본문의 type · message 를 " type=… message=…"(최대 300자)로. 헤더 · 요청은 담지 않는다. */
export function errorDetail(data: unknown | null, text: string): string {
  const err = (data as { error?: unknown } | null)?.error;
  let detail = "";
  if (err && typeof err === "object") {
    const e = err as { type?: unknown; message?: unknown };
    const type = typeof e.type === "string" ? e.type : "";
    const msg = typeof e.message === "string" ? e.message : "";
    detail = `${type ? ` type=${type}` : ""}${msg ? ` message=${msg}` : ""}`;
  } else if (text.trim()) {
    detail = ` body=${text.trim()}`;
  }
  return detail.replace(/\s+/g, " ").slice(0, maxDetailChars);
}

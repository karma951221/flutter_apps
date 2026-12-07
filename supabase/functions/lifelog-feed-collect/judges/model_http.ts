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
  if (res.status >= 500 || opts.unavailableStatuses.includes(res.status)) {
    const detail = (await res.text().catch(() => "")).slice(0, 200);
    throw new JudgeUnavailableError(`model returned ${res.status}: ${detail}`);
  }
  if (!res.ok) {
    await res.body?.cancel();
    return null;
  }
  try {
    return await res.json();
  } catch {
    return null;
  }
}

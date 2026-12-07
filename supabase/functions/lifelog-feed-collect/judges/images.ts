// 판단용 이미지 받기. 앞 3장만, 이미지가 아니거나 너무 크거나 실패하면 건너뛴다.
// 이미지는 판단에만 쓰고 저장하지 않는다.

import { encodeBase64 } from "@std/encoding/base64";
import type { JudgeImage } from "./types.ts";

export const maxJudgeImages = 3;
export const maxImageBytes = 5 * 1024 * 1024;
const timeoutMs = 10_000;

/** headers 는 소스의 imageHeaders(예: 디시 Referer). 던지지 않는다. */
export async function loadJudgeImages(
  urls: string[],
  headers: Record<string, string>,
  http: typeof fetch = fetch,
): Promise<JudgeImage[]> {
  const out: JudgeImage[] = [];
  for (const url of urls.slice(0, maxJudgeImages)) {
    const img = await loadOne(url, headers, http);
    if (img) out.push(img);
  }
  return out;
}

async function loadOne(
  url: string,
  headers: Record<string, string>,
  http: typeof fetch,
): Promise<JudgeImage | null> {
  try {
    const res = await http(url, {
      headers,
      signal: AbortSignal.timeout(timeoutMs),
    });
    const mime = (res.headers.get("content-type") ?? "")
      .split(";")[0]
      .trim()
      .toLowerCase();
    const declared = Number(res.headers.get("content-length") ?? NaN);
    if (
      !res.ok || !mime.startsWith("image/") ||
      (Number.isFinite(declared) && declared > maxImageBytes)
    ) {
      await res.body?.cancel();
      return null;
    }
    const bytes = await readCapped(res, maxImageBytes);
    if (bytes === null || bytes.length === 0) return null;
    return { mime, base64: encodeBase64(bytes) };
  } catch {
    return null;
  }
}

/** 본문을 읽되 cap 을 넘으면 그만 읽고 null. */
async function readCapped(
  res: Response,
  cap: number,
): Promise<Uint8Array | null> {
  if (!res.body) return new Uint8Array(0);
  const reader = res.body.getReader();
  const chunks: Uint8Array[] = [];
  let total = 0;
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    total += value.length;
    if (total > cap) {
      await reader.cancel();
      return null;
    }
    chunks.push(value);
  }
  const out = new Uint8Array(total);
  let off = 0;
  for (const c of chunks) {
    out.set(c, off);
    off += c.length;
  }
  return out;
}

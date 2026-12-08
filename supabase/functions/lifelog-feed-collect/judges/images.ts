// 판단용 이미지 받기. 앞 3장만, 이미지가 아니거나 너무 크거나 실패하면 건너뛴다.
// 이미지는 판단에만 쓰고 저장하지 않는다. 형식은 바이트 서명으로 정한다
// (디시 viewimage.php 는 실제 이미지를 application/octet-stream 으로 준다).

import { encodeBase64 } from "@std/encoding/base64";
import type { JudgeImage } from "./types.ts";

export const maxJudgeImages = 3;
/**
 * 이미지 한 장의 바이트 상한. Claude 는 base64 문자열 5MB 까지 받으므로 원본은 그 3/4 로 둔다.
 * 선언된 content-length 로 먼저 거르고, 본문은 상한을 넘는 즉시 읽기를 멈춘다.
 */
export const maxImageBytes = Math.floor(5 * 1024 * 1024 * 3 / 4);
const timeoutMs = 10_000;

/**
 * headers 는 소스의 imageHeaders(예: 디시 Referer), http 는 소스의 imageFetch
 * (디시 UA · 요청 간격을 지키는 fetch). 던지지 않는다.
 */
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
    const type = (res.headers.get("content-type") ?? "")
      .split(";")[0]
      .trim()
      .toLowerCase();
    const declared = Number(res.headers.get("content-length") ?? NaN);
    const skip = async (reason: string) => {
      await res.body?.cancel();
      warnSkip(url, `${reason} status=${res.status} type=${type || "-"}`);
      return null;
    };
    if (!res.ok) return await skip("not ok");
    if (!acceptsType(type)) return await skip("not image type");
    if (Number.isFinite(declared) && declared > maxImageBytes) {
      return await skip(`too large bytes=${declared}`);
    }
    const bytes = await readCapped(res, maxImageBytes);
    if (bytes === null) {
      warnSkip(url, `too large body type=${type || "-"}`);
      return null;
    }
    if (bytes.length === 0) {
      warnSkip(url, `empty body type=${type || "-"}`);
      return null;
    }
    const sniffed = sniffImageMime(bytes);
    const mime = sniffed ?? (type.startsWith("image/") ? type : null);
    if (mime === null) {
      warnSkip(
        url,
        `unknown signature type=${type || "-"} bytes=${bytes.length}`,
      );
      return null;
    }
    return { mime, base64: encodeBase64(bytes) };
  } catch (e) {
    warnSkip(url, `error ${e instanceof Error ? e.message : String(e)}`);
    return null;
  }
}

/** image/* 이거나, 형식을 안 밝힌 바이너리(octet-stream · 없음)면 받아 본다. */
function acceptsType(type: string): boolean {
  return type === "" || type === "application/octet-stream" ||
    type.startsWith("image/");
}

function warnSkip(url: string, reason: string): void {
  let host = url;
  try {
    host = new URL(url).host;
  } catch {
    // 주소가 이상하면 그대로 적는다
  }
  console.warn(`lifelog-feed image skipped host=${host} ${reason}`);
}

const startsWith = (b: Uint8Array, sig: number[], at = 0) =>
  b.length >= at + sig.length && sig.every((v, i) => b[at + i] === v);
const ascii = (s: string) => [...s].map((c) => c.charCodeAt(0));

/** 바이트 서명으로 이미지 형식을 알아본다. 모르면 null. */
export function sniffImageMime(b: Uint8Array): string | null {
  if (startsWith(b, [0xff, 0xd8, 0xff])) return "image/jpeg";
  if (startsWith(b, [0x89, 0x50, 0x4e, 0x47])) return "image/png";
  if (startsWith(b, ascii("GIF8"))) return "image/gif";
  if (startsWith(b, ascii("RIFF")) && startsWith(b, ascii("WEBP"), 8)) {
    return "image/webp";
  }
  return null;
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

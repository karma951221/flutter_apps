// 판단용 이미지 받기. 앞 3장만, 이미지가 아니거나 너무 크거나 실패하면 건너뛴다.
// 이미지는 판단에만 쓰고 저장하지 않는다. 형식은 바이트 서명으로 정한다
// (디시 viewimage.php 는 실제 이미지를 application/octet-stream 으로 준다).

import { encodeBase64 } from "@std/encoding/base64";
import type { JudgeImage } from "./types.ts";

export const maxJudgeImages = 3;
/** Claude 는 한 변이 8000px 를 넘는 이미지를 400 으로 거부한다(긴 웹툰형 짤). */
export const maxImageSide = 8000;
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
    // 선언한 형식은 믿지 않는다. Claude 는 jpeg · png · gif · webp 만 받으므로 바이트로 알아본 것만 쓴다
    // (svg · avif 같은 선언은 400 으로 글 전체를 실패시킨다).
    const mime = sniffImageMime(bytes);
    if (mime === null) {
      warnSkip(
        url,
        `unknown signature type=${type || "-"} bytes=${bytes.length}`,
      );
      return null;
    }
    const size = imageSize(bytes, mime);
    if (size !== null && Math.max(size.width, size.height) > maxImageSide) {
      warnSkip(url, `too many pixels ${size.width}x${size.height}`);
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

const u16be = (b: Uint8Array, i: number) => (b[i] << 8) | b[i + 1];
const u16le = (b: Uint8Array, i: number) => b[i] | (b[i + 1] << 8);
const u24le = (b: Uint8Array, i: number) =>
  b[i] | (b[i + 1] << 8) | (b[i + 2] << 16);

/** 헤더만 읽어 가로 · 세로(px)를 알아본다. 모르면 null(그대로 보낸다). */
export function imageSize(
  b: Uint8Array,
  mime: string,
): { width: number; height: number } | null {
  try {
    switch (mime) {
      case "image/png":
        if (b.length < 24) return null;
        return {
          width: ((b[16] << 24) | (b[17] << 16) | (b[18] << 8) | b[19]) >>> 0,
          height: ((b[20] << 24) | (b[21] << 16) | (b[22] << 8) | b[23]) >>> 0,
        };
      case "image/gif":
        if (b.length < 10) return null;
        return { width: u16le(b, 6), height: u16le(b, 8) };
      case "image/jpeg":
        return jpegSize(b);
      case "image/webp":
        return webpSize(b);
    }
  } catch {
    // 이상한 헤더면 모른다고 본다
  }
  return null;
}

function jpegSize(b: Uint8Array): { width: number; height: number } | null {
  let i = 2;
  while (i + 9 < b.length) {
    if (b[i] !== 0xff) {
      i++;
      continue;
    }
    const m = b[i + 1];
    if (m === 0xff) {
      i++;
      continue;
    }
    // 길이 없는 표지: SOI · TEM · RSTn
    if (m === 0xd8 || m === 0x01 || (m >= 0xd0 && m <= 0xd7)) {
      i += 2;
      continue;
    }
    // SOF0–15 (DHT 0xC4 · JPG 0xC8 · DAC 0xCC 제외): 높이 · 너비
    if (m >= 0xc0 && m <= 0xcf && m !== 0xc4 && m !== 0xc8 && m !== 0xcc) {
      return { height: u16be(b, i + 5), width: u16be(b, i + 7) };
    }
    i += 2 + u16be(b, i + 2);
  }
  return null;
}

function webpSize(b: Uint8Array): { width: number; height: number } | null {
  if (b.length < 30) return null;
  const fourcc = String.fromCharCode(b[12], b[13], b[14], b[15]);
  if (fourcc === "VP8X") {
    return { width: u24le(b, 24) + 1, height: u24le(b, 27) + 1 };
  }
  if (fourcc === "VP8 ") {
    return { width: u16le(b, 26) & 0x3fff, height: u16le(b, 28) & 0x3fff };
  }
  if (fourcc === "VP8L" && b[20] === 0x2f) {
    const v = (b[21] | (b[22] << 8) | (b[23] << 16) | (b[24] << 24)) >>> 0;
    return { width: (v & 0x3fff) + 1, height: ((v >>> 14) & 0x3fff) + 1 };
  }
  return null;
}

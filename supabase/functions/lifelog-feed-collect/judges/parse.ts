// 모델 답에서 판단 JSON 을 꺼내 값 범위를 맞춘다. ollama · claude 가 함께 쓴다.

import { FUNNY_TYPES, type Judgement } from "./types.ts";

const maxTags = 5;
const knownTypes = new Set<string>(FUNNY_TYPES);

/** 코드펜스 · 앞뒤 잡문 속 첫 JSON 객체를 판단으로 바꾼다. 못 꺼내면 null. */
export function parseJudgement(key: string, raw: string): Judgement | null {
  for (const obj of jsonObjects(raw)) {
    const funny = toFunny(obj.funny);
    if (funny === null) continue;
    return {
      key,
      funny,
      types: toTypes(obj.types),
      tags: strings(obj.tags).slice(0, maxTags),
      reason: typeof obj.reason === "string" ? obj.reason.trim() : "",
    };
  }
  return null;
}

/** 문자열 안의 균형 잡힌 {...} 조각 중 JSON 객체로 읽히는 것을 앞에서부터. */
function* jsonObjects(raw: string): Generator<Record<string, unknown>> {
  for (
    let start = raw.indexOf("{");
    start !== -1;
    start = raw.indexOf("{", start + 1)
  ) {
    const end = matchingBrace(raw, start);
    if (end === -1) continue;
    try {
      const v: unknown = JSON.parse(raw.slice(start, end + 1));
      if (v !== null && typeof v === "object" && !Array.isArray(v)) {
        yield v as Record<string, unknown>;
      }
    } catch {
      // 다음 { 부터 다시 본다
    }
  }
}

function matchingBrace(s: string, start: number): number {
  let depth = 0;
  let inString = false;
  for (let i = start; i < s.length; i++) {
    const c = s[i];
    if (inString) {
      if (c === "\\") i++;
      else if (c === '"') inString = false;
    } else if (c === '"') {
      inString = true;
    } else if (c === "{") {
      depth++;
    } else if (c === "}") {
      depth--;
      if (depth === 0) return i;
    }
  }
  return -1;
}

function toFunny(v: unknown): number | null {
  const n = typeof v === "number"
    ? v
    : typeof v === "string" && v.trim() !== ""
    ? Number(v)
    : NaN;
  if (!Number.isFinite(n)) return null;
  return Math.min(1, Math.max(0, n));
}

function toTypes(v: unknown): string[] {
  const types = strings(v).filter((t) => knownTypes.has(t));
  return types.length > 0 ? types : ["기타"];
}

/** 문자열만 남기고 다듬어 중복을 뺀다. */
function strings(v: unknown): string[] {
  if (!Array.isArray(v)) return [];
  const out: string[] = [];
  for (const item of v) {
    if (typeof item !== "string") continue;
    const t = item.trim();
    if (t && !out.includes(t)) out.push(t);
  }
  return out;
}

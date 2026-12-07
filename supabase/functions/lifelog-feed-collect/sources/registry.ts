// 소스 id → 구현.

import type { FeedConfig } from "../config.ts";
import { DcBestSource } from "./dc_best.ts";
import { createPacedFetch, type FetchText, fetchTextFrom } from "./http.ts";
import type { FeedSource } from "./source.ts";

const registry: Record<
  string,
  (fetchText: FetchText, imageFetch: typeof fetch) => FeedSource
> = {
  dc_best: (fetchText, imageFetch) => new DcBestSource(fetchText, imageFetch),
};

/**
 * cfg.sources 의 id 순서대로 소스를 만든다. 모르는 id 는 설정 실수라 던진다.
 * 목록 · 상세(fetchText)와 이미지(pacedFetch)는 한 간격 줄을 나눠 쓴다.
 */
export function createSources(
  cfg: FeedConfig,
  fetchText?: FetchText,
  pacedFetch?: typeof fetch,
): FeedSource[] {
  const pf = pacedFetch ?? createPacedFetch({ gapMs: cfg.requestGapMs });
  const ft = fetchText ?? fetchTextFrom(pf);
  return cfg.sources.map((id) => {
    const make = registry[id];
    if (!make) throw new Error(`unknown feed source: ${id}`);
    return make(ft, pf);
  });
}

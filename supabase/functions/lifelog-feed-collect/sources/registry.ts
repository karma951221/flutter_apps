// 소스 id → 구현.

import type { FeedConfig } from "../config.ts";
import { DcBestSource } from "./dc_best.ts";
import { createFetchText, type FetchText } from "./http.ts";
import type { FeedSource } from "./source.ts";

const registry: Record<string, (fetchText: FetchText) => FeedSource> = {
  dc_best: (fetchText) => new DcBestSource(fetchText),
};

/** cfg.sources 의 id 순서대로 소스를 만든다. 모르는 id 는 설정 실수라 던진다. */
export function createSources(
  cfg: FeedConfig,
  fetchText?: FetchText,
): FeedSource[] {
  const ft = fetchText ?? createFetchText({ gapMs: cfg.requestGapMs });
  return cfg.sources.map((id) => {
    const make = registry[id];
    if (!make) throw new Error(`unknown feed source: ${id}`);
    return make(ft);
  });
}

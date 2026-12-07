// 피드 소스 공통 타입. 소스마다 목록 한 쪽과 글 하나의 상세를 가져온다.

import type { FeedConfig } from "../config.ts";
import { DcBestSource } from "./dc_best.ts";
import { createFetchText, type FetchText } from "./http.ts";

export type ListItem = {
  sourceId: string;
  postNo: number;
  title: string;
  board: string | null;
  url: string;
  postedAt: string | null;
  upvotes: number;
  commentCount: number;
  thumbnailUrl: string | null;
};

export type BestComment = { text: string; upvotes: number };

export type PostDetail = {
  bodyText: string;
  imageUrls: string[];
  bestComments: BestComment[];
};

/** 글이 지워졌거나 없다. 수집기는 이 글을 다시 시도하지 않는다. */
export class PostGoneError extends Error {
  constructor(message = "post is gone") {
    super(message);
    this.name = "PostGoneError";
  }
}

export interface FeedSource {
  readonly id: string;
  /** 이미지(목록 썸네일 · 본문 이미지)를 받을 때 붙일 헤더 */
  readonly imageHeaders: Record<string, string>;
  fetchList(page: number): Promise<ListItem[]>;
  fetchDetail(postNo: number): Promise<PostDetail>;
}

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

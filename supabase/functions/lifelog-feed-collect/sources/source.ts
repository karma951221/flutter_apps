// 피드 소스 공통 타입 · 오류. 소스마다 목록 한 쪽과 글 하나의 상세를 가져온다.
// 구현을 고르는 createSources 는 registry.ts 에 있다(여기서 구현을 import 하지 않는다).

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

/** replies = 첫 댓글 쪽 안에서 센 답글 수. 디시 댓글에는 추천 수가 없다. */
export type BestComment = { text: string; replies: number };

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
  /** 이미지를 받을 fetch. 목록 · 상세와 같은 요청 규칙(UA · 간격)을 지킨다. */
  readonly imageFetch: typeof fetch;
  fetchList(page: number): Promise<ListItem[]>;
  fetchDetail(postNo: number): Promise<PostDetail>;
}

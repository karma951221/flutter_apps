// 디시 실시간 베스트(dcbest) 소스. 목록은 PC, 상세는 모바일 본문 한 장(본문 · 이미지 · 첫 댓글 쪽).

import {
  hasUnresolvedPhotos,
  isDcGonePage,
  parseDcComments,
  parseDcDetail,
  parseDcList,
  parseDcPcImages,
} from "./dc_parser.ts";
import {
  createPacedFetch,
  desktopUserAgent,
  type FetchText,
  minGapMs,
} from "./http.ts";
import {
  type FeedSource,
  type ListItem,
  type PostDetail,
  PostGoneError,
} from "./source.ts";

const galleryId = "dcbest";

export class DcBestSource implements FeedSource {
  readonly id = "dc_best";
  readonly imageHeaders: Record<string, string> = {
    Referer: "https://m.dcinside.com/",
  };

  /** imageFetch 는 fetchText 와 같은 간격 줄이어야 한다(createSources 가 맞춰 준다). */
  constructor(
    private readonly fetchText: FetchText,
    readonly imageFetch: typeof fetch = createPacedFetch({ gapMs: minGapMs }),
  ) {}

  async fetchList(page: number): Promise<ListItem[]> {
    const url =
      `https://gall.dcinside.com/board/lists/?id=${galleryId}&page=${page}`;
    // 모바일 UA 로는 PC 목록이 m.dcinside.com 으로 302 되므로 이 요청만 데스크톱 UA.
    const res = await this.fetchText(url, {
      headers: { "User-Agent": desktopUserAgent },
    });
    if (res.status !== 200) {
      throw new Error(`dc_best list page ${page}: HTTP ${res.status}`);
    }
    return parseDcList(res.text, this.id);
  }

  async fetchDetail(postNo: number): Promise<PostDetail> {
    const url = `https://m.dcinside.com/board/${galleryId}/${postNo}`;
    const res = await this.fetchText(url);
    // 지운 글은 403(+ 삭제 안내 페이지)으로 온다. 404 · 410 · 안내 문구도 같이 본다.
    if (res.status === 404 || res.status === 410 || isDcGonePage(res.text)) {
      throw new PostGoneError(`dc_best ${postNo}: gone (HTTP ${res.status})`);
    }
    if (res.status !== 200) {
      throw new Error(`dc_best ${postNo}: HTTP ${res.status}`);
    }
    const detail = parseDcDetail(res.text);
    let imageUrls = detail.imageUrls;
    // 모바일 본문의 일부 사진은 진짜 주소가 없는 자리표시다. PC 본문에는 주소가 있다.
    if (hasUnresolvedPhotos(res.text)) {
      const pc = await this.fetchText(
        `https://gall.dcinside.com/board/view/?id=${galleryId}&no=${postNo}`,
        { headers: { "User-Agent": desktopUserAgent } },
      );
      if (pc.status === 200) {
        const pcUrls = parseDcPcImages(pc.text);
        if (pcUrls.length > 0) imageUrls = pcUrls;
      }
    }
    return {
      bodyText: detail.bodyText,
      imageUrls,
      bestComments: parseDcComments(res.text),
    };
  }
}

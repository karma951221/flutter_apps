// 디시인사이드 마크업 파서. 갤러리 id 를 받지 않는 순수 함수라 다른 갤러리 소스도 그대로 쓴다.
// 마크업은 바뀐다 — testdata/ 의 fixture(2026-12-08 실제 페이지를 줄인 것)로 고정해 테스트한다.
//
// 목록 (PC, gall.dcinside.com/board/lists/?id=dcbest)
//   행 tr.ub-content[data-no]. 공지(data-type="icon_notice") · 설문 · 광고 행은 번호 칸이 숫자가 아니라 뺀다.
//   제목 td.gall_tit 첫 <a> 안 `<strong>[부갤]</strong> 제목` — strong 이 원 갤러리 약칭.
//   td.gall_date[title] "YYYY-MM-DD HH:MM:SS"(KST), td.gall_recommend 추천, span.reply_num "[댓글/보이스]", div.thumimg img 썸네일.
//
// 본문 (모바일, m.dcinside.com/board/dcbest/<no>)
//   .thum-txtin 안. 이미지는 img[data-original](lazy). 그 안에 광고 슬롯(.adv-groupin · script) 과
//   "출처: … [원본 보기]"(.original-gall-go) 가 섞여 있어 지운다. 디시콘(.written_dccon) 은 이미지에서 뺀다.
//   자리표시(조사 2026-12-09): 움짤은 data-original 이 nstatic.dcinside.com/dc/m/img/dccon_loading_nobg200.png 이고
//   진짜 주소는 data-gif(data-mp4 만 있으면 버린다). 일부 사진은 data-original 이 m_webp.png 이고
//   진짜 주소가 모바일 마크업에 없다 → 모바일 파서는 버리고, dc_best 가 PC 본문(.write_div img 의 src / data-original)에서 받는다. nstatic.dcinside.com/dc/m/img/ 아래 주소는 이미지로 치지 않는다.
//
// 베스트 댓글 — 조사 결과 (2026-12-08)
//   - 디시 댓글에는 추천 수가 없다. PC 댓글 요청(POST gall.dcinside.com/board/comment/, 본문의 e_s_n_o 토큰 필요)
//     JSON 에도 추천 필드가 없다(no, memo, depth, rcnt, c_no …).
//   - 모바일 본문 페이지에 첫 댓글 쪽(약 100개)이 ul.all-comment-lst 로 박혀 있다. li.comment 가 댓글,
//     바로 뒤따르는 li.comment-add 가 그 댓글의 답글이다. 별도 요청 · 로그인 · 토큰이 필요 없다.
//   → 경로: 상세와 같은 모바일 본문 한 장. BestComment.replies 에 그 쪽 안에서 센 답글 수를 넣는다(반응이 많은 댓글).
//     쪽 맨 앞의 부모 없는 답글은 버린다. 디시콘 · 이미지 · 동영상 댓글과 빈 글은 빼고,
//     답글 수 내림차순(같으면 페이지 순서) 5개. 멘션(@닉) 과 꼬리 "- dc App" 은 지운다.

import { type Document, DOMParser, type Element, type Node } from "deno-dom";
import type { BestComment, ListItem, PostDetail } from "./source.ts";

const maxBestComments = 5;

// 같은 모바일 본문을 hasUnresolvedPhotos · parseDcDetail · parseDcComments 가 연달아 읽는다.
// deno-dom(wasm) 파싱이 호출당 CPU 의 큰 몫이라 마지막 한 장은 다시 파싱하지 않는다.
// 읽는 쪽은 캐시된 문서를 고치지 않는다. 요소를 지워야 하는 함수(parseDcDetail ·
// parseDcPcImages · parseDcComments)는 복제본을 고친다.
let lastParsed: { html: string; doc: Document | null } | null = null;

function parse(html: string): Document | null {
  if (lastParsed !== null && lastParsed.html === html) return lastParsed.doc;
  let doc: Document | null = null;
  try {
    doc = new DOMParser().parseFromString(html, "text/html");
  } catch {
    doc = null;
  }
  lastParsed = { html, doc };
  return doc;
}

function toInt(raw: string | null | undefined): number {
  const m = raw?.replace(/,/g, "").match(/\d+/);
  return m ? Number(m[0]) : 0;
}

function kstIso(raw: string | null): string | null {
  const m = raw?.trim().match(/^(\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}:\d{2})$/);
  return m ? `${m[1]}T${m[2]}+09:00` : null;
}

const elementNode = 1;
const textNode = 3;
const blockTags = new Set([
  "P",
  "DIV",
  "LI",
  "UL",
  "OL",
  "H1",
  "H2",
  "H3",
  "H4",
  "H5",
  "H6",
  "BLOCKQUOTE",
  "TABLE",
  "TR",
]);

/** 블록 · <br> 을 줄바꿈으로 바꾼 글. 줄마다 공백을 접고, 빈 줄이 이어지면 하나로. */
function blockText(root: Element): string {
  let out = "";
  const walk = (node: Node) => {
    if (node.nodeType === textNode) {
      out += node.textContent;
      return;
    }
    if (node.nodeType !== elementNode) return;
    const tag = (node as Element).tagName;
    if (tag === "BR") {
      out += "\n";
      return;
    }
    const block = blockTags.has(tag);
    if (block) out += "\n";
    for (const child of node.childNodes) walk(child);
    if (block) out += "\n";
  };
  for (const child of root.childNodes) walk(child);
  return normalizeText(out);
}

function normalizeText(raw: string): string {
  const lines = raw.replace(/\u00a0/g, " ").split("\n").map((l) =>
    l.replace(/[ \t\r\f\v]+/g, " ").trim()
  );
  const kept: string[] = [];
  for (const line of lines) {
    if (line === "" && (kept.length === 0 || kept[kept.length - 1] === "")) {
      continue;
    }
    kept.push(line);
  }
  while (kept.length > 0 && kept[kept.length - 1] === "") kept.pop();
  return kept.join("\n");
}

function removeAll(root: Element, selector: string) {
  for (const el of [...root.querySelectorAll(selector)]) {
    (el as Element).remove();
  }
}

export function parseDcList(html: string, sourceId: string): ListItem[] {
  const doc = parse(html);
  if (!doc) return [];
  const items: ListItem[] = [];
  for (const node of doc.querySelectorAll("tr.ub-content[data-no]")) {
    const row = node as Element;
    if (row.getAttribute("data-type") === "icon_notice") continue;
    const numText = row.querySelector("td.gall_num")?.textContent.trim() ?? "";
    const postNo = Number(row.getAttribute("data-no"));
    if (
      !/^\d+$/.test(numText) || !Number.isSafeInteger(postNo) || postNo <= 0
    ) continue;

    const link = row.querySelector("td.gall_tit a:not(.reply_numbox)");
    if (!link) continue;
    const boardRaw = link.querySelector("strong")?.textContent.trim() ?? "";
    const board = boardRaw.replace(/^\[|\]$/g, "").trim() || null;
    const titleEl = link.cloneNode(true) as Element;
    removeAll(titleEl, "strong, em, div.thumimg");
    const title = titleEl.textContent.replace(/\s+/g, " ").trim();
    if (!title) continue;

    items.push({
      sourceId,
      postNo,
      title,
      board,
      url: `https://m.dcinside.com/board/dcbest/${postNo}`,
      postedAt: kstIso(
        row.querySelector("td.gall_date")?.getAttribute("title") ?? null,
      ),
      upvotes: toInt(row.querySelector("td.gall_recommend")?.textContent),
      commentCount: toInt(row.querySelector("span.reply_num")?.textContent),
      thumbnailUrl: row.querySelector("div.thumimg img")?.getAttribute("src") ||
        null,
    });
  }
  return items;
}

/** http(s) 주소이면서 디시 lazy-load 자리표시(nstatic 의 /dc/m/img/ 아래)가 아닌 것. */
function isRealImage(url: string): boolean {
  return /^https?:\/\//.test(url) &&
    !/^https?:\/\/nstatic\.dcinside\.com\/dc\/m\/img\//.test(url);
}

/** 모바일 본문에 진짜 주소 없는 사진 자리표시(m_webp.png)가 있는가 — 있으면 PC 본문에서 주소를 얻어야 한다. */
export function hasUnresolvedPhotos(html: string): boolean {
  const box = parse(html)?.querySelector(".thum-txtin");
  if (!box) return false;
  for (const node of box.querySelectorAll("img[data-original]")) {
    const img = node as Element;
    if (img.classList.contains("written_dccon")) continue;
    if (img.getAttribute("data-gif") || img.getAttribute("data-mp4")) continue;
    if (!isRealImage(img.getAttribute("data-original")?.trim() ?? "")) {
      return true;
    }
  }
  return false;
}

/**
 * PC 본문 페이지(약 330KB)에서 `.write_div` 부터 추천 버튼 영역 앞까지만 잘라 파싱 비용을 줄인다.
 * 표지가 없으면 원문 그대로.
 */
function pcWriteDivRegion(html: string): string {
  const start = html.indexOf('class="write_div"');
  if (start === -1) return html;
  const from = html.lastIndexOf("<", start);
  const end = html.indexOf("btn_recommend_box", start);
  return html.slice(from === -1 ? start : from, end === -1 ? undefined : end);
}

/** PC 본문(gall.dcinside.com/board/view) 의 `.write_div` 이미지. 처음 몇 장은 src, 나머지는 data-original(lazy). */
export function parseDcPcImages(html: string): string[] {
  const found = parse(pcWriteDivRegion(html))?.querySelector(".write_div");
  if (!found) return [];
  const box = found.cloneNode(true) as Element; // 캐시된 문서를 고치지 않도록 복제본을 고친다
  removeAll(box, "script, style, template, noscript, iframe, ins");
  const urls: string[] = [];
  for (const node of box.querySelectorAll("img")) {
    const img = node as Element;
    if (img.classList.contains("written_dccon")) continue;
    for (const attr of ["data-original", "src"]) {
      const url = img.getAttribute(attr)?.trim();
      if (url && isRealImage(url)) {
        if (!urls.includes(url)) urls.push(url);
        break;
      }
    }
  }
  return urls;
}

export function parseDcDetail(html: string): Omit<PostDetail, "bestComments"> {
  const found = parse(html)?.querySelector(".thum-txtin");
  if (!found) return { bodyText: "", imageUrls: [] };
  const box = found.cloneNode(true) as Element; // 파싱 결과를 다른 함수와 나눠 쓰므로 복제본을 고친다
  removeAll(
    box,
    "script, style, template, noscript, iframe, ins, .adv-groupin, .original-gall-go, [data-dcads-link]",
  );
  const imageUrls: string[] = [];
  for (
    const node of box.querySelectorAll("img[data-original], img[data-gif]")
  ) {
    const img = node as Element;
    if (img.classList.contains("written_dccon")) continue;
    const gif = img.getAttribute("data-gif")?.trim();
    const url = gif && isRealImage(gif)
      ? gif
      : img.getAttribute("data-original")?.trim();
    if (url && isRealImage(url) && !imageUrls.includes(url)) {
      imageUrls.push(url);
    }
  }
  return { bodyText: blockText(box), imageUrls };
}

export function parseDcComments(raw: string): BestComment[] {
  const doc = parse(raw);
  if (!doc) return [];
  type Entry = { text: string; replies: number; usable: boolean };
  const entries: Entry[] = [];
  let current: Entry | null = null;
  for (const node of doc.querySelectorAll("ul.all-comment-lst > li")) {
    const li = node as Element;
    if (li.classList.contains("comment-add")) {
      if (current) current.replies += 1;
      continue;
    }
    if (!li.classList.contains("comment")) continue;
    current = { text: "", replies: 0, usable: false };
    entries.push(current);
    const foundTxt = li.querySelector(".txt");
    if (
      !foundTxt ||
      foundTxt.querySelector(".written_dccon, .dccon-view-box, img, video")
    ) continue;
    const txt = foundTxt.cloneNode(true) as Element; // 캐시된 문서를 고치지 않도록 복제본을 고친다
    removeAll(txt, ".mention");
    current.text = blockText(txt).replace(/\s*-\s*dc App$/, "").trim();
    current.usable = current.text.length > 0;
  }
  return entries
    .filter((e) => e.usable)
    .map((e, i) => ({ e, i }))
    .sort((a, b) => b.e.replies - a.e.replies || a.i - b.i)
    .slice(0, maxBestComments)
    .map(({ e }) => ({ text: e.text, replies: e.replies }));
}

/** 지운 글 · 없는 글 안내 페이지인가 (모바일은 403 과 함께 온다). 본문 영역이 있으면 아니다(댓글에 같은 문구가 있어도). */
export function isDcGonePage(html: string): boolean {
  return html.includes("삭제했거나 존재하지 않는 페이지") &&
    !html.includes("thum-txtin");
}

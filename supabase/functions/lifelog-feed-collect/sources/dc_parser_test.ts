import { assert, assertEquals } from "@std/assert";
import {
  hasUnresolvedPhotos,
  isDcGonePage,
  parseDcComments,
  parseDcDetail,
  parseDcList,
  parseDcPcImages,
} from "./dc_parser.ts";

const fixture = (name: string) =>
  Deno.readTextFileSync(new URL(`./testdata/${name}`, import.meta.url));

Deno.test("parseDcList: 공지 · 광고 행을 빼고 글 3행", () => {
  const items = parseDcList(fixture("dcbest_list_pc.html"), "dc_best");
  assertEquals(items.map((i) => i.postNo), [484767, 484766, 484698]);
});

Deno.test("parseDcList: 첫 행 필드", () => {
  const [first] = parseDcList(fixture("dcbest_list_pc.html"), "dc_best");
  assertEquals(first.sourceId, "dc_best");
  assertEquals(first.postNo, 484767);
  assertEquals(first.board, "부갤");
  assertEquals(
    first.title,
    "조선족도 경상도사투리 쓴다___고려시대•조선시대 노비 말투",
  );
  assertEquals(first.postedAt, "2026-12-08T02:06:01+09:00");
  assertEquals(first.upvotes, 9);
  assertEquals(first.commentCount, 16);
  assertEquals(first.url, "https://m.dcinside.com/board/dcbest/484767");
  assert(
    first.thumbnailUrl?.startsWith(
      "https://dccdn11.dcinside.co.kr/viewimage.php?id=29bed223f6c6&no=",
    ),
  );
});

Deno.test("parseDcList: 댓글 수 '[179/1]' 은 앞 숫자", () => {
  const items = parseDcList(fixture("dcbest_list_pc.html"), "dc_best");
  assertEquals(items[1].commentCount, 179);
  assertEquals(items[1].board, "싱갤");
  assertEquals(items[2].upvotes, 128);
  assertEquals(items[2].commentCount, 522);
});

Deno.test("parseDcList: 빈 문서는 [] (던지지 않음)", () => {
  assertEquals(parseDcList("<html></html>", "dc_best"), []);
  assertEquals(parseDcList("", "dc_best"), []);
});

Deno.test("parseDcDetail: 본문 이미지 data-original 2개, &amp; 풀림", () => {
  const { imageUrls } = parseDcDetail(fixture("dcbest_post_m.html"));
  assertEquals(imageUrls.length, 2);
  for (const url of imageUrls) {
    assert(
      url.startsWith(
        "https://dcimg6.dcinside.co.kr/viewimage.php?id=24bcdd35eade37&no=",
      ),
      url,
    );
    assert(!url.includes("&amp;"), url);
  }
  assert(imageUrls[0] !== imageUrls[1]);
});

Deno.test("parseDcDetail: 본문 글에 스크립트 · 광고 · 출처 줄 없음, 빈 줄은 하나로", () => {
  const { bodyText } = parseDcDetail(fixture("dcbest_post_m.html"));
  assertEquals(
    bodyText,
    "국화 인스타에 글 올렸네\n\n이거 보고 웃음 참기 실패함 ㅋㅋ",
  );
  for (
    const bad of ["function", "kakao", "ppSlot", "출처", "원본 보기", "추천"]
  ) {
    assert(!bodyText.includes(bad), bad);
  }
});

Deno.test("parseDcDetail: 자리표시 이미지는 버리고 움짤은 data-gif 를 쓴다", () => {
  const { imageUrls } = parseDcDetail(
    fixture("dcbest_post_placeholder_m.html"),
  );
  assertEquals(imageUrls, [
    "https://dcimg6.dcinside.co.kr/viewimage.php?id=anon&no=gifreal1",
    "https://dcimg6.dcinside.co.kr/viewimage.php?id=anon&no=photo4",
  ]);
  for (const url of imageUrls) {
    assert(!url.includes("nstatic.dcinside.com"), url);
  }
});

Deno.test("parseDcDetail: 본문 영역이 없으면 빈 값", () => {
  assertEquals(parseDcDetail("<html></html>"), { bodyText: "", imageUrls: [] });
});

Deno.test("parseDcComments: 최대 5개, 답글 수 내림차순, 디시콘 · 이미지 · 빈 댓글 제외", () => {
  const comments = parseDcComments(fixture("dcbest_comments_m.html"));
  assertEquals(comments.length, 5);
  assertEquals(comments.map((c) => c.replies), [5, 3, 2, 1, 1]);
  assertEquals(
    comments[0].text,
    "지능 낮으면 공장 or 메이플 쌀먹 같은 반복 노가다 최적화 인재 아니농?",
  );
  assertEquals(
    comments[1].text,
    "여기 대부분이 저 범위임 그러니까 커뮤 기어들어와서 매일 똑같은 드립이나 치면서 좋아죽지",
  );
  assertEquals(
    comments[2].text,
    "경계선이면 저걸 보고도 저 수치가 뭘 말하는지 제대로 판단을 못하는거아님?",
  );
  // 같은 수면 페이지 순서
  assert(comments[3].text.startsWith("돌고래랑 사람이랑"));
  assert(comments[4].text.startsWith("139인데"));
  for (const c of comments) {
    assert(!c.text.includes("건국대"), "디시콘 댓글이 섞임");
  }
});

Deno.test("parseDcComments: 줄바꿈 유지 · 'dc App' 꼬리 · 멘션 제거", () => {
  const html = `<ul class="all-comment-lst">
    <li class="comment " no="1"><p class="txt">첫 줄<br><br><br>둘째 줄  - dc App</p></li>
    <li class="comment-add " no="2"><p class="txt"><a class='mention'>@ㅇㅇ(1.2)</a>답글</p></li>
    <li class="comment " no="3"><p class="txt">   </p></li>
  </ul>`;
  assertEquals(parseDcComments(html), [{
    text: "첫 줄\n\n둘째 줄",
    replies: 1,
  }]);
});

Deno.test("parseDcComments: 댓글이 없으면 []", () => {
  assertEquals(parseDcComments("<html></html>"), []);
});

Deno.test("isDcGonePage: 삭제 안내 페이지를 알아본다", () => {
  assert(
    isDcGonePage(
      "<p>게시물 작성자가 삭제했거나 존재하지 않는 페이지입니다.</p>",
    ),
  );
  assert(!isDcGonePage(fixture("dcbest_post_m.html")));
});

Deno.test("hasUnresolvedPhotos: m_webp 사진이 있으면 true, 움짤 · 일반 사진만이면 false", () => {
  assert(hasUnresolvedPhotos(fixture("dcbest_post_placeholder_m.html")));
  assert(!hasUnresolvedPhotos(fixture("dcbest_post_m.html")));
  assert(!hasUnresolvedPhotos("<html></html>"));
});

Deno.test("parseDcPcImages: src · data-original 의 진짜 주소만, 디시콘 · 자리표시 제외", () => {
  assertEquals(parseDcPcImages(fixture("dcbest_post_pc.html")), [
    "https://dcimg6.dcinside.co.kr/viewimage.php?id=anon&no=pcphoto1",
    "https://dcimg6.dcinside.co.kr/viewimage.php?id=anon&no=pcphoto2",
  ]);
  assertEquals(parseDcPcImages("<html></html>"), []);
});

Deno.test("같은 모바일 본문을 연달아 읽어도(파싱 재사용) 따로 읽은 것과 같다", () => {
  const html = fixture("dcbest_post_m.html");
  const alone = {
    detail: parseDcDetail(html),
    comments: parseDcComments(html),
    unresolved: hasUnresolvedPhotos(html),
  };
  // 다른 본문을 사이에 끼워 캐시를 비운 뒤, 같은 순서로 연달아 읽는다
  parseDcDetail(fixture("dcbest_post_placeholder_m.html"));
  assertEquals(hasUnresolvedPhotos(html), alone.unresolved);
  assertEquals(parseDcDetail(html), alone.detail);
  assertEquals(parseDcDetail(html), alone.detail); // 복제본을 고치므로 되풀이해도 같다
  assertEquals(parseDcComments(html), alone.comments);
  assertEquals(hasUnresolvedPhotos(html), alone.unresolved);
});

Deno.test("parseDcPcImages: 추천 영역 뒤의 이미지는 보지 않는다", () => {
  const pc = fixture("dcbest_post_pc.html");
  const before = parseDcPcImages(pc);
  const tail =
    '<div class="btn_recommend_box"></div><img src="https://dcimg.example/after.jpg">';
  const marker = pc.lastIndexOf("</body>");
  const withTail = marker === -1
    ? pc + tail
    : pc.slice(0, marker) + tail + pc.slice(marker);
  assertEquals(parseDcPcImages(withTail), before);
});

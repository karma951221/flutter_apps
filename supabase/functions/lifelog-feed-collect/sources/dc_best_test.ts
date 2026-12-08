import { assert, assertEquals, assertRejects, assertThrows } from "@std/assert";
import { loadConfig } from "../config.ts";
import { DcBestSource } from "./dc_best.ts";
import { loadJudgeImages } from "../judges/images.ts";
import {
  createFetchText,
  createPacedFetch,
  desktopUserAgent,
  type FetchText,
  fetchTextFrom,
  mobileUserAgent,
} from "./http.ts";
import { createSources } from "./registry.ts";
import { PostGoneError } from "./source.ts";

const fixture = (name: string) =>
  Deno.readTextFileSync(new URL(`./testdata/${name}`, import.meta.url));

type Call = { url: string; headers: Record<string, string> };

function fakeFetchText(
  respond: (url: string) => { status: number; text: string },
) {
  const calls: Call[] = [];
  const fn: FetchText = (url, init) => {
    calls.push({ url, headers: init?.headers ?? {} });
    return Promise.resolve(respond(url));
  };
  return { fn, calls };
}

Deno.test("DcBestSource: id · 이미지 헤더", () => {
  const src = new DcBestSource(
    fakeFetchText(() => ({ status: 200, text: "" })).fn,
  );
  assertEquals(src.id, "dc_best");
  assertEquals(src.imageHeaders, { Referer: "https://m.dcinside.com/" });
});

Deno.test("DcBestSource.fetchList: PC 목록을 데스크톱 UA 로 받아 파싱", async () => {
  const { fn, calls } = fakeFetchText(() => ({
    status: 200,
    text: fixture("dcbest_list_pc.html"),
  }));
  const items = await new DcBestSource(fn).fetchList(2);
  assertEquals(
    calls[0].url,
    "https://gall.dcinside.com/board/lists/?id=dcbest&page=2",
  );
  // 모바일 UA 로 PC 목록을 부르면 m.dcinside.com 으로 302 된다
  assertEquals(calls[0].headers["User-Agent"], desktopUserAgent);
  assertEquals(items.length, 3);
  assertEquals(items[0].sourceId, "dc_best");
});

Deno.test("DcBestSource.fetchList: 200 이 아니면 던진다", async () => {
  const { fn } = fakeFetchText(() => ({ status: 503, text: "" }));
  await assertRejects(() => new DcBestSource(fn).fetchList(1), Error, "503");
});

Deno.test("DcBestSource.fetchDetail: 모바일 본문 한 번으로 본문 · 이미지 · 베스트 댓글", async () => {
  const html = fixture("dcbest_post_m.html").replace(
    "</body>",
    fixture("dcbest_comments_m.html") + "</body>",
  );
  const { fn, calls } = fakeFetchText(() => ({ status: 200, text: html }));
  const detail = await new DcBestSource(fn).fetchDetail(484760);
  assertEquals(calls.length, 1);
  assertEquals(calls[0].url, "https://m.dcinside.com/board/dcbest/484760");
  assertEquals(
    calls[0].headers["User-Agent"] ?? mobileUserAgent,
    mobileUserAgent,
  );
  assertEquals(detail.imageUrls.length, 2);
  assertEquals(
    detail.bodyText,
    "국화 인스타에 글 올렸네\n\n이거 보고 웃음 참기 실패함 ㅋㅋ",
  );
  assertEquals(detail.bestComments.length, 5);
});

Deno.test("DcBestSource.fetchDetail: 404 면 PostGoneError", async () => {
  const { fn } = fakeFetchText(() => ({ status: 404, text: "" }));
  await assertRejects(() => new DcBestSource(fn).fetchDetail(1), PostGoneError);
});

Deno.test("DcBestSource.fetchDetail: 삭제 안내 페이지(403 · 200)도 PostGoneError", async () => {
  const gone =
    "<html><body>게시물 작성자가 삭제했거나 존재하지 않는 페이지입니다.</body></html>";
  for (const status of [403, 200]) {
    const { fn } = fakeFetchText(() => ({ status, text: gone }));
    await assertRejects(
      () => new DcBestSource(fn).fetchDetail(1),
      PostGoneError,
    );
  }
});

Deno.test("DcBestSource.fetchDetail: 그 밖의 실패는 PostGoneError 가 아닌 Error", async () => {
  const { fn } = fakeFetchText(() => ({ status: 500, text: "oops" }));
  const err = await assertRejects(
    () => new DcBestSource(fn).fetchDetail(1),
    Error,
    "500",
  );
  assert(!(err instanceof PostGoneError));
});

Deno.test("createSources: dc_best → DcBestSource, 모르는 id 는 던진다", () => {
  const cfg = loadConfig(() => undefined);
  const { fn } = fakeFetchText(() => ({ status: 200, text: "" }));
  const sources = createSources(cfg, fn);
  assertEquals(sources.map((s) => s.id), ["dc_best"]);
  assert(sources[0] instanceof DcBestSource);
  assertThrows(
    () => createSources({ ...cfg, sources: ["nope"] }, fn),
    Error,
    "unknown feed source",
  );
});

Deno.test("createSources: 이미지 fetch 는 넘긴 paced fetch 를 쓴다", () => {
  const cfg = loadConfig(() => undefined);
  const { fn } = fakeFetchText(() => ({ status: 200, text: "" }));
  const paced = (() => Promise.reject(new Error("unused"))) as typeof fetch;
  const sources = createSources(cfg, fn, paced);
  assert(sources[0].imageFetch === paced);
});

// --- fetchText ---

function fakeClock() {
  let t = 1_000_000;
  const sleeps: number[] = [];
  return {
    now: () => t,
    sleep: (ms: number) => {
      sleeps.push(ms);
      t += ms;
      return Promise.resolve();
    },
    advance: (ms: number) => (t += ms),
    sleeps,
  };
}

function fakeFetch() {
  const seen: { url: string; at: number; init?: RequestInit }[] = [];
  return {
    seen,
    make: (clock: { now: () => number }) =>
      ((input: string | URL | Request, init?: RequestInit) => {
        seen.push({ url: String(input), at: clock.now(), init });
        return Promise.resolve(new Response("ok", { status: 200 }));
      }) as typeof fetch,
  };
}

Deno.test("fetchText: 연속 두 호출 사이 간격 ≥ requestGapMs (가짜 시계)", async () => {
  const clock = fakeClock();
  const f = fakeFetch();
  const fetchText = createFetchText({
    gapMs: 1000,
    fetch: f.make(clock),
    now: clock.now,
    sleep: clock.sleep,
  });
  await fetchText("https://a/1");
  clock.advance(200);
  await fetchText("https://a/2");
  assertEquals(f.seen.length, 2);
  assert(
    f.seen[1].at - f.seen[0].at >= 1000,
    `gap ${f.seen[1].at - f.seen[0].at}`,
  );
  assertEquals(clock.sleeps, [800]);
});

Deno.test("fetchText: gapMs 가 1000 보다 작아도 최소 1000ms 를 둔다", async () => {
  const clock = fakeClock();
  const f = fakeFetch();
  const fetchText = createFetchText({
    gapMs: 200,
    fetch: f.make(clock),
    now: clock.now,
    sleep: clock.sleep,
  });
  await fetchText("https://a/1");
  await fetchText("https://a/2");
  assert(
    f.seen[1].at - f.seen[0].at >= 1000,
    `gap ${f.seen[1].at - f.seen[0].at}`,
  );
  assertEquals(clock.sleeps, [1000]);
});

Deno.test("fetchText: 동시에 불러도 순서대로 간격을 둔다", async () => {
  const clock = fakeClock();
  const f = fakeFetch();
  const fetchText = createFetchText({
    gapMs: 1000,
    fetch: f.make(clock),
    now: clock.now,
    sleep: clock.sleep,
  });
  await Promise.all([
    fetchText("https://a/1"),
    fetchText("https://a/2"),
    fetchText("https://a/3"),
  ]);
  assertEquals(f.seen.map((s) => s.url), [
    "https://a/1",
    "https://a/2",
    "https://a/3",
  ]);
  assert(f.seen[1].at - f.seen[0].at >= 1000);
  assert(f.seen[2].at - f.seen[1].at >= 1000);
});

Deno.test("fetchText: 기본 모바일 UA, 헤더로 덮어쓸 수 있고 상태 · 본문을 돌려준다", async () => {
  const clock = fakeClock();
  const f = fakeFetch();
  const fetchText = createFetchText({
    gapMs: 0,
    fetch: f.make(clock),
    now: clock.now,
    sleep: clock.sleep,
  });
  const res = await fetchText("https://a/1");
  assertEquals(res, { status: 200, text: "ok" });
  assertEquals(
    new Headers(f.seen[0].init?.headers).get("User-Agent"),
    mobileUserAgent,
  );
  await fetchText("https://a/2", {
    headers: { "User-Agent": "X" },
    method: "POST",
    body: "a=1",
  });
  assertEquals(new Headers(f.seen[1].init?.headers).get("User-Agent"), "X");
  assertEquals(f.seen[1].init?.method, "POST");
  assertEquals(f.seen[1].init?.body, "a=1");
  assert(f.seen[0].init?.signal instanceof AbortSignal, "타임아웃 신호");
});

Deno.test("pacedFetch: 이미지 요청도 모바일 UA, 목록 · 상세와 같은 간격 줄을 쓴다", async () => {
  const clock = fakeClock();
  const seen: { url: string; at: number; headers: Headers }[] = [];
  const raw = ((input: string | URL | Request, init?: RequestInit) => {
    seen.push({
      url: String(input),
      at: clock.now(),
      headers: new Headers(init?.headers),
    });
    const isImg = String(input).startsWith("https://img/");
    return Promise.resolve(
      isImg
        ? new Response(new Uint8Array([0xff, 0xd8, 0xff, 0xe0]), {
          headers: { "content-type": "application/octet-stream" },
        })
        : new Response("ok"),
    );
  }) as typeof fetch;
  const paced = createPacedFetch({
    gapMs: 1000,
    fetch: raw,
    now: clock.now,
    sleep: clock.sleep,
  });
  const fetchText = fetchTextFrom(paced);
  await fetchText("https://a/detail");
  const images = await loadJudgeImages(
    ["https://img/1", "https://img/2"],
    { Referer: "https://m.dcinside.com/" },
    paced,
  );
  assertEquals(images.length, 2);
  assertEquals(seen.map((s) => s.url), [
    "https://a/detail",
    "https://img/1",
    "https://img/2",
  ]);
  for (const s of seen.slice(1)) {
    assertEquals(s.headers.get("User-Agent"), mobileUserAgent);
    assertEquals(s.headers.get("Referer"), "https://m.dcinside.com/");
  }
  assert(seen[1].at - seen[0].at >= 1000);
  assert(seen[2].at - seen[1].at >= 1000);
});

Deno.test("DcBestSource.fetchDetail: 자리표시 사진이 있으면 PC 본문에서 주소를 받는다", async () => {
  const { fn, calls } = fakeFetchText((url) => ({
    status: 200,
    text: url.includes("gall.dcinside.com")
      ? fixture("dcbest_post_pc.html")
      : fixture("dcbest_post_placeholder_m.html"),
  }));
  const d = await new DcBestSource(fn).fetchDetail(1);
  assertEquals(calls.length, 2);
  assertEquals(
    calls[1].url,
    "https://gall.dcinside.com/board/view/?id=dcbest&no=1",
  );
  assertEquals(calls[1].headers["User-Agent"], desktopUserAgent);
  assertEquals(d.imageUrls, [
    "https://dcimg6.dcinside.co.kr/viewimage.php?id=anon&no=pcphoto1",
    "https://dcimg6.dcinside.co.kr/viewimage.php?id=anon&no=pcphoto2",
  ]);
});

Deno.test("DcBestSource.fetchDetail: 자리표시 사진이 없으면 모바일 한 장만 받는다", async () => {
  const { fn, calls } = fakeFetchText(() => ({
    status: 200,
    text: fixture("dcbest_post_m.html"),
  }));
  const d = await new DcBestSource(fn).fetchDetail(1);
  assertEquals(calls.length, 1);
  assertEquals(d.imageUrls.length, 2);
});

Deno.test("DcBestSource.fetchDetail: PC 본문이 실패하면 모바일 결과(자리표시 제외)로", async () => {
  const { fn } = fakeFetchText((url) =>
    url.includes("gall.dcinside.com")
      ? { status: 503, text: "" }
      : { status: 200, text: fixture("dcbest_post_placeholder_m.html") }
  );
  const d = await new DcBestSource(fn).fetchDetail(1);
  assertEquals(d.imageUrls.length, 2);
});

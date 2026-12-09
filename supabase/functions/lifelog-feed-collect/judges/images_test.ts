import { assertEquals } from "@std/assert";
import {
  imageSize,
  loadJudgeImages,
  maxImageBytes,
  maxImageSide,
} from "./images.ts";
import { fakeFetch } from "./test_helpers.ts";

const img = (bytes: number[], type = "image/jpeg", extra = {}) =>
  new Response(new Uint8Array(bytes), {
    status: 200,
    headers: { "content-type": type, ...extra },
  });

const referer = { Referer: "https://m.dcinside.com/" };

Deno.test("loadJudgeImages: 앞 3장만, 헤더 붙여 받아 base64", async () => {
  const { fn, calls } = fakeFetch(() => img([0xff, 0xd8, 0xff]));
  const out = await loadJudgeImages(
    ["https://i/1", "https://i/2", "https://i/3", "https://i/4"],
    referer,
    fn,
  );
  assertEquals(calls.map((c) => c.url), [
    "https://i/1",
    "https://i/2",
    "https://i/3",
  ]);
  assertEquals(calls[0].headers.get("Referer"), "https://m.dcinside.com/");
  assertEquals(out.length, 3);
  assertEquals(out[0], { mime: "image/jpeg", base64: "/9j/" });
});

Deno.test("loadJudgeImages: content-type 의 매개변수는 떼고 소문자", async () => {
  const { fn } = fakeFetch(() =>
    img([0x89, 0x50, 0x4e, 0x47], "Image/PNG; charset=binary")
  );
  const out = await loadJudgeImages(["https://i/1"], {}, fn);
  assertEquals(out[0].mime, "image/png");
});

Deno.test("loadJudgeImages: 실패 · 비이미지 · 5MB 초과는 건너뛴다", async () => {
  const { fn } = fakeFetch((req) => {
    switch (req.url) {
      case "https://i/throw":
        throw new TypeError("network");
      case "https://i/404":
        return new Response("no", { status: 404 });
      case "https://i/html":
        return new Response("<html>", {
          headers: { "content-type": "text/html" },
        });
      case "https://i/big-header":
        return img([1], "image/gif", {
          "content-length": String(maxImageBytes + 1),
        });
      case "https://i/big-body":
        return img(new Array(maxImageBytes + 1).fill(0));
      default:
        return img([0xff, 0xd8, 0xff]);
    }
  });
  assertEquals(
    await loadJudgeImages(
      ["https://i/throw", "https://i/404", "https://i/html"],
      {},
      fn,
    ),
    [],
  );
  assertEquals(
    await loadJudgeImages(
      ["https://i/big-header", "https://i/big-body", "https://i/ok"],
      {},
      fn,
    ),
    [{ mime: "image/jpeg", base64: "/9j/" }],
  );
});

Deno.test("loadJudgeImages: 빈 목록이면 요청 없음", async () => {
  const { fn, calls } = fakeFetch(() => img([1]));
  assertEquals(await loadJudgeImages([], {}, fn), []);
  assertEquals(calls.length, 0);
});

// 디시 viewimage.php 는 실제 이미지를 application/octet-stream 으로 준다.
const enc = (s: string) => [...new TextEncoder().encode(s)];
const sigs: [string, number[], string][] = [
  ["jpeg", [0xff, 0xd8, 0xff, 0xe0, 1, 2], "image/jpeg"],
  ["png", [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a], "image/png"],
  ["gif", [...enc("GIF89a"), 1, 0], "image/gif"],
  ["webp", [...enc("RIFF"), 4, 0, 0, 0, ...enc("WEBPVP8 ")], "image/webp"],
];

for (const [name, bytes, mime] of sigs) {
  Deno.test(`loadJudgeImages: octet-stream ${name} 는 바이트로 알아본다`, async () => {
    const { fn } = fakeFetch(() => img(bytes, "application/octet-stream"));
    const out = await loadJudgeImages(["https://i/1"], {}, fn);
    assertEquals(out.length, 1);
    assertEquals(out[0].mime, mime);
  });
}

Deno.test("loadJudgeImages: content-type 이 없어도 바이트로 알아본다", async () => {
  const { fn } = fakeFetch(() =>
    new Response(new Uint8Array([0xff, 0xd8, 0xff, 0xdb]), { status: 200 })
  );
  const out = await loadJudgeImages(["https://i/1"], {}, fn);
  assertEquals(out.map((i) => i.mime), ["image/jpeg"]);
});

Deno.test("loadJudgeImages: octet-stream 이지만 이미지 바이트가 아니면 건너뛴다", async () => {
  const { fn } = fakeFetch(() =>
    img(enc("<html>hi"), "application/octet-stream")
  );
  assertEquals(await loadJudgeImages(["https://i/1"], {}, fn), []);
});

Deno.test("loadJudgeImages: 헤더와 바이트 형식이 다르면 바이트 쪽을 믿는다", async () => {
  const { fn } = fakeFetch(() =>
    img([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a], "image/jpeg")
  );
  const out = await loadJudgeImages(["https://i/1"], {}, fn);
  assertEquals(out[0].mime, "image/png");
});

Deno.test("loadJudgeImages: image/* 로 선언해도 바이트를 못 알아보면(svg · avif) 건너뛴다", async () => {
  const svg = enc("<svg xmlns='http://www.w3.org/2000/svg'/>");
  const avif = [0, 0, 0, 0x1c, ...enc("ftypavif")];
  for (
    const [type, bytes] of [["image/svg+xml", svg], [
      "image/avif",
      avif,
    ]] as const
  ) {
    const { fn } = fakeFetch(() => img([...bytes], type));
    assertEquals(await loadJudgeImages(["https://i/1"], {}, fn), []);
  }
});

/** 1MB 조각을 chunks 개까지 내보내는 스트림. pulled 로 실제 읽힌 조각 수를 센다. */
function chunkedBody(chunks: number, state: { pulled: number }) {
  const chunk = new Uint8Array(1024 * 1024);
  chunk[0] = 0xff;
  chunk[1] = 0xd8;
  chunk[2] = 0xff;
  return new ReadableStream<Uint8Array>({
    pull(controller) {
      if (state.pulled >= chunks) return controller.close();
      state.pulled++;
      controller.enqueue(chunk);
    },
  }, { highWaterMark: 0 });
}

Deno.test("loadJudgeImages: 상한을 넘는 본문은 끝까지 읽지 않고 멈춘다", async () => {
  const state = { pulled: 0 };
  const { fn } = fakeFetch(() =>
    new Response(chunkedBody(18, state), {
      headers: { "content-type": "image/jpeg" }, // content-length 없음
    })
  );
  assertEquals(await loadJudgeImages(["https://i/huge"], {}, fn), []);
  // 상한 약 3.75MB: 4조각 안팎에서 멈추고 18조각까지 가지 않는다
  assertEquals(state.pulled <= 5, true, `pulled ${state.pulled}`);
});

Deno.test("loadJudgeImages: content-length 가 상한을 넘으면 본문을 읽지 않는다", async () => {
  const state = { pulled: 0 };
  const { fn } = fakeFetch(() =>
    new Response(chunkedBody(18, state), {
      headers: {
        "content-type": "image/jpeg",
        "content-length": String(18 * 1024 * 1024),
      },
    })
  );
  assertEquals(await loadJudgeImages(["https://i/huge"], {}, fn), []);
  assertEquals(state.pulled, 0);
});

const be16 = (n: number) => [(n >> 8) & 255, n & 255];
const le16 = (n: number) => [n & 255, (n >> 8) & 255];
const le24 = (n: number) => [n & 255, (n >> 8) & 255, (n >> 16) & 255];
const ascii2 = (s: string) => [...s].map((c) => c.charCodeAt(0));

const jpeg = (w: number, h: number) =>
  new Uint8Array([
    0xff,
    0xd8,
    0xff,
    0xe0,
    0,
    4,
    0,
    0, // APP0(길이 4, 내용 2바이트)
    0xff,
    0xc0,
    0,
    11,
    8,
    ...be16(h),
    ...be16(w),
    1,
    1,
    0x11,
    0,
  ]);
const png = (w: number, h: number) =>
  new Uint8Array([
    0x89,
    0x50,
    0x4e,
    0x47,
    13,
    10,
    26,
    10,
    0,
    0,
    0,
    13,
    ...ascii2("IHDR"),
    0,
    0,
    ...be16(w),
    0,
    0,
    ...be16(h),
    8,
    6,
    0,
    0,
    0,
  ]);
const gif = (w: number, h: number) =>
  new Uint8Array([...ascii2("GIF89a"), ...le16(w), ...le16(h), 0, 0, 0]);
const webpX = (w: number, h: number) =>
  new Uint8Array([
    ...ascii2("RIFF"),
    0,
    0,
    0,
    0,
    ...ascii2("WEBP"),
    ...ascii2("VP8X"),
    10,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    ...le24(w - 1),
    ...le24(h - 1),
  ]);
const webpLossy = (w: number, h: number) =>
  new Uint8Array([
    ...ascii2("RIFF"),
    0,
    0,
    0,
    0,
    ...ascii2("WEBP"),
    ...ascii2("VP8 "),
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0x9d,
    0x01,
    0x2a,
    ...le16(w),
    ...le16(h),
  ]);

Deno.test("imageSize: jpeg · png · gif · webp(VP8X · VP8) 헤더에서 크기", () => {
  assertEquals(imageSize(jpeg(640, 480), "image/jpeg"), {
    width: 640,
    height: 480,
  });
  assertEquals(imageSize(png(100, 9000), "image/png"), {
    width: 100,
    height: 9000,
  });
  assertEquals(imageSize(gif(320, 240), "image/gif"), {
    width: 320,
    height: 240,
  });
  assertEquals(imageSize(webpX(500, 12000), "image/webp"), {
    width: 500,
    height: 12000,
  });
  assertEquals(imageSize(webpLossy(300, 200), "image/webp"), {
    width: 300,
    height: 200,
  });
  assertEquals(
    imageSize(new Uint8Array([0xff, 0xd8, 0xff]), "image/jpeg"),
    null,
  );
});

Deno.test("loadJudgeImages: 한 변이 8000px 를 넘는 이미지만 빼고 나머지로 판단한다", async () => {
  const { fn } = fakeFetch((req) =>
    req.url.endsWith("/tall")
      ? img([...jpeg(900, maxImageSide + 1)], "image/jpeg")
      : req.url.endsWith("/wide-webp")
      ? img([...webpX(maxImageSide + 1, 100)], "image/webp")
      : img([...jpeg(maxImageSide, 100)], "image/jpeg") // 딱 8000 은 통과
  );
  const out = await loadJudgeImages(
    ["https://i/tall", "https://i/ok", "https://i/wide-webp"],
    {},
    fn,
  );
  assertEquals(out.length, 1);
  assertEquals(out[0].mime, "image/jpeg");
});

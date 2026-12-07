import { assertEquals } from "@std/assert";
import { loadJudgeImages, maxImageBytes } from "./images.ts";
import { fakeFetch } from "./test_helpers.ts";

const img = (bytes: number[], type = "image/jpeg", extra = {}) =>
  new Response(new Uint8Array(bytes), {
    status: 200,
    headers: { "content-type": type, ...extra },
  });

const referer = { Referer: "https://m.dcinside.com/" };

Deno.test("loadJudgeImages: 앞 3장만, 헤더 붙여 받아 base64", async () => {
  const { fn, calls } = fakeFetch(() => img([65, 66, 67]));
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
  assertEquals(out[0], { mime: "image/jpeg", base64: "QUJD" });
});

Deno.test("loadJudgeImages: content-type 의 매개변수는 떼고 소문자", async () => {
  const { fn } = fakeFetch(() => img([1], "Image/PNG; charset=binary"));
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
        return img([65, 66, 67]);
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
    [{ mime: "image/jpeg", base64: "QUJD" }],
  );
});

Deno.test("loadJudgeImages: 빈 목록이면 요청 없음", async () => {
  const { fn, calls } = fakeFetch(() => img([1]));
  assertEquals(await loadJudgeImages([], {}, fn), []);
  assertEquals(calls.length, 0);
});

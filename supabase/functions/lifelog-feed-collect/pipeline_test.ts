import { assert, assertEquals } from "@std/assert";
import { type FeedConfig, loadConfig } from "./config.ts";
import {
  type FeedJudge,
  type JudgeInput,
  type Judgement,
  JudgeUnavailableError,
} from "./judges/judge.ts";
import { fakeFetch } from "./judges/test_helpers.ts";
import { runOnce } from "./pipeline.ts";
import {
  type FeedSource,
  type ListItem,
  type PostDetail,
  PostGoneError,
} from "./sources/source.ts";
import { FakeFeedStore, keyOf } from "./testing/fake_store.ts";

const dayMs = 24 * 60 * 60 * 1000;

const noHttp = fakeFetch(() => new Response("no", { status: 404 })).fn;

const cfg = (over: Partial<FeedConfig> = {}): FeedConfig => ({
  ...loadConfig(() => undefined),
  judgeBatch: 5, // 기본값(2)과 무관하게 테스트는 5개씩
  ...over,
});

const item = (postNo: number, over: Partial<ListItem> = {}): ListItem => ({
  sourceId: "fake",
  postNo,
  title: `글 ${postNo}`,
  board: "보드",
  url: `https://example.com/${postNo}`,
  postedAt: null,
  upvotes: postNo * 10,
  commentCount: postNo * 2,
  thumbnailUrl: null,
  ...over,
});

const detail = (over: Partial<PostDetail> = {}): PostDetail => ({
  bodyText: "본문",
  imageUrls: [],
  bestComments: [{ text: "ㅋㅋ", replies: 2 }],
  ...over,
});

class FakeSource implements FeedSource {
  readonly id = "fake";
  readonly imageHeaders = { Referer: "https://fake.example/" };
  imageFetch: typeof fetch = noHttp;
  listCalls = 0;
  detailCalls: number[] = [];
  constructor(
    public list: ListItem[] | (() => ListItem[]),
    public details: (postNo: number) => PostDetail = () => detail(),
  ) {}
  fetchList(_page: number): Promise<ListItem[]> {
    this.listCalls++;
    return Promise.resolve(
      typeof this.list === "function" ? this.list() : this.list,
    );
  }
  fetchDetail(postNo: number): Promise<PostDetail> {
    this.detailCalls.push(postNo);
    try {
      return Promise.resolve(this.details(postNo));
    } catch (e) {
      return Promise.reject(e);
    }
  }
}

const ok = (key: string, funny = 0.7): Judgement => ({
  key,
  funny,
  types: ["짤"],
  tags: ["고양이"],
  reason: "웃김",
});

class FakeJudge implements FeedJudge {
  readonly name = "fake";
  calls: { posts: JudgeInput[]; taste: string | null }[] = [];
  tasteCalls: { liked: Judgement[]; titles: string[] }[] = [];
  constructor(
    public decide: (p: JudgeInput) => Judgement | null | "unavailable" = (
      p,
    ) => ok(p.key),
  ) {}
  judge(
    posts: JudgeInput[],
    taste: string | null,
  ): Promise<Map<string, Judgement | null>> {
    this.calls.push({ posts, taste });
    const out = new Map<string, Judgement | null>();
    for (const p of posts) {
      const d = this.decide(p);
      if (d === "unavailable") {
        return Promise.reject(new JudgeUnavailableError("서버 꺼짐"));
      }
      out.set(p.key, d);
    }
    return Promise.resolve(out);
  }
  summarizeTaste(liked: Judgement[], titles: string[]): Promise<string> {
    this.tasteCalls.push({ liked, titles });
    return Promise.resolve(`취향 ${liked.length}`);
  }
}

function setup(opts: {
  list?: ListItem[] | (() => ListItem[]);
  details?: (postNo: number) => PostDetail;
  decide?: (p: JudgeInput) => Judgement | null | "unavailable";
  cfg?: Partial<FeedConfig>;
  now?: () => number;
} = {}) {
  let t = 100 * dayMs;
  const now = opts.now ?? (() => t);
  const source = new FakeSource(
    opts.list ?? [item(1), item(2), item(3)],
    opts.details,
  );
  const judge = new FakeJudge(opts.decide);
  const store = new FakeFeedStore(now);
  const run = () =>
    runOnce({
      cfg: cfg(opts.cfg),
      sources: [source],
      judge,
      store,
      now,
    });
  return {
    source,
    judge,
    store,
    run,
    advance: (ms: number) => (t += ms),
  };
}

Deno.test("runOnce: 새 목록은 넣고 같은 목록은 다시 안 센다", async () => {
  const s = setup({ cfg: { judgeBatch: 0 } });
  const first = await s.run();
  assertEquals(first.collected, 3);
  assertEquals(first.listError, null);
  const second = await s.run();
  assertEquals(second.collected, 0);
  assertEquals(s.source.listCalls, 2);
  assertEquals(s.store.rows.size, 3);
});

Deno.test("runOnce: 판단 성공 → 상세 · 판단 결과 저장", async () => {
  const s = setup();
  const r = await s.run();
  assertEquals(r.judged, 3);
  assertEquals(r.failed, 0);
  assertEquals(r.gone, 0);
  assertEquals(r.judgeError, null);
  const row = s.store.row("fake", 2);
  assertEquals(row.status, "judged");
  assertEquals(row.detail, detail());
  assertEquals(row.judgement, ok(keyOf("fake", 2)));
  assertEquals(row.judge, "fake");
  // 글마다 한 번씩, 최신(나중에 넣은 것) 먼저
  assertEquals(s.judge.calls.length, 3);
  assertEquals(s.judge.calls.map((c) => c.posts.length), [1, 1, 1]);
  assertEquals(s.source.detailCalls, [3, 2, 1]);
});

Deno.test("runOnce: 판단기에 목록 추천 · 댓글 수와 상세를 넘긴다", async () => {
  const s = setup({ list: [item(4, { upvotes: 321, commentCount: 45 })] });
  await s.run();
  const input = s.judge.calls[0].posts[0];
  assertEquals(input.key, "fake:4");
  assertEquals(input.title, "글 4");
  assertEquals(input.board, "보드");
  assertEquals(input.upvotes, 321);
  assertEquals(input.commentCount, 45);
  assertEquals(input.bodyText, "본문");
  assertEquals(input.bestComments, [{ text: "ㅋㅋ", replies: 2 }]);
});

Deno.test("runOnce: 이미지는 소스의 imageFetch · imageHeaders 로 받는다", async () => {
  const png = new Uint8Array([137, 80, 78, 71]);
  const http = fakeFetch(() =>
    new Response(png, { headers: { "content-type": "image/png" } })
  );
  const source = new FakeSource(
    [item(1)],
    () => detail({ imageUrls: ["https://img.example/a.png"] }),
  );
  source.imageFetch = http.fn;
  const judge = new FakeJudge();
  const store = new FakeFeedStore();
  await runOnce({
    cfg: cfg(),
    sources: [source],
    judge,
    store,
    now: () => 0,
  });
  assertEquals(http.calls.length, 1);
  assertEquals(http.calls[0].url, "https://img.example/a.png");
  assertEquals(
    http.calls[0].headers.get("referer"),
    "https://fake.example/",
  );
  assertEquals(judge.calls[0].posts[0].images, [
    { mime: "image/png", base64: "iVBORw==" },
  ]);
});

Deno.test("runOnce: 이미 상세가 있으면 다시 받지 않는다", async () => {
  const s = setup({ list: [item(1)], decide: () => null });
  await s.run();
  assertEquals(s.source.detailCalls, [1]);
  await s.run();
  assertEquals(s.source.detailCalls, [1]);
  assertEquals(s.judge.calls.length, 2);
});

Deno.test("runOnce: PostGoneError → gone, 다음에 다시 안 고른다", async () => {
  const s = setup({
    list: [item(1), item(2)],
    details: (n) => {
      if (n === 2) throw new PostGoneError();
      return detail();
    },
  });
  const r = await s.run();
  assertEquals(r.gone, 1);
  assertEquals(r.judged, 1);
  assertEquals(s.store.row("fake", 2).status, "gone");
  const again = await s.run();
  assertEquals(again.gone, 0);
  assertEquals(again.judged, 0);
  assertEquals(s.source.detailCalls, [2, 1]);
});

Deno.test("runOnce: 판단 null → attempts+1, maxAttempts 번 실패하면 안 고른다", async () => {
  const s = setup({
    list: [item(1), item(2)],
    decide: (p) => p.key === "fake:1" ? null : ok(p.key),
    cfg: { maxAttempts: 2 },
  });
  const r = await s.run();
  assertEquals(r.failed, 1);
  assertEquals(r.judged, 1);
  assertEquals(s.store.row("fake", 1).status, "judge_failed");
  assertEquals(s.store.row("fake", 1).attempts, 1);

  const r2 = await s.run();
  assertEquals(r2.failed, 1);
  assertEquals(s.store.row("fake", 1).attempts, 2);

  const r3 = await s.run();
  assertEquals(r3.failed, 0);
  assertEquals(s.judge.calls.length, 3); // 셋째 실행에서는 판단 호출 없음
});

Deno.test("runOnce: 상세 받기가 다른 이유로 실패하면 그 글만 실패로 센다", async () => {
  const s = setup({
    list: [item(1), item(2)],
    details: (n) => {
      if (n === 2) throw new Error("timeout");
      return detail();
    },
  });
  const r = await s.run();
  assertEquals(r.failed, 1);
  assertEquals(r.judged, 1);
  assertEquals(s.store.row("fake", 2).status, "judge_failed");
  assertEquals(s.store.row("fake", 2).attempts, 1);
});

Deno.test("runOnce: JudgeUnavailableError → judgeError, 남은 글은 그대로", async () => {
  const s = setup({
    decide: (p) => p.key === "fake:2" ? "unavailable" : ok(p.key),
  });
  const r = await s.run();
  // 최신(3) 먼저: 3 판단됨, 2 에서 멈춤, 1 은 손대지 않음
  assertEquals(r.judged, 1);
  assertEquals(r.failed, 0);
  assert(r.judgeError !== null && r.judgeError.includes("서버 꺼짐"));
  assertEquals(s.store.row("fake", 3).status, "judged");
  for (const n of [1, 2]) {
    assertEquals(s.store.row("fake", n).status, "collected");
    assertEquals(s.store.row("fake", n).attempts, 0);
  }
  assertEquals(s.source.detailCalls, [3, 2]);
});

Deno.test("runOnce: fetchList 가 던져도 쌓인 글 판단은 진행", async () => {
  let fail = false;
  const s = setup({
    list: () => {
      if (fail) throw new Error("목록 500");
      return [item(1), item(2)];
    },
    cfg: { judgeBatch: 1 },
  });
  await s.run();
  fail = true;
  const r = await s.run();
  assertEquals(r.collected, 0);
  assert(r.listError !== null && r.listError.includes("목록 500"));
  assertEquals(r.judged, 1);
  assertEquals(s.store.row("fake", 1).status, "judged");
});

Deno.test("runOnce: 시간 예산을 넘으면 남은 글은 상태 그대로", async () => {
  let t = 0;
  const s = setup({
    now: () => t,
    cfg: { timeBudgetMs: 1000 },
    decide: (p) => {
      t += 600; // 판단 한 번에 0.6초
      return ok(p.key);
    },
  });
  const r = await s.run();
  // 0 → 판단(3) → 600 → 판단(2) → 1200 → 예산 초과, 1 은 그대로
  assertEquals(r.judged, 2);
  assertEquals(s.store.row("fake", 1).status, "collected");
  assertEquals(s.source.detailCalls, [3, 2]);
});

function like(
  s: ReturnType<typeof setup>,
  postNo: number,
  updatedAt: number,
) {
  s.store.reactions.set(keyOf("fake", postNo), {
    liked: true,
    bookmarked: false,
    updatedAt,
  });
}

Deno.test("runOnce: 좋아요 2개면 취향을 갱신하지 않는다", async () => {
  const s = setup({ list: [item(1), item(2), item(3)] });
  await s.run(); // 셋 다 판단
  like(s, 1, s.store.now() + 1);
  like(s, 2, s.store.now() + 1);
  s.advance(10);
  const r = await s.run();
  assertEquals(r.tasteUpdated, false);
  assertEquals(s.judge.tasteCalls.length, 0);
  assertEquals(s.store.taste.summary, null);
});

Deno.test("runOnce: 좋아요 3개 이상 + 갱신 필요 → 취향 갱신, 판단에 쓴다", async () => {
  const s = setup({ list: [item(1), item(2), item(3)] });
  await s.run();
  for (const n of [1, 2, 3]) like(s, n, s.store.now() + 1);
  s.advance(10);
  s.source.list = [item(4)];
  const r = await s.run();
  assertEquals(r.tasteUpdated, true);
  assertEquals(s.judge.tasteCalls.length, 1);
  assertEquals(s.judge.tasteCalls[0].titles.length, 3);
  assertEquals(s.store.taste.summary, "취향 3");
  assertEquals(s.store.taste.likedCount, 3);
  // 새 글 판단에 갱신된 취향이 들어간다
  assertEquals(s.judge.calls.at(-1)!.taste, "취향 3");

  // 이후 좋아요 변화가 없으면 다시 갱신하지 않는다
  s.advance(10);
  const r2 = await s.run();
  assertEquals(r2.tasteUpdated, false);
  assertEquals(s.judge.tasteCalls.length, 1);
});

Deno.test("runOnce: 14일 지난 글 중 북마크한 것만 남는다", async () => {
  const s = setup({ list: [item(1), item(2)], cfg: { judgeBatch: 0 } });
  await s.run();
  s.store.reactions.set(keyOf("fake", 1), {
    liked: false,
    bookmarked: true,
    updatedAt: s.store.now(),
  });
  s.advance(15 * dayMs);
  s.source.list = [];
  await s.run();
  assert(s.store.rows.has(keyOf("fake", 1)));
  assert(!s.store.rows.has(keyOf("fake", 2)));
});

Deno.test("runOnce: 이미지를 안 쓰는 판단기(rules)면 이미지를 받지 않는다", async () => {
  const http = fakeFetch(() =>
    new Response(new Uint8Array([137, 80, 78, 71]), {
      headers: { "content-type": "image/png" },
    })
  );
  const source = new FakeSource(
    [item(1)],
    () => detail({ imageUrls: ["https://img.example/a.png"] }),
  );
  source.imageFetch = http.fn;
  const judge = new FakeJudge();
  (judge as { usesImages?: boolean }).usesImages = false;
  await runOnce({
    cfg: cfg(),
    sources: [source],
    judge,
    store: new FakeFeedStore(),
    now: () => 0,
  });
  assertEquals(http.calls.length, 0);
  assertEquals(judge.calls[0].posts[0].images, []);
});

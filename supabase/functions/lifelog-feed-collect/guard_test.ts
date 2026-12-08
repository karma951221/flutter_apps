import { assertEquals } from "@std/assert";
import {
  isServiceCaller,
  leaseTtlSeconds,
  type RunLease,
  runWithLease,
} from "./guard.ts";

const req = (auth?: string) =>
  new Request("http://x/", {
    method: "POST",
    headers: auth === undefined ? {} : { authorization: auth },
  });

Deno.test("service 키만 통과한다", () => {
  assertEquals(isServiceCaller(req("Bearer svc-key"), "svc-key"), true);
  assertEquals(isServiceCaller(req("bearer svc-key"), "svc-key"), true);
});

Deno.test("anon 키 · 없는 헤더 · 빈 토큰은 거부한다", () => {
  assertEquals(isServiceCaller(req("Bearer anon-key"), "svc-key"), false);
  assertEquals(isServiceCaller(req(), "svc-key"), false);
  assertEquals(isServiceCaller(req("Bearer "), "svc-key"), false);
  assertEquals(isServiceCaller(req("svc-key"), "svc-key"), false);
  assertEquals(isServiceCaller(req("Bearer svc-key2"), "svc-key"), false);
});

Deno.test("서버에 service 키가 없으면(빈 값) 아무도 통과하지 못한다", () => {
  assertEquals(isServiceCaller(req("Bearer "), ""), false);
  assertEquals(isServiceCaller(req("Bearer x"), ""), false);
});

class MemLease implements RunLease {
  holder: string | null = null;
  released: string[] = [];
  ttl: number | null = null;
  acquireRun(ttl: number): Promise<string | null> {
    this.ttl = ttl;
    if (this.holder !== null) return Promise.resolve(null);
    this.holder = "tok";
    return Promise.resolve("tok");
  }
  releaseRun(token: string): Promise<void> {
    this.released.push(token);
    this.holder = null;
    return Promise.resolve();
  }
}

Deno.test("임대를 쥔 동안 온 두 번째 실행은 건너뛴다", async () => {
  const lease = new MemLease();
  let ran = 0;
  let unblock!: () => void;
  const gate = new Promise<void>((r) => unblock = r);
  const first = runWithLease(lease, async () => {
    ran++;
    await gate;
    return "first";
  });
  await Promise.resolve();
  const second = await runWithLease(lease, () => {
    ran++;
    return Promise.resolve("second");
  });
  assertEquals(second, { skipped: "running" });
  assertEquals(ran, 1);
  unblock();
  assertEquals(await first, "first");
  assertEquals(lease.released, ["tok"]);
  assertEquals(lease.ttl, leaseTtlSeconds);
  // 놓은 뒤에는 다시 돈다
  assertEquals(
    await runWithLease(lease, () => Promise.resolve("third")),
    "third",
  );
});

Deno.test("실행이 던져도 임대를 놓는다", async () => {
  const lease = new MemLease();
  let threw = false;
  try {
    await runWithLease(lease, () => Promise.reject(new Error("boom")));
  } catch {
    threw = true;
  }
  assertEquals(threw, true);
  assertEquals(lease.released, ["tok"]);
});

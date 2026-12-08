// 호출자 확인(service_role 만)과 겹침 방지(실행 임대). index.ts 가 쓰고, 단위 테스트가 직접 부른다.

/** 한 번에 한 실행만. 비정상 종료에도 ttl 뒤 풀린다. */
export interface RunLease {
  /** 잡으면 토큰, 남이 쥐고 있으면 null */
  acquireRun(ttlSeconds: number): Promise<string | null>;
  releaseRun(token: string): Promise<void>;
}

/** 실행 한 번의 최대 시간(함수 예산 120초 + 여유)보다 길게. 그 뒤엔 임대가 저절로 풀린다. */
export const leaseTtlSeconds = 600;

export type SkippedReport = { skipped: "running" };

/** Authorization 의 Bearer 토큰이 service_role 키와 같을 때만 true. 토큰은 로그에 쓰지 않는다. */
export function isServiceCaller(req: Request, serviceKey: string): boolean {
  if (serviceKey === "") return false;
  const m = /^Bearer\s+(.+)$/i.exec(req.headers.get("authorization") ?? "");
  const token = m?.[1].trim() ?? "";
  return constantTimeEqual(token, serviceKey);
}

function constantTimeEqual(a: string, b: string): boolean {
  const x = new TextEncoder().encode(a);
  const y = new TextEncoder().encode(b);
  let diff = x.length ^ y.length;
  for (let i = 0; i < Math.max(x.length, y.length); i++) {
    diff |= (x[i] ?? 0) ^ (y[i] ?? 0);
  }
  return diff === 0;
}

/** 임대를 잡고 run 을 돌린 뒤 놓는다. 남이 돌고 있으면 run 을 부르지 않고 skipped 를 돌려준다. */
export async function runWithLease<T>(
  lease: RunLease,
  run: () => Promise<T>,
): Promise<T | SkippedReport> {
  const token = await lease.acquireRun(leaseTtlSeconds);
  if (token === null) return { skipped: "running" };
  try {
    return await run();
  } finally {
    try {
      await lease.releaseRun(token);
    } catch (e) {
      // 놓지 못해도 임대는 ttl 뒤 풀린다.
      console.error(
        `lease release failed: ${e instanceof Error ? e.message : String(e)}`,
      );
    }
  }
}

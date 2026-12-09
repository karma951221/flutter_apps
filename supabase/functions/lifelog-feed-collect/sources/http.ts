// 디시 요청용 fetch. 모바일 UA, 요청 사이 최소 간격, 요청당 타임아웃을 지킨다.
// 상태 코드를 돌려줘서 소스가 404 → PostGoneError 처럼 직접 가를 수 있게 한다.

export type FetchText = (
  url: string,
  init?: { headers?: Record<string, string>; method?: string; body?: string },
) => Promise<{ status: number; text: string }>;

export const mobileUserAgent =
  "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Mobile Safari/537.36";

// PC 목록(gall.dcinside.com)은 모바일 UA 면 m.dcinside.com 으로 302 된다. 그 요청에만 쓴다.
export const desktopUserAgent =
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36";

export type FetchTextOptions = {
  gapMs: number;
  timeoutMs?: number;
  fetch?: typeof fetch;
  now?: () => number;
  sleep?: (ms: number) => Promise<void>;
};

export const minGapMs = 1000;

const defaultSleep = (ms: number) =>
  new Promise<void>((resolve) => setTimeout(resolve, ms));

/**
 * 디시 요청 규칙(모바일 UA 기본, 요청 시작 사이 최소 간격, 타임아웃)을 지키는
 * fetch 호환 함수. 목록 · 상세(createFetchText)와 이미지가 같은 줄을 써야
 * 간격이 지켜지므로 소스마다 하나를 만들어 나눠 쓴다.
 */
export function createPacedFetch(opts: FetchTextOptions): typeof fetch {
  const doFetch = opts.fetch ?? fetch;
  const now = opts.now ?? Date.now;
  const sleep = opts.sleep ?? defaultSleep;
  const timeoutMs = opts.timeoutMs ?? 10_000;
  // 설정이 더 작게 와도 디시 요청 간격은 1초 밑으로 내리지 않는다.
  const gapMs = Math.max(minGapMs, opts.gapMs);

  let lastStart: number | null = null;
  // 동시에 불려도 한 줄로 세워 간격을 지킨다.
  let queue: Promise<unknown> = Promise.resolve();

  const run = async (input: string | URL | Request, init?: RequestInit) => {
    if (lastStart !== null) {
      const wait = lastStart + gapMs - now();
      if (wait > 0) await sleep(wait);
    }
    lastStart = now();
    const headers = new Headers(init?.headers);
    if (!headers.has("User-Agent")) headers.set("User-Agent", mobileUserAgent);
    const timeout = AbortSignal.timeout(timeoutMs);
    return await doFetch(input, {
      ...init,
      headers,
      signal: init?.signal ? AbortSignal.any([init.signal, timeout]) : timeout,
    });
  };

  return ((input: string | URL | Request, init?: RequestInit) => {
    const next = queue.then(() => run(input, init));
    queue = next.catch(() => undefined);
    return next;
  }) as typeof fetch;
}

/** paced fetch 위에 상태 · 본문 글을 돌려주는 FetchText 를 얹는다. */
export function fetchTextFrom(paced: typeof fetch): FetchText {
  return async (url, init) => {
    const res = await paced(url, {
      method: init?.method ?? "GET",
      headers: init?.headers,
      body: init?.body,
    });
    return { status: res.status, text: await res.text() };
  };
}

export function createFetchText(opts: FetchTextOptions): FetchText {
  return fetchTextFrom(createPacedFetch(opts));
}

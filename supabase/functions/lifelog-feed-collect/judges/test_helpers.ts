// 판단기 테스트 공용: 요청을 기록하는 가짜 fetch.

export type Recorded = {
  url: string;
  method: string;
  headers: Headers;
  body: unknown;
};

export function fakeFetch(
  respond: (req: Recorded, n: number) => Response | Promise<Response>,
) {
  const calls: Recorded[] = [];
  const fn = (async (input: RequestInfo | URL, init?: RequestInit) => {
    const raw = init?.body;
    const rec: Recorded = {
      url: String(input),
      method: init?.method ?? "GET",
      headers: new Headers(init?.headers),
      body: typeof raw === "string" ? JSON.parse(raw) : raw,
    };
    calls.push(rec);
    return await respond(rec, calls.length - 1);
  }) as typeof fetch;
  return { fn, calls };
}

export const json = (data: unknown, status = 200) =>
  new Response(JSON.stringify(data), {
    status,
    headers: { "content-type": "application/json" },
  });

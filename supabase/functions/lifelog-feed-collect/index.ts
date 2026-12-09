// lifelog-feed-collect: cron(서비스 키)이 POST 로 부르면 한 번 수집 · 판단하고 RunReport 를 돌려준다.
// verify_jwt 는 기본(켜짐)이지만 anon 키도 통과하므로 Bearer 가 service_role 키인지 따로 확인한다(아니면 403).
// SUPABASE_URL · SUPABASE_SERVICE_ROLE_KEY 는 edge runtime 이 넣어 준다.
// 한 번에 한 실행만: DB 의 실행 임대(lifelog_feed_run_lease)를 잡지 못하면 { skipped: "running" } 200.

import { createClient } from "@supabase/supabase-js";
import { loadConfig } from "./config.ts";
import { isServiceCaller, runWithLease } from "./guard.ts";
import { createJudge } from "./judges/judge.ts";
import { runOnce } from "./pipeline.ts";
import { createSources } from "./sources/registry.ts";
import { SupabaseFeedStore } from "./store.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") {
    return Response.json({ error: "method not allowed" }, {
      status: 405,
      headers: { allow: "POST" },
    });
  }
  try {
    const env = (k: string) => Deno.env.get(k);
    const url = env("SUPABASE_URL");
    const key = env("SUPABASE_SERVICE_ROLE_KEY");
    if (!url || !key) throw new Error("SUPABASE_URL / SERVICE_ROLE_KEY 없음");
    if (!isServiceCaller(req, key)) {
      return Response.json({ error: "service_role only" }, { status: 403 });
    }

    const cfg = loadConfig(env);
    const db = createClient(url, key, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const store = new SupabaseFeedStore(db);
    // 설정 오류(허용 안 되는 claude 모델 등)는 여기서 던져 아래 catch 가 500 + console.error 로 드러낸다
    const judge = createJudge(cfg, undefined, store);
    const report = await runWithLease(
      store,
      () =>
        runOnce({
          cfg,
          sources: createSources(cfg),
          judge,
          store,
          now: () => Date.now(),
        }),
    );
    return Response.json(report);
  } catch (e) {
    const message = e instanceof Error ? e.message : String(e);
    console.error(`lifelog-feed-collect failed: ${message}`);
    return Response.json({ error: message }, { status: 500 });
  }
});

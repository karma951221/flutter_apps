// lifelog-feed-collect: cron(서비스 키)이 POST 로 부르면 한 번 수집 · 판단하고 RunReport 를 돌려준다.
// verify_jwt 는 기본(켜짐). SUPABASE_URL · SUPABASE_SERVICE_ROLE_KEY 는 edge runtime 이 넣어 준다.

import { createClient } from "@supabase/supabase-js";
import { loadConfig } from "./config.ts";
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

    const cfg = loadConfig(env);
    const db = createClient(url, key, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const report = await runOnce({
      cfg,
      sources: createSources(cfg),
      judge: createJudge(cfg),
      store: new SupabaseFeedStore(db),
      now: () => Date.now(),
    });
    return Response.json(report);
  } catch (e) {
    const message = e instanceof Error ? e.message : String(e);
    console.error(`lifelog-feed-collect failed: ${message}`);
    return Response.json({ error: message }, { status: 500 });
  }
});

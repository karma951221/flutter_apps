-- lifelog-feed-collect 를 10분마다 부르는 cron 등록(로컬 전용, 마이그레이션 아님).
-- 개발 중에는 켜 두지 않는다. 확인이 끝나면 맨 아래 해제 구문을 돌린다.
--
--   docker exec -i supabase_db_socialapp psql -U postgres < supabase/scripts/lifelog_feed_cron.sql
--
-- 함수는 `supabase functions serve lifelog-feed-collect --env-file ...` 로 떠 있어야 한다.
-- DB 컨테이너에서 함수 주소는 kong(supabase_network_<project>)이다.
-- 여러 번 돌려도 된다: 확장은 if not exists, cron.schedule 은 같은 이름이면 덮어쓴다.

create extension if not exists pg_cron;
create extension if not exists pg_net;

select cron.schedule(
  'lifelog-feed-collect',
  '*/10 * * * *',
  $$
  select net.http_post(
    url := 'http://kong:8000/functions/v1/lifelog-feed-collect',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      -- 로컬 데모 service_role 키(supabase/tests 스크립트와 같다). 원격에서는 vault 로 바꾼다.
      'Authorization', 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU'
    ),
    body := '{}'::jsonb,
    -- 함수는 FEED_TIME_BUDGET_MS(기본 120초) 안에서 판단을 끊는다. 응답까지 기다린다.
    timeout_milliseconds := 180000
  );
  $$
);

-- 확인:
--   select status, return_message, start_time from cron.job_run_details
--     where jobid = (select jobid from cron.job where jobname = 'lifelog-feed-collect')
--     order by start_time desc limit 5;
--   select status_code, left(content, 200), created from net._http_response
--     order by created desc limit 5;
--
-- 해제:
--   select cron.unschedule('lifelog-feed-collect');

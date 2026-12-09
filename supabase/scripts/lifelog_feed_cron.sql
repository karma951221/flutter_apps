-- lifelog-feed-collect 를 10분마다 부르는 cron 등록(로컬 전용, 마이그레이션 아님).
-- 개발 중에는 켜 두지 않는다. 확인이 끝나면 맨 아래 해제 구문을 돌린다.
--
--   KEY=$(supabase status -o env | sed -n 's/^SERVICE_ROLE_KEY="\(.*\)"$/\1/p')
--   docker exec -i supabase_db_socialapp psql -U postgres -v service_key="$KEY" \
--     < supabase/scripts/lifelog_feed_cron.sql
--
-- 함수는 service_role 만 부를 수 있어서(anon 은 403) 설치할 때 service_role 키를 psql 변수 service_key 로 넘긴다.
-- 키는 저장소에 적지 않는다. cron.job 의 명령에 풀려 들어가므로 로컬 DB 전용이다(원격은 vault 로 바꾼다).
--
-- 함수는 `supabase functions serve lifelog-feed-collect --env-file ...` 로 떠 있어야 한다.
-- DB 컨테이너에서 함수 주소는 kong(supabase_network_<project>)이다.
-- 여러 번 돌려도 된다: 확장은 if not exists, cron.schedule 은 같은 이름이면 덮어쓴다.

create extension if not exists pg_cron;
create extension if not exists pg_net;

select cron.schedule(
  'lifelog-feed-collect',
  '*/10 * * * *',
  format($cmd$
  select net.http_post(
    url := 'http://kong:8000/functions/v1/lifelog-feed-collect',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer %s'
    ),
    body := '{}'::jsonb,
    -- 함수는 FEED_TIME_BUDGET_MS(기본 120초) 안에서 판단을 끊는다. 응답까지 기다린다.
    timeout_milliseconds := 180000
  );
  $cmd$, :'service_key')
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

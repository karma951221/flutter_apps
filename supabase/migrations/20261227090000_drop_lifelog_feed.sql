-- Life Log(walk) 피드 기능 제거. 앱의 피드 탭 · 수집 함수(lifelog-feed-collect)와 함께 표를 지운다.
-- 모은 글 · 좋아요 · 북마크 · 비용 장부가 모두 사라진다(되돌릴 수 없다).

-- 로컬에서 수집 cron 을 켜 두었으면 함께 푼다. pg_cron 이 없는 DB 에서는 건너뛴다.
do $$
begin
  if to_regclass('cron.job') is not null then
    execute $cmd$
      select cron.unschedule(jobid) from cron.job where jobname = 'lifelog-feed-collect'
    $cmd$;
  end if;
end;
$$;

drop function if exists public.lifelog_feed_acquire_run(integer);
drop function if exists public.lifelog_feed_release_run(uuid);
drop function if exists public.lifelog_feed_reserve(text, text, numeric, numeric);
drop function if exists public.lifelog_feed_settle(bigint, integer, integer, numeric);

drop table if exists public.lifelog_feed_run_lease;
drop table if exists public.lifelog_feed_api_usage;
drop table if exists public.lifelog_feed_taste;
drop table if exists public.lifelog_feed_reactions;
drop table if exists public.lifelog_feed_posts;

-- =============================================================================
-- Life Log 피드 — 수집 실행 임대(lease)
--
-- lifelog-feed-collect 가 겹쳐 돌면 DC 요청 간격(1초)이 깨지고 같은 글을 두 번 판단해 비용을 두 번 쓴다.
-- 한 행짜리 표를 임대로 쓴다: 실행은 시작할 때 lifelog_feed_acquire_run 으로 임대를 잡고(남이 쥐고 있으면
-- null), 끝나면 lifelog_feed_release_run 으로 놓는다. 비정상 종료에도 임대는 ttl 뒤 저절로 풀린다.
-- 연결 풀에서 세션 advisory lock 이 새는 문제를 피하려고 락 대신 만료 시각 행을 쓴다.
--
-- 결과의 전체 모습은 apps/trader/docs/schema.md §20 을 본다.
-- =============================================================================

create table public.lifelog_feed_run_lease (
  id           int         primary key check (id = 1),
  holder       uuid        not null,
  locked_until timestamptz not null
);

alter table public.lifelog_feed_run_lease enable row level security;
revoke all privileges on public.lifelog_feed_run_lease from anon, authenticated;

create function public.lifelog_feed_acquire_run(p_ttl_seconds integer)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_holder uuid := gen_random_uuid();
  v_ttl    integer := least(greatest(coalesce(p_ttl_seconds, 600), 1), 3600);
begin
  -- 행이 없으면 넣고, 있으면 만료됐을 때만 가져온다. 남이 쥐고 있으면 0행 → null.
  insert into public.lifelog_feed_run_lease as l (id, holder, locked_until)
  values (1, v_holder, now() + make_interval(secs => v_ttl))
  on conflict (id) do update
    set holder = excluded.holder, locked_until = excluded.locked_until
    where l.locked_until <= now();
  if found then
    return v_holder;
  end if;
  return null;
end;
$$;

create function public.lifelog_feed_release_run(p_holder uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  -- 내 임대일 때만 놓는다(만료 뒤 다른 실행이 가져갔으면 건드리지 않는다).
  update public.lifelog_feed_run_lease
    set locked_until = now()
    where id = 1 and holder = p_holder;
$$;

revoke all on function public.lifelog_feed_acquire_run(integer) from public, anon, authenticated;
revoke all on function public.lifelog_feed_release_run(uuid) from public, anon, authenticated;
grant execute on function public.lifelog_feed_acquire_run(integer) to service_role;
grant execute on function public.lifelog_feed_release_run(uuid) to service_role;

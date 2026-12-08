-- =============================================================================
-- Life Log 피드 — Claude 비용 예약 · 정산 함수
--
-- lifelog_feed_api_usage 에 "쓰기 전에 예약, 쓴 뒤에 정산" 을 얹는다. Edge Function 은 Claude 를
-- 부르기 전에 lifelog_feed_reserve 로 최악 비용을 한 행으로 잡고(월 예산을 넘으면 null),
-- 응답을 받으면 lifelog_feed_settle 로 실제 비용으로 바꾼다. 정산이 실패하거나 응답이 없으면
-- 예약(최악 비용)이 그대로 남아 보수적으로 센다. 확인 · 삽입이 한 트랜잭션(advisory lock)이라
-- 동시에 불러도 예산을 넘지 못한다.
--
-- 결과의 전체 모습은 apps/trader/docs/schema.md §20 을 본다.
-- =============================================================================

create function public.lifelog_feed_reserve(
  p_model      text,
  p_post_key   text,
  p_worst_cost numeric,
  p_budget     numeric
) returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_start  timestamptz;
  v_spent  numeric;
  v_worst  numeric;
  v_budget numeric;
  v_id     bigint;
begin
  -- 월 예산은 30 을 넘을 수 없다(낮추기만). 0 이하 · null 이면 예약하지 않는다.
  v_budget := least(p_budget, 30);
  if p_worst_cost is null or p_worst_cost < 0 or v_budget is null or v_budget <= 0 then
    return null;
  end if;
  v_worst := ceil(p_worst_cost * 100000000) / 100000000;

  perform pg_advisory_xact_lock(hashtext('lifelog_feed_api_usage'));

  -- Asia/Seoul 달력 월의 시작
  v_start := date_trunc('month', now() at time zone 'Asia/Seoul') at time zone 'Asia/Seoul';
  select coalesce(sum(cost_usd), 0) into v_spent
    from public.lifelog_feed_api_usage
   where created_at >= v_start;

  if v_spent + v_worst > v_budget then
    return null;
  end if;

  insert into public.lifelog_feed_api_usage (model, input_tokens, output_tokens, cost_usd, post_key)
  values (p_model, 0, 0, v_worst, p_post_key)
  returning id into v_id;
  return v_id;
end;
$$;

create function public.lifelog_feed_settle(
  p_id            bigint,
  p_input_tokens  integer,
  p_output_tokens integer,
  p_actual_cost   numeric
) returns void
language sql
security definer
set search_path = ''
as $$
  update public.lifelog_feed_api_usage
     set input_tokens = p_input_tokens,
         output_tokens = p_output_tokens,
         cost_usd = p_actual_cost
   where id = p_id;
$$;

comment on function public.lifelog_feed_reserve(text, text, numeric, numeric) is
  '이번 달(Asia/Seoul) 누적 + 최악 비용이 예산(최대 30) 이하일 때만 예약 행을 넣고 id 를 돌려준다. 넘으면 null. service_role 전용.';
comment on function public.lifelog_feed_settle(bigint, integer, integer, numeric) is
  '예약 행의 비용을 실제 토큰 · 비용으로 바꾼다. service_role 전용.';

revoke all on function public.lifelog_feed_reserve(text, text, numeric, numeric) from public, anon, authenticated;
revoke all on function public.lifelog_feed_settle(bigint, integer, integer, numeric) from public, anon, authenticated;
grant execute on function public.lifelog_feed_reserve(text, text, numeric, numeric) to service_role;
grant execute on function public.lifelog_feed_settle(bigint, integer, integer, numeric) to service_role;

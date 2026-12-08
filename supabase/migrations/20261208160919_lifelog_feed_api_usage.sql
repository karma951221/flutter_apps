-- =============================================================================
-- Life Log 피드 — lifelog_feed_api_usage (Claude 판단기 호출 한 건당 한 행)
--
-- 월 예산 상한을 지키는 장부다. Edge Function(lifelog-feed-collect)이 Claude 를 부르기 전에
-- 이번 달(Asia/Seoul) 누적 cost_usd 를 읽고, 부른 뒤 응답 usage 로 계산한 비용을 적는다.
-- 앱(anon · authenticated)은 이 표를 읽지도 쓰지도 못한다. service_role 만.
--
-- 결과의 전체 모습은 apps/trader/docs/schema.md §20 을 본다.
-- =============================================================================

create table public.lifelog_feed_api_usage (
  id            bigint        generated always as identity primary key,
  created_at    timestamptz   not null default now(),
  model         text          not null,
  input_tokens  integer       not null default 0 check (input_tokens >= 0),
  output_tokens integer       not null default 0 check (output_tokens >= 0),
  cost_usd      numeric(14,8) not null check (cost_usd >= 0),
  post_key      text
);

create index lifelog_feed_api_usage_created_idx
  on public.lifelog_feed_api_usage (created_at);

comment on table public.lifelog_feed_api_usage is
  'Claude 호출 1건의 토큰 · 비용(USD) 장부. 월 예산 상한 판단용. service_role 만 읽고 쓴다.';
comment on column public.lifelog_feed_api_usage.post_key is
  '판단한 글의 `source_id:post_no`. 취향 요약처럼 글이 없는 호출은 null.';

alter table public.lifelog_feed_api_usage enable row level security;
-- 정책을 두지 않는다: anon · authenticated 는 어떤 행도 볼 수 없다(service_role 은 RLS 우회).

revoke all privileges on public.lifelog_feed_api_usage from anon, authenticated;

-- 기본 권한에 기대지 않고 명시한다. 수정은 주지 않는다(장부는 덧붙이기만, 지우기는 정리용).
grant select, insert, delete on public.lifelog_feed_api_usage to service_role;
grant usage, select on sequence public.lifelog_feed_api_usage_id_seq to service_role;

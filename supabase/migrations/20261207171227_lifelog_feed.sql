-- =============================================================================
-- Life Log(walk 앱) 피드 — lifelog_feed_posts · lifelog_feed_reactions · lifelog_feed_taste
--
-- 디시인사이드 실베 글을 Edge Function(lifelog-feed-collect)이 모아 AI 로 "웃긴가" 를
-- 판정해 넣고, 앱이 그것을 피드로 보여 준다. pawlog 의 walk_posts 와 섞이지 않게
-- lifelog_feed_ 접두사를 쓴다.
--
-- 1단계 권한(계정 없이 쓰는 개인 도구): anon · authenticated 는 posts · taste 를 읽고,
-- reactions 는 읽고 쓴다. posts · taste 쓰기는 service_role(Edge Function)만 한다.
-- 원격 반영 금지 — 원격 db push 전에 인증 + RLS(사용자별 reactions) 전환이 첫 작업이다.
--
-- 결과의 전체 모습은 apps/trader/docs/schema.md §20 을 본다.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. 테이블
-- -----------------------------------------------------------------------------

create table public.lifelog_feed_posts (
  source_id     text        not null,
  post_no       bigint      not null,
  title         text        not null,
  board         text,
  url           text        not null,
  posted_at     timestamptz,
  upvotes       integer,
  comment_count integer,
  thumbnail_url text,
  body_text     text,
  image_urls    text[]      not null default '{}',
  best_comments jsonb       not null default '[]',
  status        text        not null default 'collected'
                            check (status in ('collected', 'judged', 'judge_failed', 'gone')),
  funny         real        check (funny between 0 and 1),
  types         text[]      not null default '{}',
  tags          text[]      not null default '{}',
  reason        text,
  judge         text,
  attempts      integer     not null default 0,
  judged_at     timestamptz,
  created_at    timestamptz not null default now(),
  primary key (source_id, post_no)
);

create index lifelog_feed_posts_status_created_idx
  on public.lifelog_feed_posts (status, created_at desc);
-- 피드는 판정된 글만 웃김 점수 순으로 읽는다. 부분 인덱스.
create index lifelog_feed_posts_funny_idx
  on public.lifelog_feed_posts (funny desc) where status = 'judged';

comment on table public.lifelog_feed_posts is
  '수집한 외부 글 한 건(source_id + post_no)과 AI 판정 결과. 쓰기는 service_role 만.';
comment on column public.lifelog_feed_posts.status is
  'collected(수집됨) → judged(판정 끝) | judge_failed(판정 실패, attempts 로 재시도) | gone(원본 삭제됨).';

create table public.lifelog_feed_reactions (
  source_id  text        not null,
  post_no    bigint      not null,
  liked      boolean     not null default false,
  bookmarked boolean     not null default false,
  seen_at    timestamptz,
  updated_at timestamptz not null default now(),
  primary key (source_id, post_no),
  foreign key (source_id, post_no)
    references public.lifelog_feed_posts (source_id, post_no) on delete cascade
);

comment on table public.lifelog_feed_reactions is
  '글에 대한 내 반응(좋아요 · 북마크 · 본 시각). 1단계는 계정이 없어 한 글에 한 행이다.';

create table public.lifelog_feed_taste (
  id          integer     primary key default 1 check (id = 1),
  summary     text,
  liked_count integer     not null default 0,
  updated_at  timestamptz not null default now()
);

comment on table public.lifelog_feed_taste is
  '좋아요를 바탕으로 만든 취향 요약. 항상 한 행(id = 1). 쓰기는 service_role 만.';

insert into public.lifelog_feed_taste (id) values (1);

-- -----------------------------------------------------------------------------
-- 2. RLS
-- -----------------------------------------------------------------------------

alter table public.lifelog_feed_posts     enable row level security;
alter table public.lifelog_feed_reactions enable row level security;
alter table public.lifelog_feed_taste     enable row level security;

-- service_role 은 RLS 를 우회한다. 아래는 anon · authenticated 몫이다.
create policy "lifelog_feed_posts_select"
  on public.lifelog_feed_posts for select to anon, authenticated
  using (true);

create policy "lifelog_feed_taste_select"
  on public.lifelog_feed_taste for select to anon, authenticated
  using (true);

-- 1단계: 계정이 없어 누구나 반응을 읽고 쓴다. 인증 도입 때 user_id 열 + 본인 정책으로 바꾼다.
create policy "lifelog_feed_reactions_select"
  on public.lifelog_feed_reactions for select to anon, authenticated
  using (true);
create policy "lifelog_feed_reactions_insert"
  on public.lifelog_feed_reactions for insert to anon, authenticated
  with check (true);
create policy "lifelog_feed_reactions_update"
  on public.lifelog_feed_reactions for update to anon, authenticated
  using (true) with check (true);

-- -----------------------------------------------------------------------------
-- 3. GRANT — 최소한만
-- -----------------------------------------------------------------------------
-- Supabase 기본 권한으로 붙은 것까지 모두 회수하고 필요한 것만 다시 준다.
revoke all privileges on public.lifelog_feed_posts     from anon, authenticated;
revoke all privileges on public.lifelog_feed_reactions from anon, authenticated;
revoke all privileges on public.lifelog_feed_taste     from anon, authenticated;

grant select on public.lifelog_feed_posts to anon, authenticated;
grant select on public.lifelog_feed_taste to anon, authenticated;
-- delete 는 주지 않는다. 반응 취소는 liked · bookmarked 를 false 로 되돌린다.
grant select, insert, update on public.lifelog_feed_reactions to anon, authenticated;

-- 수집 · 판정 Edge Function 은 service_role 로 돈다. 기본 권한에 기대지 않고 명시한다.
grant select, insert, update, delete on public.lifelog_feed_posts     to service_role;
grant select, insert, update, delete on public.lifelog_feed_reactions to service_role;
grant select, insert, update, delete on public.lifelog_feed_taste     to service_role;

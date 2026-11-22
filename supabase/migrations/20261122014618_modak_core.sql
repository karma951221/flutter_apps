-- =============================================================================
-- 모닥(modak) 1단계 기능 바닥 — M1 auth · M2 groups · M3 chat · M4 events · M5 safety
--
-- 취미로 모이는 동네 모임 앱. 트레이더 · pawlog 와 같은 프로젝트 · 같은 계정(profiles)을
-- 쓰고, 트레이더의 posts · chat_* 와 섞이지 않게 테이블마다 modak_ 접두사를 붙인다.
-- 의도와 결정은 apps/modak/docs/overview.md §5–7 과 features/<name>/plan.md 에 있다.
--
-- 모양:
--   - 쓰기는 대부분 RPC(security definer + auth.uid() 검사 + modak_require_ready()).
--     메시지 보내기와 신고만 RLS 아래 직접 insert 다.
--   - 읽기는 security_invoker 보기 넷. 멤버 판정은 definer 헬퍼 modak_is_member() 하나.
--   - 정원이 걸린 곳(가입 · 참여)은 부모 행을 잠근 뒤 센다(모닥은 for no key update, 불 지피기는 for update).
--   - 오류는 raise exception using errcode = 'P0001', message = '<code>' — 앱이 message 로 분기.
--     로그인 안 함 · 권한 없음은 42501, 입력 형식(관심사 · 대표사진 경로 · 정원)은 22023.
--
-- 결과의 전체 모습은 apps/trader/docs/schema.md §19 를 본다.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. 테이블
-- -----------------------------------------------------------------------------

-- 관심사 목록(seed, 읽기 전용). 앱은 label 을 서버에서 읽는다.
create table public.modak_interests (
  slug  text primary key check (slug ~ '^[a-z][a-z0-9_]{1,29}$'),
  label text not null check (char_length(btrim(label)) between 1 and 20),
  sort  integer not null
);

comment on table public.modak_interests is
  '모닥 관심사 목록(seed). 클라이언트는 읽기만 한다.';

insert into public.modak_interests (slug, label, sort) values
  ('running',   '러닝',       1),
  ('hiking',    '등산',       2),
  ('workout',   '운동',       3),
  ('boardgame', '보드게임',   4),
  ('reading',   '독서',       5),
  ('movie',     '영화',       6),
  ('music',     '음악',       7),
  ('cooking',   '요리',       8),
  ('photo',     '사진',       9),
  ('travel',    '여행',      10),
  ('game',      '게임',      11),
  ('craft',     '공예',      12),
  ('pet',       '반려동물',  13),
  ('language',  '언어교환',  14),
  ('study',     '스터디',    15),
  ('cafe',      '카페·맛집', 16);

-- 모닥 전용 내 정보(1:1). 공용 profiles 를 앱별 열로 넓히지 않는다(M1 결정 3).
-- age_confirmed_at 이 있어야 모닥 쓰기 RPC 가 통과한다(modak_require_ready).
create table public.modak_profiles (
  user_id          uuid        primary key references public.profiles (id) on delete cascade,
  bio              text        check (bio is null or char_length(bio) <= 150),
  region           text        check (region is null or char_length(region) <= 30),
  -- 관심사 slug 배열. 원소가 modak_interests 에 있는지는 modak_upsert_profile 이 본다
  -- (배열 원소에는 FK 를 걸 수 없다).
  interests        text[]      not null default '{}' check (cardinality(interests) <= 10),
  age_confirmed_at timestamptz,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create trigger modak_profiles_set_updated_at
  before update on public.modak_profiles
  for each row execute function public.set_updated_at();

comment on table public.modak_profiles is
  '모닥 전용 소개 · 동네 · 관심사 · 만 14세 확인 시각. 쓰기는 modak_upsert_profile 로만 한다.';

-- 모닥(모임). 모닥지기(owner_id)가 탈퇴하면 null 이 되어 찾기에서 빠지고
-- 남은 멤버의 대화는 남는다(overview §5). 닫기는 소프트 삭제(deleted_at).
create table public.modak_groups (
  id            uuid        primary key default gen_random_uuid(),
  owner_id      uuid        references public.profiles (id) on delete set null,
  name          text        not null check (char_length(btrim(name)) between 2 and 30),
  description   text        check (description is null or char_length(description) <= 500),
  interest_slug text        not null references public.modak_interests (slug),
  region        text        not null check (char_length(btrim(region)) between 1 and 30),
  -- 버킷 modak-group-covers 안의 객체 경로('{id}/cover.webp'). 공개 URL 은 앱이 만든다.
  cover_path    text        check (cover_path is null or char_length(cover_path) <= 200),
  member_limit  integer     not null default 30 check (member_limit between 3 and 100),
  -- 'approval' 은 v2 를 위해 check 에만 둔다. v1 RPC 는 'open' 만 만든다.
  join_policy   text        not null default 'open' check (join_policy in ('open', 'approval')),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz
);

-- 찾기 커서 (created_at desc, id desc). 찾기에 나오는 행(살아 있고 모닥지기가 있는)만 담는다.
create index modak_groups_browse_idx
  on public.modak_groups (created_at desc, id desc)
  where deleted_at is null and owner_id is not null;

create index modak_groups_interest_browse_idx
  on public.modak_groups (interest_slug, created_at desc, id desc)
  where deleted_at is null and owner_id is not null;

-- 탈퇴 시 on delete set null 이 owner_id 로 찾는 경로.
create index modak_groups_owner_idx on public.modak_groups (owner_id);

create trigger modak_groups_set_updated_at
  before update on public.modak_groups
  for each row execute function public.set_updated_at();

comment on table public.modak_groups is
  '모닥(취미 모임). 쓰기는 modak_create_group · modak_update_group · modak_close_group RPC 로만 한다.';
comment on column public.modak_groups.deleted_at is
  '닫은 시각. 닫힌 모닥은 찾기에서 빠지지만 멤버는 계속 본다(읽기 전용).';

-- 멤버. 나가기 · 내보내기는 행 삭제다(M2 결정 4) — 다시 들어오면 새 행.
create table public.modak_group_members (
  group_id     uuid        not null references public.modak_groups (id) on delete cascade,
  user_id      uuid        not null references public.profiles (id) on delete cascade,
  role         text        not null default 'member' check (role in ('owner', 'member')),
  joined_at    timestamptz not null default now(),
  last_read_at timestamptz not null default now(),
  primary key (group_id, user_id)
);

-- 모닥마다 모닥지기는 하나.
create unique index modak_group_members_one_owner_idx
  on public.modak_group_members (group_id) where role = 'owner';

-- "내 모닥" 과 탈퇴 cascade 용. (group_id, ...) 쪽은 PK 가 덮는다.
create index modak_group_members_user_idx on public.modak_group_members (user_id);

comment on table public.modak_group_members is
  '모닥 멤버. 쓰기는 가입 · 나가기 · 내보내기 RPC 로만 한다. 조회는 같은 모닥 멤버만.';

-- 내보낸 사람. 여기 있으면 다시 가입할 수 없다(M2 결정 5). 클라이언트는 읽지도 못한다.
create table public.modak_group_bans (
  group_id   uuid        not null references public.modak_groups (id) on delete cascade,
  user_id    uuid        not null references public.profiles (id) on delete cascade,
  banned_by  uuid        references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  primary key (group_id, user_id)
);

create index modak_group_bans_user_idx on public.modak_group_bans (user_id);

comment on table public.modak_group_bans is
  '모닥지기가 내보낸 사람. modak_join_group 이 재가입을 거부한다. 클라이언트 권한 없음.';

-- 그룹 채팅. group_id 가 곧 방이다(M3 결정 1).
-- sender_id 는 default auth.uid() — INSERT GRANT 에서 빠져 있어 앱이 값을 넣을 수 없다.
-- 탈퇴하면 null(on delete set null)이 되어 대화가 남는다. 그래서 text 에 "sender 필수"
-- 제약을 걸지 않고, 보내는 사람 검사는 삽입 정책(sender_id = auth.uid())이 맡는다.
-- 시스템 메시지는 RPC 가 sender_id 를 null 로 명시해 넣는다.
create table public.modak_messages (
  id         uuid        primary key default gen_random_uuid(),
  group_id   uuid        not null references public.modak_groups (id) on delete cascade,
  sender_id  uuid        default auth.uid() references public.profiles (id) on delete set null,
  kind       text        not null default 'text' check (kind in ('text', 'system')),
  body       text        not null check (char_length(btrim(body)) between 1 and 1000),
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint modak_messages_system_has_no_sender check (kind = 'text' or sender_id is null)
);

-- 이전 대화 커서 (created_at desc, id desc).
create index modak_messages_group_created_idx
  on public.modak_messages (group_id, created_at desc, id desc)
  where deleted_at is null;

-- 탈퇴 시 on delete set null 이 sender_id 로 찾는 경로.
create index modak_messages_sender_idx on public.modak_messages (sender_id);

comment on table public.modak_messages is
  '모닥 그룹 채팅. 보내기는 RLS 아래 직접 insert(group_id, body), 시스템 메시지는 RPC 만 만든다.';

-- 불 지피기(모닥 안 일정). 취소는 canceled_at — 목록에 "꺼진 불" 로 남는다(M4 결정 5).
-- "미래" 조건은 행에 걸지 않는다(시간이 지나면 모든 행이 위반이 된다) — modak_create_event 가 본다.
create table public.modak_events (
  id          uuid        primary key default gen_random_uuid(),
  group_id    uuid        not null references public.modak_groups (id) on delete cascade,
  host_id     uuid        references public.profiles (id) on delete set null,
  title       text        not null check (char_length(btrim(title)) between 2 and 40),
  description text        check (description is null or char_length(description) <= 500),
  starts_at   timestamptz not null,
  place       text        not null check (char_length(btrim(place)) between 1 and 60),
  capacity    integer     check (capacity is null or capacity between 2 and 100),
  created_at  timestamptz not null default now(),
  canceled_at timestamptz
);

create index modak_events_group_starts_idx on public.modak_events (group_id, starts_at);
create index modak_events_host_idx on public.modak_events (host_id);

comment on table public.modak_events is
  '불 지피기(모닥 안 일정). 쓰기는 modak_create_event · modak_cancel_event RPC 로만 한다.';

create table public.modak_event_attendees (
  event_id  uuid        not null references public.modak_events (id) on delete cascade,
  user_id   uuid        not null references public.profiles (id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (event_id, user_id)
);

create index modak_event_attendees_user_idx on public.modak_event_attendees (user_id);

comment on table public.modak_event_attendees is
  '불 지피기 참여자. 쓰기는 modak_attend_event · modak_leave_event RPC 와 나가기 · 내보내기가 한다.';

-- 신고(M5). 트레이더 reports 의 대상 검사 트리거를 넓히지 않고 모닥 전용 표를 둔다.
create table public.modak_reports (
  id          uuid        primary key default gen_random_uuid(),
  reporter_id uuid        not null default auth.uid()
                          references public.profiles (id) on delete cascade,
  target_type text        not null check (target_type in ('group', 'message', 'user', 'event')),
  target_id   uuid        not null,
  reason      text        not null
                          check (reason in ('spam', 'harassment', 'sexual', 'scam', 'minor', 'other')),
  detail      text        check (detail is null or char_length(detail) <= 500),
  created_at  timestamptz not null default now(),
  -- 'other' 는 상세가 필수다(M5 결정 2).
  constraint modak_reports_other_needs_detail
    check (reason <> 'other' or char_length(btrim(coalesce(detail, ''))) >= 1),
  -- 같은 사람이 같은 대상을 두 번 신고하면 23505(409). 앱은 성공으로 본다(M5 결정 3).
  unique (reporter_id, target_type, target_id)
);

-- 운영 조회용(대상별로 신고 모아 보기).
create index modak_reports_target_idx on public.modak_reports (target_type, target_id);

comment on table public.modak_reports is
  '모닥 신고(대상 group · message · user · event). RLS 아래 직접 insert, 조회는 본인 것만.';

-- -----------------------------------------------------------------------------
-- 2. 헬퍼 함수
-- -----------------------------------------------------------------------------

-- 멤버 판정의 단일 기준. 정책 안에서 modak_group_members 를 직접 서브쿼리하면 그 표의
-- 정책이 다시 평가되어 42P17 이 난다(schema.md §11, 트레이더 is_room_member 와 같은 이유).
--
-- EXECUTE 를 anon 에게서 회수하지 않는다. modak_groups 의 조회 정책이 anon 에게도
-- 평가되고 그 안에서 이 함수를 부른다(schema.md §3 의 경고와 같은 함정).
-- anon 이면 auth.uid() 가 null 이라 언제나 false 다.
create function public.modak_is_member(p_group_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.modak_group_members m
     where m.group_id = p_group_id
       and m.user_id = (select auth.uid())
  );
$$;

comment on function public.modak_is_member(uuid) is
  '로그인 사용자가 이 모닥의 멤버인지. 모닥 RLS 의 단일 기준.';

grant execute on function public.modak_is_member(uuid) to anon, authenticated;

-- 멤버 수와 내 역할. modak_groups_with_stats 가 security_invoker 라 anon · 비멤버는
-- modak_group_members 를 읽지 못한다(GRANT · RLS 둘 다). 그래서 찾기 화면에 필요한
-- 두 값만 definer 함수로 꺼낸다 — 누가 멤버인지는 드러내지 않는다.
create function public.modak_member_count(p_group_id uuid)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select count(*)::integer
    from public.modak_group_members m
   where m.group_id = p_group_id;
$$;

comment on function public.modak_member_count(uuid) is
  '모닥의 멤버 수. 비로그인 둘러보기에서도 보여야 해서 definer 로 센다.';

grant execute on function public.modak_member_count(uuid) to anon, authenticated;

create function public.modak_my_role(p_group_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select m.role
    from public.modak_group_members m
   where m.group_id = p_group_id
     and m.user_id = (select auth.uid());
$$;

comment on function public.modak_my_role(uuid) is
  '이 모닥에서 내 역할(owner · member). 멤버가 아니거나 비로그인이면 null.';

grant execute on function public.modak_my_role(uuid) to anon, authenticated;

-- 모닥 쓰기 RPC 의 입구. 로그인 안 했으면 42501, modak_profiles 행이나 만 14세 확인이
-- 없으면 'profile_required'(M1 결정 4). 세션 사용자 id 를 돌려준다.
-- 내부 헬퍼라 클라이언트 실행 권한이 없다 — definer RPC 는 소유자 권한으로 부른다.
create function public.modak_require_ready()
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    raise exception 'authentication required' using errcode = '42501';
  end if;

  if not exists (
    select 1 from public.modak_profiles mp
     where mp.user_id = v_uid and mp.age_confirmed_at is not null
  ) then
    raise exception using errcode = 'P0001', message = 'profile_required';
  end if;

  return v_uid;
end;
$$;

comment on function public.modak_require_ready() is
  '내부: 로그인 · 모닥 프로필 · 14세 확인을 요구하고 uid 를 돌려준다. 클라이언트 실행 권한 없음.';

revoke execute on function public.modak_require_ready() from public, anon, authenticated;

-- 시스템 메시지 한 줄. sender_id 를 null 로 명시해 default auth.uid() 를 덮는다.
create function public.modak_post_system_message(p_group_id uuid, p_body text)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.modak_messages (group_id, sender_id, kind, body)
  values (p_group_id, null, 'system', left(p_body, 1000));
$$;

comment on function public.modak_post_system_message(uuid, text) is
  '내부: 모닥 채팅에 시스템 메시지를 남긴다. 클라이언트 실행 권한 없음.';

revoke execute on function public.modak_post_system_message(uuid, text) from public, anon, authenticated;

-- 대표사진 쓰기 정책용. 폴더 이름(문자열)이 내가 모닥지기인 모닥 id 인지.
-- uuid 로 캐스팅하지 않고 문자열로 비교한다 — 아무 폴더 이름에도 22P02 가 나지 않게.
create function public.modak_owns_group_folder(p_folder text, p_allow_closed boolean)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.modak_groups g
     where g.id::text = p_folder
       and g.owner_id = (select auth.uid())
       and (p_allow_closed or g.deleted_at is null)
  );
$$;

comment on function public.modak_owns_group_folder(text, boolean) is
  'Storage modak-group-covers 정책용. 폴더가 내가 모닥지기인 모닥 id 인지(닫힌 모닥 허용 여부 선택).';

revoke execute on function public.modak_owns_group_folder(text, boolean) from public, anon;
grant execute on function public.modak_owns_group_folder(text, boolean) to authenticated;

-- -----------------------------------------------------------------------------
-- 3. RLS
-- -----------------------------------------------------------------------------
alter table public.modak_interests       enable row level security;
alter table public.modak_profiles        enable row level security;
alter table public.modak_groups          enable row level security;
alter table public.modak_group_members   enable row level security;
alter table public.modak_group_bans      enable row level security;
alter table public.modak_messages        enable row level security;
alter table public.modak_events          enable row level security;
alter table public.modak_event_attendees enable row level security;
alter table public.modak_reports         enable row level security;

create policy "modak_interests_select_all"
  on public.modak_interests for select to anon, authenticated
  using (true);

-- 로그인한 사람끼리는 소개 · 동네 · 관심사가 보인다. 쓰기 정책 없음(RPC 만).
create policy "modak_profiles_select_authenticated"
  on public.modak_profiles for select to authenticated
  using (true);

-- 찾기에 나오는 모닥(살아 있고 모닥지기가 있는)은 누구나, 그 밖은 멤버만 본다.
-- M2 결정 8: 닫힌 모닥 · 모닥지기가 탈퇴한 모닥은 찾기에서 빠지고 멤버는 "내 모닥" 에서 본다.
create policy "modak_groups_select_visible"
  on public.modak_groups for select to anon, authenticated
  using (
    (deleted_at is null and owner_id is not null)
    or public.modak_is_member(id)
  );

create policy "modak_group_members_select_member"
  on public.modak_group_members for select to authenticated
  using (public.modak_is_member(group_id));

-- modak_group_bans: 정책 없음 = 클라이언트는 아무것도 못 한다.

create policy "modak_messages_select_member"
  on public.modak_messages for select to authenticated
  using (deleted_at is null and public.modak_is_member(group_id));

-- 보내기(M3 결정 3): 내 이름으로 · 글자 메시지만 · 멤버만 · 닫히지 않은 모닥에만.
-- sender_id · kind 는 GRANT 에 없어 default(auth.uid() · 'text')로만 들어오지만
-- 정책에도 적어 둔다 — GRANT 가 넓어져도 경계가 남는다.
-- modak_groups 는 다른 표라 42P17 이 아니다. 조회자 RLS 로 평가되며, 멤버는 닫힌
-- 모닥도 보므로 deleted_at 조건을 명시한다.
create policy "modak_messages_insert_member"
  on public.modak_messages for insert to authenticated
  with check (
    sender_id = (select auth.uid())
    and kind = 'text'
    and public.modak_is_member(group_id)
    and exists (
      select 1 from public.modak_groups g
       where g.id = modak_messages.group_id and g.deleted_at is null
    )
  );

create policy "modak_events_select_member"
  on public.modak_events for select to authenticated
  using (public.modak_is_member(group_id));

-- 참여자는 그 불 지피기가 보이는 사람(= 그 모닥 멤버)만 본다. modak_events 는 다른 표라
-- 42P17 이 아니고, 조회자 RLS(modak_events_select_member)가 그대로 걸린다.
create policy "modak_event_attendees_select_member"
  on public.modak_event_attendees for select to authenticated
  using (
    exists (select 1 from public.modak_events e where e.id = modak_event_attendees.event_id)
  );

create policy "modak_reports_insert_own"
  on public.modak_reports for insert to authenticated
  with check (reporter_id = (select auth.uid()));

create policy "modak_reports_select_own"
  on public.modak_reports for select to authenticated
  using (reporter_id = (select auth.uid()));

-- -----------------------------------------------------------------------------
-- 4. GRANT — 컬럼 단위, 최소한만
-- -----------------------------------------------------------------------------
-- Supabase 기본 권한으로 붙은 것까지 모두 회수하고 필요한 것만 다시 준다.
revoke all privileges on public.modak_interests       from anon, authenticated;
revoke all privileges on public.modak_profiles        from anon, authenticated;
revoke all privileges on public.modak_groups          from anon, authenticated;
revoke all privileges on public.modak_group_members   from anon, authenticated;
revoke all privileges on public.modak_group_bans      from anon, authenticated;
revoke all privileges on public.modak_messages        from anon, authenticated;
revoke all privileges on public.modak_events          from anon, authenticated;
revoke all privileges on public.modak_event_attendees from anon, authenticated;
revoke all privileges on public.modak_reports         from anon, authenticated;

grant select on public.modak_interests to anon, authenticated;
grant select on public.modak_profiles  to authenticated;

-- 기반 테이블 select 는 security_invoker 보기가 평가될 때 필요하다(pawlog §18 과 같은 이유).
-- 테이블 단위로 준다 — 메시지 삽입 정책의 exists 가 조회자 권한으로 deleted_at 을 읽는다.
grant select on public.modak_groups to anon, authenticated;

-- 멤버 표는 열 단위 — last_read_at(남의 읽음 시각)은 빼고 준다. 내 읽음 표시는 definer
-- RPC(modak_mark_read)가 쓰고, 보기(modak_members_with_profile)는 아래 열만 읽는다.
grant select (group_id, user_id, role, joined_at) on public.modak_group_members to authenticated;
grant select on public.modak_events          to authenticated;
grant select on public.modak_event_attendees to authenticated;

grant select                  on public.modak_messages to authenticated;
grant insert (group_id, body) on public.modak_messages to authenticated;

grant select                                            on public.modak_reports to authenticated;
grant insert (target_type, target_id, reason, detail)   on public.modak_reports to authenticated;

-- modak_group_bans 는 어떤 권한도 주지 않는다.

-- -----------------------------------------------------------------------------
-- 5. 신고 대상 검사 트리거(M5 결정 4)
-- -----------------------------------------------------------------------------
-- 대상이 실제로 있는지, 그리고 message · event 는 신고자가 그 모닥 멤버인지 본다
-- (보지도 못한 것을 신고하지 못하게). 자기 자신 · 내 메시지 신고는 거부.
-- security definer — 신고자가 못 보는 행(닫힌 모닥 등)도 확인해야 한다.
create function public.modak_enforce_report_target()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_group_id  uuid;
  v_sender_id uuid;
begin
  if new.target_type = 'group' then
    if not exists (select 1 from public.modak_groups g where g.id = new.target_id) then
      raise exception using errcode = 'P0001', message = 'not_found';
    end if;

  elsif new.target_type = 'user' then
    if new.target_id = new.reporter_id then
      raise exception using errcode = 'P0001', message = 'cannot_report_self';
    end if;
    if not exists (select 1 from public.profiles p where p.id = new.target_id) then
      raise exception using errcode = 'P0001', message = 'not_found';
    end if;

  elsif new.target_type = 'message' then
    select m.group_id, m.sender_id into v_group_id, v_sender_id
      from public.modak_messages m
     where m.id = new.target_id;
    if not found then
      raise exception using errcode = 'P0001', message = 'not_found';
    end if;
    if not exists (
      select 1 from public.modak_group_members gm
       where gm.group_id = v_group_id and gm.user_id = new.reporter_id
    ) then
      raise exception using errcode = 'P0001', message = 'not_member';
    end if;
    if v_sender_id = new.reporter_id then
      raise exception using errcode = 'P0001', message = 'cannot_report_self';
    end if;

  elsif new.target_type = 'event' then
    select e.group_id into v_group_id
      from public.modak_events e
     where e.id = new.target_id;
    if not found then
      raise exception using errcode = 'P0001', message = 'not_found';
    end if;
    if not exists (
      select 1 from public.modak_group_members gm
       where gm.group_id = v_group_id and gm.user_id = new.reporter_id
    ) then
      raise exception using errcode = 'P0001', message = 'not_member';
    end if;
  end if;

  return new;
end;
$$;

revoke execute on function public.modak_enforce_report_target() from public, anon, authenticated;

create trigger modak_reports_enforce_target
  before insert on public.modak_reports
  for each row execute function public.modak_enforce_report_target();

-- -----------------------------------------------------------------------------
-- 6. RPC — M1 내 정보
-- -----------------------------------------------------------------------------

-- 내 모닥 정보 저장(없으면 만든다). 관심사 slug 가 모두 modak_interests 에 있어야 한다.
-- p_age_confirmed = true 면 age_confirmed_at = coalesce(기존, now()), false 는 기존 값을 지우지 않는다.
-- 길이 · 개수는 테이블 CHECK(23514)가 막는다. modak_require_ready 를 부르지 않는다 — 이것이 입구다.
create function public.modak_upsert_profile(
  p_bio           text,
  p_region        text,
  p_interests     text[],
  p_age_confirmed boolean
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid       uuid := (select auth.uid());
  v_interests text[] := coalesce(p_interests, '{}');
begin
  if v_uid is null then
    raise exception 'authentication required' using errcode = '42501';
  end if;

  if exists (
    select 1 from unnest(v_interests) as s
     where s is null
        or not exists (select 1 from public.modak_interests i where i.slug = s)
  ) then
    raise exception using errcode = '22023', message = 'invalid_interest';
  end if;

  insert into public.modak_profiles as mp (user_id, bio, region, interests, age_confirmed_at)
  values (
    v_uid, p_bio, p_region, v_interests,
    case when p_age_confirmed then now() end
  )
  on conflict (user_id) do update
     set bio              = excluded.bio,
         region           = excluded.region,
         interests        = excluded.interests,
         age_confirmed_at = case when p_age_confirmed
                                 then coalesce(mp.age_confirmed_at, now())
                                 else mp.age_confirmed_at end;
end;
$$;

comment on function public.modak_upsert_profile(text, text, text[], boolean) is
  '내 모닥 정보(소개 · 동네 · 관심사 · 14세 확인)를 저장한다. 14세 확인은 한 번 하면 지워지지 않는다.';

revoke execute on function public.modak_upsert_profile(text, text, text[], boolean) from public, anon;
grant execute on function public.modak_upsert_profile(text, text, text[], boolean) to authenticated;

-- -----------------------------------------------------------------------------
-- 7. RPC — M2 모닥
-- -----------------------------------------------------------------------------

-- 모닥 만들기: 모닥 + owner 멤버 + 시스템 메시지. 모닥 id 를 돌려준다.
create function public.modak_create_group(
  p_name          text,
  p_description   text,
  p_interest_slug text,
  p_region        text,
  p_member_limit  integer default 30
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := public.modak_require_ready();
  v_id  uuid;
begin
  if not exists (select 1 from public.modak_interests i where i.slug = p_interest_slug) then
    raise exception using errcode = '22023', message = 'invalid_interest';
  end if;

  insert into public.modak_groups (owner_id, name, description, interest_slug, region, member_limit)
  values (v_uid, btrim(p_name), p_description, p_interest_slug, btrim(p_region),
          coalesce(p_member_limit, 30))
  returning id into v_id;

  insert into public.modak_group_members (group_id, user_id, role)
  values (v_id, v_uid, 'owner');

  perform public.modak_post_system_message(v_id, '모닥에 불이 붙었어요');

  return v_id;
end;
$$;

comment on function public.modak_create_group(text, text, text, text, integer) is
  '모닥을 만들고 나를 모닥지기로 넣는다. 모닥 id 를 돌려준다.';

revoke execute on function public.modak_create_group(text, text, text, text, integer) from public, anon;
grant execute on function public.modak_create_group(text, text, text, text, integer) to authenticated;

-- 모닥 고치기: 모닥지기만. 정원은 null 이 아니고 현재 인원 이상, 대표사진 경로는 null 또는
-- '{id}/<파일 이름>'. 대표사진은 넘긴 값으로 덮어쓴다 — 앱은 바꾸지 않을 때 지금 경로를 다시 보낸다.
create function public.modak_update_group(
  p_group_id      uuid,
  p_name          text,
  p_description   text,
  p_interest_slug text,
  p_region        text,
  p_member_limit  integer,
  p_cover_path    text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := public.modak_require_ready();
  v_group public.modak_groups%rowtype;
begin
  select * into v_group from public.modak_groups where id = p_group_id for no key update;
  if not found then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;
  if v_group.owner_id is distinct from v_uid then
    raise exception 'not allowed' using errcode = '42501';
  end if;
  if v_group.deleted_at is not null then
    raise exception using errcode = 'P0001', message = 'group_closed';
  end if;

  if not exists (select 1 from public.modak_interests i where i.slug = p_interest_slug) then
    raise exception using errcode = '22023', message = 'invalid_interest';
  end if;

  -- 대표사진 경로는 '{group_id}/<파일 이름>' 한 단계만. '..' 는 경로 탈출이라 따로 막는다.
  if p_cover_path is not null and (
       position('..' in p_cover_path) > 0
       or p_cover_path !~ ('^' || p_group_id::text || '/[A-Za-z0-9._-]+$')
     ) then
    raise exception using errcode = '22023', message = 'invalid_cover_path';
  end if;

  -- 정원 null 은 거부한다(not null 열 — 넘기면 23502 로 새는 대신 사유를 알린다).
  if p_member_limit is null then
    raise exception using errcode = '22023', message = 'invalid_member_limit';
  end if;

  if p_member_limit < public.modak_member_count(p_group_id) then
    raise exception using errcode = 'P0001', message = 'limit_below_members';
  end if;

  update public.modak_groups
     set name          = btrim(p_name),
         description   = p_description,
         interest_slug = p_interest_slug,
         region        = btrim(p_region),
         member_limit  = p_member_limit,
         cover_path    = p_cover_path
   where id = p_group_id;
end;
$$;

comment on function public.modak_update_group(uuid, text, text, text, text, integer, text) is
  '모닥 정보를 고친다(모닥지기만). 정원은 현재 인원 이상이어야 한다.';

revoke execute on function public.modak_update_group(uuid, text, text, text, text, integer, text) from public, anon;
grant execute on function public.modak_update_group(uuid, text, text, text, text, integer, text) to authenticated;

-- 모닥 닫기: 모닥지기만, deleted_at = now(). 이미 닫혔으면 아무것도 안 한다.
create function public.modak_close_group(p_group_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := public.modak_require_ready();
  v_group public.modak_groups%rowtype;
begin
  select * into v_group from public.modak_groups where id = p_group_id for no key update;
  if not found then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;
  if v_group.owner_id is distinct from v_uid then
    raise exception 'not allowed' using errcode = '42501';
  end if;

  update public.modak_groups
     set deleted_at = now()
   where id = p_group_id and deleted_at is null;
end;
$$;

comment on function public.modak_close_group(uuid) is
  '모닥을 닫는다(모닥지기만, 소프트 삭제). 멤버는 계속 읽을 수 있다.';

revoke execute on function public.modak_close_group(uuid) from public, anon;
grant execute on function public.modak_close_group(uuid) to authenticated;

-- 곁에 앉기(가입). 모닥 행을 for no key update 로 잠근 뒤 센다(M2 결정 6) — 동시 가입이
-- 정원을 넘지 못한다. 이미 멤버면 아무것도 안 한다.
-- 모닥 행 잠금은 모두 for no key update 다(가입 · 나가기 · 내보내기 · 고치기 · 닫기). 키를
-- 바꾸지 않으므로 메시지 · 멤버 · 불 지피기 insert 의 FK 검사(for key share)와 부딪치지
-- 않고, 서로끼리는 직렬화된다. 불 지피기 · 참여는 for share 로 닫기와 직렬화한다.
create function public.modak_join_group(p_group_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := public.modak_require_ready();
  v_group public.modak_groups%rowtype;
  v_nick  text;
begin
  select * into v_group from public.modak_groups where id = p_group_id for no key update;
  if not found then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;

  if exists (
    select 1 from public.modak_group_members m
     where m.group_id = p_group_id and m.user_id = v_uid
  ) then
    return;
  end if;

  if v_group.deleted_at is not null or v_group.owner_id is null then
    raise exception using errcode = 'P0001', message = 'group_closed';
  end if;
  if exists (
    select 1 from public.modak_group_bans b
     where b.group_id = p_group_id and b.user_id = v_uid
  ) then
    raise exception using errcode = 'P0001', message = 'banned';
  end if;
  if v_group.join_policy <> 'open' then
    raise exception using errcode = 'P0001', message = 'approval_required';
  end if;
  if public.modak_member_count(p_group_id) >= v_group.member_limit then
    raise exception using errcode = 'P0001', message = 'group_full';
  end if;

  insert into public.modak_group_members (group_id, user_id, role)
  values (p_group_id, v_uid, 'member');

  select nickname into v_nick from public.profiles where id = v_uid;
  perform public.modak_post_system_message(p_group_id, v_nick || '님이 곁에 앉았어요');
end;
$$;

comment on function public.modak_join_group(uuid) is
  '모닥에 가입한다(정원 안에서 바로). 닫힘 · 밴 · 정원 · 승인제는 P0001 오류.';

revoke execute on function public.modak_join_group(uuid) from public, anon;
grant execute on function public.modak_join_group(uuid) to authenticated;

-- 나가기. 모닥지기는 나갈 수 없다(닫기만). 그 모닥의 다가오는 불 참여도 함께 지운다
-- (M4 결정 7). 멤버가 아니면 아무것도 안 한다.
create function public.modak_leave_group(p_group_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid  uuid := public.modak_require_ready();
  v_role text;
  v_nick text;
begin
  -- 가입 · 내보내기와 같은 순서로 모닥 행을 먼저 잠근다(교착 방지 · 인원 계산 직렬화).
  perform 1 from public.modak_groups where id = p_group_id for no key update;

  select role into v_role
    from public.modak_group_members
   where group_id = p_group_id and user_id = v_uid;
  if not found then
    return;
  end if;
  if v_role = 'owner' then
    raise exception using errcode = 'P0001', message = 'owner_cannot_leave';
  end if;

  delete from public.modak_event_attendees a
   using public.modak_events e
   where a.event_id = e.id
     and e.group_id = p_group_id
     and e.starts_at > now()
     and a.user_id = v_uid;

  delete from public.modak_group_members
   where group_id = p_group_id and user_id = v_uid;

  select nickname into v_nick from public.profiles where id = v_uid;
  perform public.modak_post_system_message(p_group_id, v_nick || '님이 자리를 떠났어요');
end;
$$;

comment on function public.modak_leave_group(uuid) is
  '모닥에서 나간다. 모닥지기는 owner_cannot_leave. 다가오는 불 참여도 지운다.';

revoke execute on function public.modak_leave_group(uuid) from public, anon;
grant execute on function public.modak_leave_group(uuid) to authenticated;

-- 내보내기(강퇴). 모닥지기만, 자기 자신은 불가. 멤버 행을 지우고 밴에 남긴다 —
-- 이미 나간 사람도 밴할 수 있다(다시 못 들어오게). 다가오는 불 참여도 지운다.
-- 시스템 메시지는 내보냈다고 드러내지 않는다(M2 결정 9).
create function public.modak_kick_member(p_group_id uuid, p_user_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := public.modak_require_ready();
  v_group public.modak_groups%rowtype;
  v_nick  text;
  v_count integer;
begin
  select * into v_group from public.modak_groups where id = p_group_id for no key update;
  if not found then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;
  if v_group.owner_id is distinct from v_uid then
    raise exception 'not allowed' using errcode = '42501';
  end if;
  if p_user_id = v_uid then
    raise exception using errcode = 'P0001', message = 'cannot_kick_self';
  end if;
  if not exists (select 1 from public.profiles p where p.id = p_user_id) then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;

  delete from public.modak_event_attendees a
   using public.modak_events e
   where a.event_id = e.id
     and e.group_id = p_group_id
     and e.starts_at > now()
     and a.user_id = p_user_id;

  delete from public.modak_group_members
   where group_id = p_group_id and user_id = p_user_id;
  get diagnostics v_count = row_count;

  insert into public.modak_group_bans (group_id, user_id, banned_by)
  values (p_group_id, p_user_id, v_uid)
  on conflict (group_id, user_id) do nothing;

  if v_count > 0 then
    select nickname into v_nick from public.profiles where id = p_user_id;
    perform public.modak_post_system_message(p_group_id, v_nick || '님이 모닥을 떠났어요');
  end if;
end;
$$;

comment on function public.modak_kick_member(uuid, uuid) is
  '멤버를 내보내고 다시 못 들어오게 한다(모닥지기만, 자기 자신 불가).';

revoke execute on function public.modak_kick_member(uuid, uuid) from public, anon;
grant execute on function public.modak_kick_member(uuid, uuid) to authenticated;

-- -----------------------------------------------------------------------------
-- 8. RPC — M3 채팅
-- -----------------------------------------------------------------------------

-- 내 메시지 지우기(소프트 삭제). 바뀐 행이 있으면 true, 없거나 남의 것 · 시스템이면 false.
-- update 정책이 없어 invoker 로는 막힌다(schema.md §11) — definer, where 가 권한 경계다.
create function public.modak_delete_message(p_message_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid    uuid := public.modak_require_ready();
  affected integer;
begin
  update public.modak_messages
     set deleted_at = now()
   where id = p_message_id
     and sender_id = v_uid
     and kind = 'text'
     and deleted_at is null;

  get diagnostics affected = row_count;
  return affected > 0;
end;
$$;

comment on function public.modak_delete_message(uuid) is
  '내 메시지를 지운다(소프트 삭제). 바뀐 행이 있으면 true.';

revoke execute on function public.modak_delete_message(uuid) from public, anon;
grant execute on function public.modak_delete_message(uuid) to authenticated;

-- 읽음 표시: 내 멤버 행의 last_read_at = now(). 멤버가 아니면 아무것도 안 한다.
create function public.modak_mark_read(p_group_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := public.modak_require_ready();
begin
  update public.modak_group_members
     set last_read_at = now()
   where group_id = p_group_id and user_id = v_uid;
end;
$$;

comment on function public.modak_mark_read(uuid) is
  '이 모닥 채팅을 지금까지 읽었다고 표시한다.';

revoke execute on function public.modak_mark_read(uuid) from public, anon;
grant execute on function public.modak_mark_read(uuid) to authenticated;

-- -----------------------------------------------------------------------------
-- 9. RPC — M4 불 지피기
-- -----------------------------------------------------------------------------

-- 불 지피기: 멤버 누구나, 연 사람은 자동 참여, 채팅에 시스템 메시지. id 를 돌려준다.
-- "10분 이후" 같은 여유는 앱 정책(EventInputPolicy)이고 서버는 미래인지만 본다.
create function public.modak_create_event(
  p_group_id    uuid,
  p_title       text,
  p_description text,
  p_starts_at   timestamptz,
  p_place       text,
  p_capacity    integer
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := public.modak_require_ready();
  v_group public.modak_groups%rowtype;
  v_id    uuid;
  v_nick  text;
begin
  -- for share — 닫기(for no key update)와 직렬화해 닫히는 중인 모닥에 불이 붙지 않게.
  select * into v_group from public.modak_groups where id = p_group_id for share;
  if not found then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;
  if not exists (
    select 1 from public.modak_group_members m
     where m.group_id = p_group_id and m.user_id = v_uid
  ) then
    raise exception using errcode = 'P0001', message = 'not_member';
  end if;
  if v_group.deleted_at is not null then
    raise exception using errcode = 'P0001', message = 'group_closed';
  end if;
  if p_starts_at is null or p_starts_at <= now() then
    raise exception using errcode = 'P0001', message = 'starts_in_past';
  end if;

  insert into public.modak_events (group_id, host_id, title, description, starts_at, place, capacity)
  values (p_group_id, v_uid, btrim(p_title), p_description, p_starts_at, btrim(p_place), p_capacity)
  returning id into v_id;

  insert into public.modak_event_attendees (event_id, user_id) values (v_id, v_uid);

  select nickname into v_nick from public.profiles where id = v_uid;
  perform public.modak_post_system_message(
    p_group_id, v_nick || '님이 불을 지폈어요: ' || btrim(p_title));

  return v_id;
end;
$$;

comment on function public.modak_create_event(uuid, text, text, timestamptz, text, integer) is
  '모닥 안에 불 지피기(일정)를 연다(멤버만). 연 사람은 자동 참여. id 를 돌려준다.';

revoke execute on function public.modak_create_event(uuid, text, text, timestamptz, text, integer) from public, anon;
grant execute on function public.modak_create_event(uuid, text, text, timestamptz, text, integer) to authenticated;

-- 참여. 불 지피기 행을 for update 로 잠근 뒤 센다(M4 결정 3). 이미 참여 중이면 아무것도 안 한다.
create function public.modak_attend_event(p_event_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := public.modak_require_ready();
  v_event public.modak_events%rowtype;
  v_count integer;
  v_closed_at timestamptz;
begin
  select * into v_event from public.modak_events where id = p_event_id for update;
  if not found then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;
  if not exists (
    select 1 from public.modak_group_members m
     where m.group_id = v_event.group_id and m.user_id = v_uid
  ) then
    raise exception using errcode = 'P0001', message = 'not_member';
  end if;
  if exists (
    select 1 from public.modak_event_attendees a
     where a.event_id = p_event_id and a.user_id = v_uid
  ) then
    return;
  end if;
  if v_event.canceled_at is not null then
    raise exception using errcode = 'P0001', message = 'event_canceled';
  end if;
  if v_event.starts_at <= now() then
    raise exception using errcode = 'P0001', message = 'event_started';
  end if;
  -- for share — 닫기(for no key update)와 직렬화한다. 잠금 순서는 불 지피기 → 모닥.
  -- where 에 deleted_at 을 넣으면 스냅숏에서 안 닫힌 행은 잠그지 않으므로 먼저 잠그고 본다.
  select g.deleted_at into v_closed_at from public.modak_groups g
   where g.id = v_event.group_id
     for share;
  if v_closed_at is not null then
    raise exception using errcode = 'P0001', message = 'group_closed';
  end if;

  if v_event.capacity is not null then
    select count(*) into v_count from public.modak_event_attendees a where a.event_id = p_event_id;
    if v_count >= v_event.capacity then
      raise exception using errcode = 'P0001', message = 'event_full';
    end if;
  end if;

  insert into public.modak_event_attendees (event_id, user_id) values (p_event_id, v_uid);
end;
$$;

comment on function public.modak_attend_event(uuid) is
  '불 지피기에 참여한다(멤버만). 정원 · 시작 · 취소는 P0001 오류.';

revoke execute on function public.modak_attend_event(uuid) from public, anon;
grant execute on function public.modak_attend_event(uuid) to authenticated;

-- 참여 취소. 이미 시작한 불은 취소할 수 없다(M4 결정 4). 참여 중이 아니면 아무것도 안 한다.
-- 연 사람도 참여를 취소할 수 있다(연 사람 자리는 host_id 로 남는다).
create function public.modak_leave_event(p_event_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := public.modak_require_ready();
  v_event public.modak_events%rowtype;
begin
  select * into v_event from public.modak_events where id = p_event_id for update;
  if not found then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;
  if not exists (
    select 1 from public.modak_event_attendees a
     where a.event_id = p_event_id and a.user_id = v_uid
  ) then
    return;
  end if;
  if v_event.starts_at <= now() then
    raise exception using errcode = 'P0001', message = 'event_started';
  end if;

  delete from public.modak_event_attendees
   where event_id = p_event_id and user_id = v_uid;
end;
$$;

comment on function public.modak_leave_event(uuid) is
  '불 지피기 참여를 취소한다. 이미 시작한 불은 event_started.';

revoke execute on function public.modak_leave_event(uuid) from public, anon;
grant execute on function public.modak_leave_event(uuid) to authenticated;

-- 불 끄기(취소). 연 사람 또는 모닥지기만(M4 결정 5). 이미 꺼졌으면 아무것도 안 한다.
-- 시작한 불은 끌 수 없다(event_started) — 지난 일정의 기록을 바꾸지 않는다.
create function public.modak_cancel_event(p_event_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := public.modak_require_ready();
  v_event public.modak_events%rowtype;
  v_owner uuid;
begin
  select * into v_event from public.modak_events where id = p_event_id for update;
  if not found then
    raise exception using errcode = 'P0001', message = 'not_found';
  end if;

  select owner_id into v_owner from public.modak_groups where id = v_event.group_id;
  if v_event.host_id is distinct from v_uid and v_owner is distinct from v_uid then
    raise exception 'not allowed' using errcode = '42501';
  end if;
  if v_event.canceled_at is not null then
    return;
  end if;
  if v_event.starts_at <= now() then
    raise exception using errcode = 'P0001', message = 'event_started';
  end if;

  update public.modak_events set canceled_at = now() where id = p_event_id;

  perform public.modak_post_system_message(v_event.group_id, '불이 꺼졌어요: ' || v_event.title);
end;
$$;

comment on function public.modak_cancel_event(uuid) is
  '불 지피기를 끈다(연 사람 또는 모닥지기). 목록에는 꺼진 불로 남는다.';

revoke execute on function public.modak_cancel_event(uuid) from public, anon;
grant execute on function public.modak_cancel_event(uuid) to authenticated;

-- -----------------------------------------------------------------------------
-- 10. 보기 — 모두 security_invoker = on
--
-- 조회자의 권한으로 기반 테이블 RLS 가 평가되어 비멤버 · 닫힌 모닥 · 지운 메시지가
-- 저절로 빠진다. 보기는 기반 테이블 GRANT 를 물려받지 않으므로 각각 GRANT 한다.
-- -----------------------------------------------------------------------------

-- 모닥 목록 · 상세. 찾기 필터(관심사 · 동네 · 이름)와 커서는 앱이 PostgREST 로 건다.
-- 멤버 수 · 내 역할은 anon 도 봐야 해서 definer 헬퍼로 센다(§2).
create view public.modak_groups_with_stats
with (security_invoker = on) as
select
  g.id,
  g.owner_id,
  g.name,
  g.description,
  g.interest_slug,
  g.region,
  g.cover_path,
  g.member_limit,
  g.join_policy,
  g.created_at,
  g.updated_at,
  g.deleted_at,
  i.label                              as interest_label,
  pr.nickname                          as owner_nickname,
  public.modak_member_count(g.id)      as member_count,
  public.modak_is_member(g.id)         as is_member,
  public.modak_my_role(g.id)           as my_role
from public.modak_groups g
join public.modak_interests i on i.slug = g.interest_slug
left join public.profiles pr on pr.id = g.owner_id;

comment on view public.modak_groups_with_stats is
  '모닥 목록 · 상세. 관심사 이름 · 모닥지기 닉네임 · 멤버 수 · 내가 멤버인지 · 내 역할. security_invoker=on.';

grant select on public.modak_groups_with_stats to anon, authenticated;

-- 멤버 목록. 비멤버는 RLS 로 0행. blocked_by_me 는 내가 건 차단(blocks_select_own 이 보여주는 것).
create view public.modak_members_with_profile
with (security_invoker = on) as
select
  m.group_id,
  m.user_id,
  m.role,
  m.joined_at,
  pr.nickname,
  pr.avatar_url,
  exists (
    select 1 from public.blocks b
     where b.blocker_id = (select auth.uid()) and b.blocked_id = m.user_id
  ) as blocked_by_me
from public.modak_group_members m
join public.profiles pr on pr.id = m.user_id;

comment on view public.modak_members_with_profile is
  '모닥 멤버 목록 + 닉네임 · 아바타 · 내가 차단했는지. 같은 모닥 멤버만 본다. security_invoker=on.';

grant select on public.modak_members_with_profile to authenticated;

-- 채팅 메시지. 지운 메시지는 RLS 가, 차단 관계(양방향)인 사람의 메시지는 여기서 뺀다.
-- 시스템 메시지는 sender_id 가 null 이라 is_blocked_with(null) = false 로 통과한다.
create view public.modak_messages_visible
with (security_invoker = on) as
select
  m.id,
  m.group_id,
  m.sender_id,
  m.kind,
  m.body,
  m.created_at,
  pr.nickname   as sender_nickname,
  pr.avatar_url as sender_avatar_url
from public.modak_messages m
left join public.profiles pr on pr.id = m.sender_id
where not public.is_blocked_with(m.sender_id);

comment on view public.modak_messages_visible is
  '모닥 채팅 메시지 + 보낸 이 닉네임 · 아바타. 차단 관계인 사람의 메시지는 빠진다. security_invoker=on.';

grant select on public.modak_messages_visible to authenticated;

-- 불 지피기 목록. 비멤버는 RLS 로 0행.
create view public.modak_events_with_stats
with (security_invoker = on) as
select
  e.id,
  e.group_id,
  e.host_id,
  e.title,
  e.description,
  e.starts_at,
  e.place,
  e.capacity,
  e.created_at,
  e.canceled_at,
  pr.nickname as host_nickname,
  (select count(*) from public.modak_event_attendees a where a.event_id = e.id) as attendee_count,
  exists (
    select 1 from public.modak_event_attendees a
     where a.event_id = e.id and a.user_id = (select auth.uid())
  ) as attending_by_me
from public.modak_events e
left join public.profiles pr on pr.id = e.host_id;

comment on view public.modak_events_with_stats is
  '불 지피기 + 연 사람 닉네임 · 참여 수 · 내가 참여했는지. 같은 모닥 멤버만 본다. security_invoker=on.';

grant select on public.modak_events_with_stats to authenticated;

-- -----------------------------------------------------------------------------
-- 11. Storage — 모닥 대표사진(overview §6)
-- -----------------------------------------------------------------------------
-- 공개 버킷(목록이 서명 URL 갱신 없이 그린다). 300KB · webp/jpeg 제한은 앱 압축을
-- 우회한 업로드를 막는 이중 장치다. 경로는 '{group_id}/cover.webp'.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('modak-group-covers', 'modak-group-covers', true, 307200, array['image/webp', 'image/jpeg'])
on conflict (id) do nothing;

-- 조회 정책. 공개 URL 읽기는 RLS 를 타지 않지만, 업로드(insert ... returning)와
-- 덮어쓰기(x-upsert)가 새 행을 조회 정책으로 다시 확인하므로 없으면 쓰기가 막힌다.
-- 공개 버킷이라 새는 것은 없다(post-images 와 같은 모양).
create policy "modak_group_covers_select_public"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'modak-group-covers');

-- 쓰기는 첫 폴더가 내가 모닥지기인(닫히지 않은) 모닥 id 일 때만.
create policy "modak_group_covers_insert_owner"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'modak-group-covers'
    and public.modak_owns_group_folder((storage.foldername(name))[1], false)
  );

create policy "modak_group_covers_update_owner"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'modak-group-covers'
    and public.modak_owns_group_folder((storage.foldername(name))[1], false)
  )
  with check (
    bucket_id = 'modak-group-covers'
    and public.modak_owns_group_folder((storage.foldername(name))[1], false)
  );

-- 지우기는 닫힌 모닥도 허용한다 — 닫을 때 이전 파일을 지운다(고아 파일 방지).
create policy "modak_group_covers_delete_owner"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'modak-group-covers'
    and public.modak_owns_group_folder((storage.foldername(name))[1], true)
  );

-- -----------------------------------------------------------------------------
-- 12. 실시간 — Postgres Changes
-- -----------------------------------------------------------------------------
-- 이 한 줄이 빠지면 구독이 조용히 아무것도 받지 않는다. 앱은 insert 이벤트의 id 로
-- modak_messages_visible 에서 한 행을 다시 읽는다(닉네임 · 차단 필터를 보기에 맡김).
alter publication supabase_realtime add table public.modak_messages;

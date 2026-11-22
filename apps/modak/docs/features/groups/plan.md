# M2 groups(모닥) — 계획

> [모닥 허브](../../README.md) · [기획서 §3](../../overview.md#3-v1-범위) · [트레이더 스키마](../../../../trader/docs/schema.md)

> 상태: 착수 2026-11-22(1단계 — 기능만) · 진행 상태의 단일 기준은 [진행 현황](../../status.md)

## 결정

| # | 결정 | 근거 |
|---|---|---|
| 1 | 모닥 = 이름(2~30) · 소개(≤500) · 관심사 1개 · 동네(≤30 글자) · 정원(3~100, 기본 30) · 대표사진 경로(선택) | 작게 시작 |
| 2 | 가입은 정원 안에서 **바로**(`join_policy='open'`). `'approval'` 은 check 에만 두고 v1 RPC 는 거부 | 승인 흐름은 v2 |
| 3 | 역할은 `owner`(모닥지기 1명) · `member`. **모닥지기는 나갈 수 없고 닫기만** 한다. 넘기기는 v2 | 모닥지기 없는 모닥을 만들지 않는다 |
| 4 | 나가기는 멤버 행 삭제. 메시지의 `sender_id` 는 profiles 를 가리켜 이름이 남는다 | 트레이더 채팅의 `left_at` 보다 단순. 다시 들어오면 새 행 |
| 5 | 내보내기(강퇴) = 멤버 행 삭제 + `modak_group_bans` 에 기록. 밴은 다시 가입 거부 | 안전 |
| 6 | 정원 · 중복 가입은 `modak_join_group` 이 모닥 행을 `for update` 로 잠근 뒤 센다 | 동시 가입 경쟁 |
| 7 | 찾기: 관심사(정확히) · 동네(`ilike '%…%'`) · 이름(`ilike`) 필터, 최신순 커서(`created_at desc, id desc`) 20개. **로그인 없이 둘러보기 가능**(anon select) | pawlog 결정 6 과 같은 방향 |
| 8 | 닫힌 모닥(`deleted_at`)과 모닥지기가 탈퇴한 모닥(`owner_id is null`)은 찾기에서 빠진다. 단, 멤버는 "내 모닥"에서 계속 본다(닫힌 모닥은 읽기 전용 표시) | |
| 9 | 시스템 메시지: 만들기 "모닥에 불이 붙었어요", 가입 "{닉네임}님이 곁에 앉았어요", 나가기 "{닉네임}님이 자리를 떠났어요", 내보내기 "{닉네임}님이 모닥을 떠났어요"(내보냈다고 드러내지 않는다) | |

## 스키마 · RPC

```sql
modak_groups(id uuid pk, owner_id uuid references profiles on delete set null, name text, description text,
  interest_slug text not null references modak_interests, region text not null, cover_path text,
  member_limit int not null default 30 check (between 3 and 100),
  join_policy text not null default 'open' check (in ('open','approval')),
  created_at, updated_at, deleted_at)
  -- 인덱스: (created_at desc, id desc) where deleted_at is null and owner_id is not null
  --        (interest_slug, created_at desc, id desc) 같은 조건
modak_group_members(group_id references modak_groups on delete cascade, user_id references profiles on delete cascade,
  role text check (in ('owner','member')), joined_at, last_read_at, pk(group_id, user_id))
  -- 모닥마다 owner 는 하나: unique index (group_id) where role = 'owner'
modak_group_bans(group_id, user_id, banned_by, created_at, pk(group_id, user_id))
```

- 헬퍼 `modak_is_member(p_group_id uuid) returns boolean` — security definer · stable. 정책 안에서 멤버 판정(42P17 회피, 트레이더 `is_chat_participant` 와 같은 이유)
- RLS: `modak_groups` select anon · authenticated `deleted_at is null or modak_is_member(id)`. `modak_group_members` select authenticated `modak_is_member(group_id)`. `modak_group_bans` 는 select 도 없음. 쓰기 정책 없음(RPC 만)
- RPC(모두 definer, 모두 `modak_require_ready()` 먼저):
  - `modak_create_group(p_name, p_description, p_interest_slug, p_region, p_member_limit default 30) returns uuid` — 모닥 + owner 멤버 + 시스템 메시지
  - `modak_update_group(p_group_id, p_name, p_description, p_interest_slug, p_region, p_member_limit, p_cover_path) returns void` — 모닥지기만, 정원은 현재 인원 이상(`P0001 'limit_below_members'`), cover_path 는 null 또는 `'{group_id}/'` 로 시작
  - `modak_close_group(p_group_id) returns void` — 모닥지기만, `deleted_at = now()`
  - `modak_join_group(p_group_id) returns void` — 이미 멤버면 아무것도 안 함. 닫힘(`'group_closed'`) · 밴(`'banned'`) · 정원(`'group_full'`) · 승인제(`'approval_required'`)
  - `modak_leave_group(p_group_id) returns void` — 모닥지기면 `'owner_cannot_leave'`
  - `modak_kick_member(p_group_id, p_user_id) returns void` — 모닥지기만, 자기 자신 불가
- 오류는 `raise exception using errcode = 'P0001', message = '<code>'` 로 통일 — 앱이 message 로 분기한다
- 보기 `modak_groups_with_stats`(security_invoker): 모닥 열 + `interest_label` · `owner_nickname` · `member_count` · `is_member`(`auth.uid()` 기준, anon 은 false) · `my_role`
- 보기 `modak_members_with_profile`(security_invoker): `group_id, user_id, role, joined_at, nickname, avatar_url, blocked_by_me`
- Storage `modak-group-covers`: 공개, 300KB, `image/webp` · `image/jpeg`. insert · update · delete 는 `(storage.foldername(name))[1]` 이 내가 모닥지기인 모닥 id 일 때만

## 도메인 (Dart)

- `Group { id, name, description?, interestSlug, interestLabel, region, coverUrl?, memberLimit, memberCount, isMember, myRole?, ownerNickname?, isClosed, createdAt }`
- `GroupMember { userId, nickname, avatarUrl?, role, joinedAt, blockedByMe }`
- `GroupSearchQuery { interestSlug?, region?, keyword? }` · 커서 `GroupCursor(createdAt, id)`
- `GroupRepository`: `search(query, {cursor, limit=20})` → `Page<Group>`, `myGroups()`, `fetch(id)`, `create(...)` → id, `update(...)`, `close(id)`, `join(id)`, `leave(id)`, `kick(groupId, userId)`, `members(groupId)`
- 실패: `GroupFull` · `GroupClosed` · `Banned` · `OwnerCannotLeave` · `LimitBelowMembers` · `NotAllowed`(42501) · `ProfileRequired`
- 이름 · 소개 · 동네 · 정원 검증 정책(`GroupInputPolicy`)은 domain 에 두어 서버 check 와 같은 규칙을 앱이 먼저 확인한다

## 구현하며 바뀐 것 (2026-11-22, 마이그레이션 `20261122014618_modak_core`)

- 둘러보기 정책은 `(deleted_at is null and owner_id is not null) or modak_is_member(id)` — 결정 8 을 DB 가 강제한다
- 오류 코드 추가: `not_found`(없는 모닥) · `cannot_kick_self` · `22023 invalid_cover_path`. 모닥지기 권한이 없으면(고치기 · 닫기 · 내보내기) `42501`
- 보기용 definer 헬퍼 `modak_member_count` · `modak_my_role`(anon · 비멤버는 멤버 표를 못 읽으므로), Storage 정책용 `modak_owns_group_folder`
- 시스템 메시지는 내부 헬퍼 `modak_post_system_message` 가 `sender_id` null 로 남긴다. 내보내기는 이미 나간 사람도 밴할 수 있고, 시스템 메시지는 실제 멤버였을 때만
- 대표사진 버킷에 공개 select 정책을 더했다(없으면 `insert … returning` 이 RLS 로 막힌다)

## 3단계 — 대표사진 (2026-11-22)

- `GroupRepository.uploadCover(groupId, image)` → 경로 `{group_id}/{시각-임의}.{webp|jpg}`(서버 검사 `^{group_id}/[A-Za-z0-9._-]+$` 를 지난다), `removeCover(path)`(best-effort)
- `GroupUseCase.create(draft, {cover})` → `CreatedGroup { groupId, coverFailure? }` — 만들기 → 올리기 → `update(coverPath)`. 사진 단계만 실패하면 모닥은 남긴다
- `GroupUseCase.update(id, draft, {coverPath, cover: CoverChange})` — keep(그대로) · remove(null 로 저장 뒤 이전 파일 지우기) ·
  replace(올리기 → 저장 → 이전 파일 지우기, 저장 실패면 새 파일 지우기). 올리기 실패는 `groupCoverUploadFailed`
- 줄이기: 짧은 변 1080px · 290KB(버킷 300KB 한도 아래), Android WebP · 그 밖 JPEG. 못 맞추면 `imagePrepareFailed`
- 화면: 만들기 · 고치기 맨 위 미리보기 + 고르기/바꾸기 · 지우기. 목록 · 상세는 `GroupThumb` 가 `coverUrl` 을 그린다
- 아직: 모닥 끄기 때 대표사진 파일 지우기(정책은 닫힌 모닥 지우기를 허용하지만 앱이 부르지 않는다)

## 완료 조건(1단계)

- [ ] 마이그레이션 · schema.md §19 · RLS 스크립트(비멤버는 멤버 목록 0행, 정원 초과 거부, 밴 재가입 거부, 모닥지기 나가기 거부, 남의 모닥 고치기 거부, anon 둘러보기 가능)
- [ ] 저장소 · 커서 · 입력 정책 · 오류 변환 단위 테스트

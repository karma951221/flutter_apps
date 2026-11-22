# M3 chat(모닥 채팅) — 계획

> [모닥 허브](../../README.md) · [기획서 §3](../../overview.md#3-v1-범위) · [트레이더 스키마](../../../../trader/docs/schema.md)

> 상태: 착수 2026-11-22(1단계 — 기능만) · 진행 상태의 단일 기준은 [진행 현황](../../status.md)

## 결정

| # | 결정 | 근거 |
|---|---|---|
| 1 | 모닥마다 채팅 하나(방을 따로 만들지 않는다 — `group_id` 가 곧 방) | 단순 |
| 2 | 글자만 1~1000자, 사진 없음 | 기획서 §6 |
| 3 | 보내기는 RLS 아래 직접 insert(`sender_id = auth.uid()` · 멤버 · `kind='text'` · 모닥이 닫히지 않음). 시스템 메시지는 RPC 만 만든다 | 트레이더 채팅과 같은 모양 |
| 4 | 실시간은 Postgres Changes(`modak_messages` 를 `supabase_realtime` publication 에). 앱은 insert 이벤트의 id 로 보기에서 한 행을 다시 읽는다(닉네임 · 차단 필터를 보기에 맡김) | 이벤트 payload 에는 조인 열이 없다 |
| 5 | 이전 대화는 커서(`created_at desc, id desc`) 30개씩 | 아키텍처 §3-1 |
| 6 | 차단한 사람의 메시지는 보기에서 빠진다(`is_blocked_with(sender_id)`) | 트레이더 `blocks` 재사용 |
| 7 | 내 메시지 지우기: `modak_delete_message(id)` RPC 로 소프트 삭제, 보기에서 빠진다 | |
| 8 | 읽음: `modak_mark_read(group_id)` 가 내 멤버 행 `last_read_at = now()`. 안 읽은 수는 2단계 | |

## 스키마

```sql
modak_messages(id uuid pk, group_id references modak_groups on delete cascade,
  sender_id uuid references profiles on delete set null, kind text check (in ('text','system')),
  body text check (char_length(btrim(body)) between 1 and 1000), created_at, deleted_at)
  -- 인덱스 (group_id, created_at desc, id desc) where deleted_at is null
```

- RLS: select authenticated `modak_is_member(group_id) and deleted_at is null`. insert authenticated(결정 3). update · delete 정책 없음
- GRANT: insert `(group_id, body)` 만 — `sender_id` 는 default `auth.uid()`, `kind` 는 default `'text'`
- 보기 `modak_messages_visible`(security_invoker): `id, group_id, sender_id, kind, body, created_at, sender_nickname, sender_avatar_url` — 차단 제외
- publication: `alter publication supabase_realtime add table public.modak_messages`

## 도메인 (Dart)

- `ChatMessage { id, groupId, senderId?, kind(text|system), body, createdAt, senderNickname?, senderAvatarUrl?, isMine }`
- `ChatRepository`: `history(groupId, {cursor, limit=30})` → `Page<ChatMessage>`, `send(groupId, body)`, `delete(messageId)`, `markRead(groupId)`, `watch(groupId)` → `Stream<ChatMessage>`(새 메시지)
- 입력 정책 `MessagePolicy`(앞뒤 공백 제거 후 1~1000자)

## 구현하며 바뀐 것 (2026-11-22)

- `modak_delete_message` · `modak_mark_read` 도 `modak_require_ready()` 를 거친다
- CHECK `kind = 'text' or sender_id is null` — 시스템 메시지는 보낸 이가 없다. text 의 sender 는 탈퇴하면 null 이 될 수 있어 필수로 두지 않았다
- 실시간 채널 이름은 구독마다 고유하게 붙인다(같은 모닥을 두 곳에서 구독하면 같은 topic 끼리 서로 끊는다 — realtime_client 2.7.3)
- **2단계 숙제**: 지우기는 UPDATE(소프트 삭제)인데 구독은 INSERT 만 받고, 지운 행은 RLS 로 가려져 이벤트도 오지 않는다. 다른 사람 화면에는 다시 읽을 때까지 남는다 — 채팅 화면이 다시 들어올 때 · 당겨서 새로고침 때 목록을 다시 맞추는 것으로 v1 은 충분하다고 본다

## 3단계 (2026-11-22)

- 상단 바 제목은 모닥 이름 — `ChatCubit` 이 모닥을 읽을 때(꺼졌는지 보던 읽기) `ChatState.groupName` 에 담는다. 읽기 전 · 실패면 "채팅"

## 완료 조건(1단계)

- [ ] 마이그레이션 · schema.md · RLS 스크립트(비멤버 읽기 0행 · 쓰기 거부, 남 이름으로 보내기 거부, system 직접 insert 거부, 차단한 사람 메시지 숨김)
- [ ] 저장소(실시간 구독은 gateway 뒤로 숨겨 모의) 단위 테스트

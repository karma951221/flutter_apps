# M4 events(불 지피기) — 계획

> [모닥 허브](../../README.md) · [기획서 §3](../../overview.md#3-v1-범위) · [트레이더 스키마](../../../../trader/docs/schema.md)

> 상태: 착수 2026-11-22(1단계 — 기능만) · 진행 상태의 단일 기준은 [진행 현황](../../status.md)

## 결정

| # | 결정 | 근거 |
|---|---|---|
| 1 | 불 지피기 = 모닥 안 일정. 제목(2~40) · 설명(≤500) · 때(미래) · 곳(1~60 글자) · 정원(선택, 2~100) | 동호회형 + 번개(기획서 확정 2) |
| 2 | 모닥 멤버 누구나 연다. 연 사람은 자동 참여 | 모닥지기만 열게 하면 모임이 조용해진다 |
| 3 | 참여 · 취소는 RPC. 정원은 불 지피기 행을 `for update` 로 잠근 뒤 센다 | 동시 참여 경쟁 |
| 4 | 이미 시작한 불(`starts_at <= now()`)엔 참여 · 취소 불가(`'event_started'`) | |
| 5 | 불 끄기(취소)는 연 사람 또는 모닥지기, `canceled_at`. 목록에서 "꺼진 불"로 남긴다 | 참여자가 사라진 이유를 안다 |
| 6 | 만들기 · 취소는 채팅에 시스템 메시지: "{닉네임}님이 불을 지폈어요: {제목}", "불이 꺼졌어요: {제목}" | 채팅이 일정의 알림 역할 |
| 7 | 멤버를 나가거나 내보내지면 그 모닥의 **다가오는** 불 참여도 지운다 | 유령 참여자 방지 |

## 스키마 · RPC

```sql
modak_events(id uuid pk, group_id references modak_groups on delete cascade,
  host_id uuid references profiles on delete set null, title text, description text,
  starts_at timestamptz not null, place text not null, capacity int check (capacity is null or between 2 and 100),
  created_at, canceled_at)
  -- 인덱스 (group_id, starts_at)
modak_event_attendees(event_id references modak_events on delete cascade, user_id references profiles on delete cascade,
  joined_at, pk(event_id, user_id))
```

- RLS: 둘 다 select authenticated 그 모닥 멤버만. 쓰기 정책 없음
- RPC(definer, `modak_require_ready()`): `modak_create_event(p_group_id, p_title, p_description, p_starts_at, p_place, p_capacity) returns uuid` · `modak_attend_event(p_event_id)` · `modak_leave_event(p_event_id)` · `modak_cancel_event(p_event_id)`. 오류 코드: `'not_member'` · `'event_full'` · `'event_started'` · `'event_canceled'` · `'starts_in_past'`
- 보기 `modak_events_with_stats`(security_invoker): 불 지피기 열 + `host_nickname` · `attendee_count` · `attending_by_me`
- 결정 7 은 `modak_leave_group` · `modak_kick_member` 안에서 함께 지운다

## 도메인 (Dart)

- `ModakEvent { id, groupId, title, description?, startsAt, place, capacity?, attendeeCount, attendingByMe, hostId?, hostNickname?, isCanceled }`(+ 계산 `isFull`, `hasStarted(now)`)
- `EventRepository`: `upcoming(groupId)`(시작 전 · 취소 포함, 가까운 순), `past(groupId, {cursor})`, `create(...)` → id, `attend(id)`, `leave(id)`, `cancel(id)`, `attendees(id)`
- 실패: `EventFull` · `EventStarted` · `EventCanceled` · `StartsInPast` · `NotMember`
- 입력 정책 `EventInputPolicy`(시각은 지금으로부터 10분 이후, `Clock` 주입)

## 구현하며 바뀐 것 (2026-11-22)

- 시작한 불은 끌 수도 없다(`event_started`). 꺼진 불의 참여 취소는 허용, 연 사람도 자기 불 참여를 취소할 수 있다
- 닫힌 모닥에서 불 지피기 만들기 · 참여는 `group_closed`, 없는 불은 `not_found`, 남의 불 끄기는 `42501`

## 3단계 (2026-11-22)

- 불 상세의 주 버튼: 시작했으면 없음 → 참여 중이면 "참여 취소"(꺼진 불이어도) → 꺼진 불이면 없음 → 정원이 찼으면 비활성 → "참여하기"

## 완료 조건(1단계)

- [ ] 마이그레이션 · schema.md · RLS 스크립트(비멤버 열람 · 참여 거부, 정원 초과 거부, 시작한 불 참여 거부, 남의 불 끄기 거부, 모닥지기는 끌 수 있음, 나가면 다가오는 참여 삭제)
- [ ] 저장소 · 입력 정책 · 오류 변환 단위 테스트

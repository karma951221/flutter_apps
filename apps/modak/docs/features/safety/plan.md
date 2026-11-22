# M5 safety(신고 · 차단 · 내보내기) — 계획

> [모닥 허브](../../README.md) · [기획서 §7](../../overview.md#7-안전) · [트레이더 스키마](../../../../trader/docs/schema.md)

> 상태: 착수 2026-11-22(1단계 — 기능만) · 진행 상태의 단일 기준은 [진행 현황](../../status.md)

## 결정

| # | 결정 | 근거 |
|---|---|---|
| 1 | 신고는 모닥 전용 표 `modak_reports`(대상 `group` · `message` · `user` · `event`). 트레이더 `reports` 의 대상 검사 트리거를 넓히지 않는다 | 트레이더 표 · 트리거를 건드리지 않는다 |
| 2 | 사유: `spam` · `harassment` · `sexual` · `scam` · `minor` · `other`, 상세 ≤500(`other` 면 1자 이상 필수) | |
| 3 | 같은 사람이 같은 대상을 두 번 신고하면 무시(unique, 앱은 성공으로 본다) | 트레이더 신고와 같은 체감 |
| 4 | 신고는 RLS 아래 직접 insert, select 는 본인 것만. 대상이 실제로 있는지는 트리거가 확인(`modak_enforce_report_target`) — message · event 는 신고자가 그 모닥 멤버여야 한다 | 보지도 못한 것을 신고하지 못하게 |
| 5 | 차단은 트레이더와 같은 `blocks` · `is_blocked_with` 를 그대로 쓴다(계정 단위). 모닥 앱은 `blocks` insert/delete 를 그대로 호출 | 같은 계정이니 같은 차단 |
| 6 | 내보내기는 [M2 결정 5](../groups/plan.md) | |

## 스키마

```sql
modak_reports(id uuid pk, reporter_id uuid not null default auth.uid() references profiles on delete cascade,
  target_type text check (in ('group','message','user','event')), target_id uuid not null,
  reason text check (in ('spam','harassment','sexual','scam','minor','other')), detail text,
  created_at, unique (reporter_id, target_type, target_id))
```

- RLS: insert authenticated `reporter_id = auth.uid()`, select authenticated 본인 것만. GRANT insert `(target_type, target_id, reason, detail)`
- 자기 자신(user) · 내 메시지 신고는 트리거가 거부(`'cannot_report_self'`)

## 도메인 (Dart)

- `ReportTarget`(sealed: group · message · user · event, 각각 id) · `ReportReason` enum
- `SafetyRepository`: `report(target, reason, {detail})`(중복 `23505` → 성공), `block(userId)`, `unblock(userId)`, `blockedUserIds()`

## 구현하며 바뀐 것 (2026-11-22)

- 트리거 오류: 대상이 없으면 `not_found`, 비멤버가 메시지 · 불을 신고하면 `not_member`, 자기 신고는 `cannot_report_self`

## 완료 조건(1단계)

- [ ] 마이그레이션 · schema.md · RLS 스크립트(남의 신고 못 읽음, 비멤버의 메시지 신고 거부, 자기 신고 거부, 중복 신고 무시)
- [ ] 저장소 단위 테스트

# 모닥 v2 — 모닥지기 넘기기 (설계)

> 2026-12-05 · [모닥 기획서 §3 제외 항목](../../../apps/modak/docs/overview.md) 중 "모닥지기 넘기기" · 기준 결정은 [M2 groups 계획](../../../apps/modak/docs/features/groups/plan.md) 결정 3

## 왜

지금 모닥지기는 나갈 수 없고 모닥을 끄기만 한다(M2 결정 3). 모닥지기가 더 이끌 수 없게 되면
멀쩡한 모닥과 채팅이 통째로 사라진다. 모닥지기 자리를 멤버에게 넘겨 모닥을 이어 가게 한다.

## 접근 — 고른 것: B

| 안 | 내용 | 판단 |
|---|---|---|
| A | 멤버 목록에서 넘기기만. 나가려면 넘긴 뒤 따로 나간다 | 가장 작지만 실제 장면(그만두려고 넘긴다)에 두 번 손이 간다 |
| **B** | A + 모닥 상세에서 "넘기고 자리 뜨기" 한 번에 | **채택**. 넘기는 이유 대부분이 떠나기라 한 흐름으로 묶는다 |
| C | B + 모닥지기 탈퇴 때 가장 오래된 멤버에게 자동으로 | 보류. 원치 않는 사람이 모닥지기가 된다(받는 사람 동의 문제), 탈퇴 트리거도 는다 |

사용자: "추천안대로 해 보고 결정 내용을 보며 고친다"(2026-12-05). 아래 결정은 모두 기본안이다.

## 결정

| # | 결정 | 이유 |
|---|---|---|
| H1 | 모닥지기가 **지금 멤버 한 명**에게 넘긴다. 자기 자신 · 멤버 아닌 사람 · 꺼진 모닥은 안 된다 | |
| H2 | **받는 사람 수락 단계 없이 바로** 넘어간다 | 작게 시작. 받은 사람은 다시 넘기거나 모닥을 끌 수 있다 |
| H3 | 넘긴 사람은 **멤버로 남는다**(넘기기만). 떠나려면 "넘기고 자리 뜨기" | |
| H4 | 모닥지기는 여전히 그냥은 못 나간다(`owner_cannot_leave` 유지). 나가는 길은 "넘기고 자리 뜨기" 또는 "모닥 끄기" | 모닥지기 없는 모닥을 만들지 않는다(결정 3 의 원칙 유지) |
| H5 | 내가 **차단한 사람**에게는 넘기기를 보이지 않는다(앱에서만 거른다, 서버는 막지 않음) | 차단한 사람에게 권한을 줄 이유가 없다 |
| H6 | 탈퇴한 모닥지기의 모닥(`owner_id is null`)은 지금처럼 둔다 | C 를 보류했으므로 |
| H7 | 넘긴 사람이 연 불 지피기는 그대로 남는다. 연 사람 · (새) 모닥지기가 끌 수 있는 기존 규칙 그대로. 넘기고 떠나면 기존 나가기처럼 다가오는 참여만 지운다 | 기존 규칙 재사용 |
| H8 | 대표사진 Storage 권한은 "지금 모닥지기" 기준이라 따로 할 일 없음 | `modak_owns_group_folder` |
| H9 | 시스템 메시지: "{새 닉네임}님이 모닥지기가 되었어요". 넘기고 떠나면 그다음 "{옛 닉네임}님이 자리를 떠났어요" | 채팅에서 모두가 알게 한다(푸시는 v2) |

## 서버

새 마이그레이션 하나(`supabase migration new modak_owner_handover`).

- `modak_transfer_ownership(p_group_id uuid, p_user_id uuid, p_leave boolean default false) returns void` — definer, `modak_require_ready()` 먼저
  1. 모닥 행 `for no key update` 잠금(가입 · 나가기 · 내보내기와 같은 순서)
  2. 없는 모닥 `not_found` · 꺼진 모닥 `group_closed` · 내가 모닥지기 아님 `42501` · 자기 자신 `cannot_transfer_self` · 대상이 멤버 아님 `not_member`
  3. 내 역할을 `member` 로 먼저 바꾸고 대상을 `owner` 로(모닥지기 하나 unique index 때문에 순서 중요), `modak_groups.owner_id` 갱신
  4. 시스템 메시지(H9)
  5. `p_leave` 면 기존 나가기와 같은 정리(다가오는 참여 삭제 · 멤버 행 삭제 · 떠남 메시지) — 한 트랜잭션
- `authenticated` 만 실행
- [schema.md §19](../../../apps/trader/docs/schema.md) 갱신, `supabase/tests/modak_rls_check.py` 에 경계 추가:
  멤버가 넘기기 거부(42501) · 자기 자신 거부 · 비멤버 대상 거부 · 꺼진 모닥 거부 · 넘긴 뒤 옛 모닥지기는 고치기 거부 / 새 모닥지기는 고치기 · 내보내기 가능 ·
  `p_leave` 면 옛 모닥지기 멤버 행 없음 · `owner_id` 와 `role` 이 일치

## 앱

- 도메인: `GroupRepository.transferOwnership(groupId, userId, {bool leave = false})` · `GroupUseCase` 같은 이름.
  실패 `CannotTransferSelf`(새 core `FailureCode` + l10n ko · en · ja), 나머지는 기존 `GroupClosed` · `NotMember` · `NotAllowed` 재사용
- **멤버 목록**(`group_members_page`): 모닥지기일 때 다른 멤버 ⋮ 에 "모닥지기 넘기기"(차단한 사람 제외, 내보내기 위) →
  `AppConfirmDialog`(되돌리기 어려움 → destructive): "{닉네임}님에게 모닥지기를 넘길까요?" / "넘기면 모닥 고치기 · 끄기 · 내보내기는 {닉네임}님만 할 수 있어요." →
  성공 `AppSnackBar.success` "모닥지기를 넘겼어요", 목록 새로 읽기(내 메뉴에서 모닥지기 항목이 사라진다)
- **모닥 상세**(`group_detail_page`): 모닥지기 ⋮ 에 "넘기고 자리 뜨기"(고치기 · 끄기 사이). 나 말고 멤버가 없으면 항목을 숨긴다 →
  멤버 고르기 시트(`showAppSheet` + `AppSheetScaffold.draggable`, `AppListTile` + `AppAvatar`, 차단한 사람 제외, 오래 앉은 순) →
  `AppConfirmDialog`: "{닉네임}님에게 넘기고 자리를 뜰까요?" → 성공하면 기존 "자리 뜨기" 성공과 같은 곳으로 이동 · 스낵바
- 다른 사람 화면은 실시간으로 바꾸지 않는다. 다시 보일 때 새로 읽기(`PathSignals`)와 채팅 시스템 메시지로 충분
- 테스트: 저장소 · 오류 변환 · 두 cubit · 두 화면(메뉴 보임 조건 · 확인 · 성공/실패) 위젯 테스트

## 하지 않는 것

받는 사람 수락/거절 · 탈퇴 때 자동 넘기기(C) · 공동 모닥지기 · 넘긴 기록 화면 · 넘겨받았다는 푸시

## 문서

착수 시 [M2 groups 계획](../../../apps/modak/docs/features/groups/plan.md) 결정 3 을 "넘기기는 v2"에서 이 문서 링크로 바꾸고,
[기획서 §3](../../../apps/modak/docs/overview.md) 제외 목록에서 뺀다. 진행 상태는 [모닥 진행 현황](../../../apps/modak/docs/status.md)에만.

# 모닥 허브

> [문서 허브](../../../docs/README.md) · [전체 진행 현황](../../../docs/status.md)

취미가 같은 동네 사람들이 "모닥"(모임)에 둘러앉아 이야기하고, 그 안에서 "불 지피기"(번개)로 만나는 앱이다.
트레이더 · pawlog 와 같은 Supabase 프로젝트 · 같은 계정을 쓰고, 테이블은 `modak_` 접두사로 나눈다.
코드는 `apps/modak/`(`lib/{core,data,domain,presentation}`)에 있다.

## 문서

| 문서 | 단일 진실 소스 |
|---|---|
| [진행 현황](status.md) | 단계별 체크리스트, 검증 결과, 다음 할 일 |
| [기획서](overview.md) | 한 줄 정의 · v1 범위 · 기술 스택 · 데이터 모델 요약 · 사진 정책 · 안전 · 단계 · 확정 사항 |
| [브랜드](brand.md) | 이름 · 앱 안의 말 · 로고 · 스플래시 애니메이션 · 색 토큰(라이트 · 다크) |
| [디자인 · 화면 조립](design.md) | 화면 지도 · 라우팅 · 인증 게이트 · 화면별 상태 · 조립 규칙 |
| M1 auth — [계획](features/auth/plan.md) | 가입 · 로그인 · 내 정보(소개 · 동네 · 관심사 · 14세 확인) |
| M2 groups — [계획](features/groups/plan.md) | 모닥 만들기 · 찾기 · 곁에 앉기 · 나가기 · 내보내기 · 대표사진 |
| M3 chat — [계획](features/chat/plan.md) | 모닥 그룹 채팅(글자 · 실시간 · 시스템 메시지) |
| M4 events — [계획](features/events/plan.md) | 불 지피기(모닥 안 일정) · 참여 · 취소 |
| M5 safety — [계획](features/safety/plan.md) | 신고 · 차단 |

feature 문서는 `features/<name>/` 에 착수 시 `plan.md`, 완료 시 `history.md` · `testing.md` 를 둔다.
테이블 · RLS · RPC 의 현재 모습은 [트레이더 스키마 §19](../../trader/docs/schema.md)가 단일 기준이다.

실행에는 로컬 Supabase(트레이더와 같은 것)가 필요하다 — `--dart-define` `SUPABASE_URL` · `SUPABASE_PUBLISHABLE_KEY`,
없으면 안드로이드 에뮬레이터 기준 `10.0.2.2:54321`.

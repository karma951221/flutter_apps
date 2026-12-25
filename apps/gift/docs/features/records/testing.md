# records — 테스트

> [테스트 가이드](../../../../../docs/testing/README.md) · [선물장부 허브](../../README.md) · [계획](plan.md) · [구현 기록](history.md)

```bash
cd apps/gift && flutter test                      # 86건 (2026-12-25)
cd apps/gift && flutter test test/presentation    # 화면 흐름 20건
```

## 자동 테스트

| 경로 | 확인 |
|---|---|
| `test/data/database/` | 기본 유형 넷, 외래 키(cascade · restrict · set null), 번호 · 생일 중복, 금액 0 거부 |
| `test/data/person/` | 연락처 권한 상태 바꾸기 |
| `test/domain/` | 전화번호 맞추기, 날짜, 사람 · 기록 · 유형 규칙 |
| `test/presentation/person/` | 등록 · 겹친 번호 안내 · 찾기 · 지우기, 연락처 가져오기(거부 · 영구 거부 · 건너뜀 · 읽기 실패) |
| `test/presentation/record/` | 적기 · 유형 바꾸기 · 계속 추가 · 새 유형 · 적던 중 가져오기 · 목록 필터 · 고치기와 지우기 |
| `test/convention/` | `feature_*` · `supabase_flutter` 에 기대지 않음 |

화면 테스트는 `pumpGift` 로 진짜 라우터와 메모리 DB 를 띄운다. 연락처와 권한만 가짜다.

## 에뮬레이터 확인 (2026-12-25, release APK, Android 37 arm64)

가짜 연락처 넷(번호가 겹친 둘, `+82` 표기, 번호 없음)으로 확인했다.

| 확인 | 결과 |
|---|---|
| 권한 거부 → "다시 허용하기" → 다시 물음 | 통과 |
| 두 번 거부 → "설정에서 허용하기" → 설정 앱이 열림 | 통과 |
| 권한이 생긴 뒤 돌아오면 묻지 않고 목록이 보임 | 통과(권한은 `adb pm grant` 로 줌) |
| 번호가 겹친 둘을 포함해 셋을 고름 → 2명 가져옴, 1명 건너뜀 안내 | 통과 |
| 받은 축의금 5만 → 계속 추가 → 방향 · 유형이 남고 금액은 비워짐 | 통과 |
| "적었어요" 안내가 시트 안에 보임 | 통과 |
| 앱을 껐다 켜도 기록이 남음 · 방향 필터 · 지우기 | 통과 |

release APK 의 권한은 `READ_CONTACTS` · `RECEIVE_BOOT_COMPLETED` · `POST_NOTIFICATIONS` · `VIBRATE` 이고(앱 전용 내부 권한 제외),
`INTERNET` · `WRITE_CONTACTS` 는 없다.

## 아직 확인하지 않은 것

- 실기기: 제조사 전화번호부의 연락처, 권한 창
- 에뮬레이터에서 한글 키보드 입력, 새 유형 시트, 날짜 고르기(새 유형은 위젯 테스트로만 확인)

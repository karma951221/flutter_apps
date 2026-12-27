# 주고받기 — 테스트

> [계획](plan.md) · [기록](history.md) · [진행 현황](../../status.md)

```bash
cd apps/walk
flutter test test/domain/gift test/data/gift test/presentation/gift test/data/backup test/core/di
```

## 자동

`test/` 아래 경로다.

| 파일 | 확인하는 것 |
|---|---|
| `domain/gift/ledger/policy/event_matching_test.dart` | 유형별 같은 행사 범위(해 · 31일 · 같은 날) · 가까운 행사 · 유형 · 방향 · 사람을 바꿀 때 |
| `domain/gift/ledger/policy/tally_test.dart` | 금액 없는 물건은 개수로만 · 사람 수 |
| `domain/gift/ledger/policy/comparison_test.dart` | 결혼 한 줄 · 생일 · 명절 연도별 · 반대쪽 최근 두 건 |
| `domain/gift/ledger/usecase/ledger_use_case_test.dart` | 한 트랜잭션 저장 · 실패하면 아무것도 안 남음 · 빈 행사 지우기 · 사람 지우기 · 사용자 유형 |
| `domain/gift/ledger/export/ledger_csv_test.dart` | BOM · CRLF · 열 순서 · 따옴표 · 수식 막기 · 맨 앞 0 · 파일 이름 |
| `domain/gift/ai_action/gift_actions_test.dart` | AI 도구 — 거르기 · 합계 · 비슷한 이름 · 동명이인 · 되돌리기 · 확인 전 미삭제 · 전화번호 안 보냄 |
| `domain/gift/person/` | 전화번호 맞추기 · 연락처 맞추기 · 사람 저장 · 찾기 |
| `domain/gift/common/calendar_date_test.dart` | 날짜 변환 · 비교 |
| `data/gift/database/gift_database_test.dart` | check · 외래 키 · 스키마 1 → 3 · 2 → 3(유형 옮기기 · 기록 보존 · 실패하면 그대로) |
| `data/gift/ledger/ledger_exporter_test.dart` | 캐시 비우고 파일 쓰기 · 공유 실패 |
| `data/gift/ledger/prefs_event_type_store_test.dart` | 유형 목록 저장 · 순서 · 깨진 값이면 기본 유형 |
| `data/gift/ledger/prefs_last_event_type_store_test.dart` | 마지막 유형 기억 · 깨진 값 |
| `data/gift/person/contacts_permission_source_test.dart` | 묻지 않은 권한은 거부로 |
| `data/backup/area/gift_backup_area_test.dart` | 다른 기기로 복원 · 주인 지운 행사 · 깨진 데이터 막기 |
| `data/backup/default_backup_service_test.dart` | 옛 스키마 영역만 건너뛰고 나머지 복원 |
| `presentation/backup/widget/restore_areas_sheet_test.dart` | 옛 형식 영역은 고를 수 없음 |
| `presentation/gift/home/give_and_take_page_test.dart` | 행사 · 사람 · 유형 · 합계 · 빈 화면 · 넘침 |
| `presentation/gift/home/export_test.dart` | 내보내기 메뉴 · 확인 · 영어 · 실패 |
| `presentation/gift/entry/entry_flow_test.dart` | 저장 · 두 번 누르기 · 행사 줄 · 지난 기록 띠 · 계속 추가 · 닫기 |
| `presentation/gift/event/event_flow_test.dart` | 행사 상세 · 만들기 · 고치기 · 지우기 |
| `presentation/gift/person/person_compare_test.dart` | 비교 표 · 좁은 폭 · 안드로이드의 1.3배 · 사람 지우기 |
| `presentation/gift/person/person_ref_picker_test.dart` | 권한 · 전화번호부 · 같은 사람 묻기 · 새 이름 |
| `presentation/gift/person/person_edit_test.dart` | 고치기 · 겹친 번호 · 닫기 |
| `presentation/gift/common/` | 행사 이름 · 합계 · 금액 형식 |
| `presentation/shell/page/tools_tab_test.dart` | 상단 탭 · ⋮ · 라벨 폭 |
| `core/di/gift_di_test.dart` | 유스케이스 · 권한 · 백업 영역 등록 |

화면의 넘침 검사는 360×640dp · 1.3배 · ko/en/ja 위젯 테스트다. 테스트에는 한글 · 일본어 글꼴이 없어 폭이 실제와 다를 수 있다.
도구 탭의 일정 · 번역 "360dp" 폭 검사는 실제로는 800dp 에서 돈다.

마지막 전체 실행(2026-12-25, `37d50cc7` — 최종 검토 수정): 7460 통과 · 1 건너뜀, `flutter analyze` 0, release APK 빌드(96.6MB, ABI 셋).

## 기기

GT-1~GT-5 는 2026-12-25 에뮬레이터(Android 17, arm64)의 release APK 로 확인했다. **최종 검토 수정 전 코드(`74424327`)다.** 수정한 뒤에는
이 다섯을 다시 보지 않았다. 앱 로그에 오류는 없었다. release 빌드는 넘침을 알리지 않아 화면은 스크린샷으로 봤다. 이때 찾은 셋은 고쳤고 위젯 테스트로만 확인했다: 안드로이드의 1.3배에서 비교 표의
유형이 위로 올라가지 않음 · 등록된 연락처를 찾으면 "맞는 연락처가 없어요" · 연락처를 처음 거부했을 때 아무 안내가 없음.

2026-12-26 에 최종 검토 수정을 담은 release APK(`37d50cc7`)로 GT-8 과 지우기 · 어두운 테마를 봤다. 하나 남은 기록을 지우면 자동 행사도 사라지고,
사람을 지울 때 함께 지워질 행사와 기록 수가 나온다. 위에서 고친 셋은 이때 보지 않았다.

확인하지 않은 것: CSV 내용 · 같은 사람 질문에 "다른 사람" 답하기 · 사용자 유형 · 행사 메뉴에서 지우기 · TalkBack · 실제 폰.

| # | 시나리오 | 결과 |
|---|---|---|
| GT-1 | 연락처 거부 → 이름으로 저장. 허용 → 전화번호부에서 골라 저장 | 통과. 두 번 거부 뒤의 허용은 설정 화면이 아니라 `adb` 로 했다 |
| GT-2 | 민수 결혼에 10만 → 내 결혼식 만들기 → 민수 8만과 두 명 더 이어 적기 → 민수 비교에 10만과 8만이 나란히 | 통과 |
| GT-3 | 옛 APK 의 선물 데이터 위에 덮어 깔기 → 선물만 비고 일기 · 알람은 그대로 | 통과 |
| GT-4 | 옛 APK 로 만든 백업 → 선물은 꺼져 있고 일기는 복원 | 통과 |
| GT-5 | ⋮ 내보내기 → CSV 공유 시트 | 통과. 파일 내용은 보지 않았다 |
| GT-6 | 내보낸 CSV 를 엑셀에서 열기 — 한글 · 전화번호 · 금액 | 사용자 확인 대기 |
| GT-7 | 실제 폰의 연락처 — 권한 창 · 제조사 전화번호부 | 사용자 확인 대기 |
| GT-8 | 장례 이름 훑어보기 — 줬어요 "민수네 장례" · 받았어요 "우리 집 장례"가 첫 화면 · 상세 · 기록 적기에서 자연스러운지 | 통과(2026-12-26). "민수네 돌잔치"도 봤다 |

## 유형 관리 기기 시나리오 (2026-12-27) — 대기

| # | 할 것 | 기대 |
|---|---|---|
| GT-9 | 직접 만든 유형과 기록이 있는 이전 판 위에 업데이트 | 기록 · 금액 · 만든 유형이 그대로 보인다 |
| GT-10 | 유형 칸 → 설정 버튼 → 새 유형 · 지우기 | 시트에서 바로 바뀌고, 기록 적기의 유형 칩도 따라 바뀐다. 앱을 껐다 켜도 남는다 |

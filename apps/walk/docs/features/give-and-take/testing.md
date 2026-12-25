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
| `domain/gift/ledger/policy/comparison_test.dart` | 결혼 한 줄 · 생일 연도별 · 반대쪽 최근 두 건 |
| `domain/gift/ledger/usecase/ledger_use_case_test.dart` | 한 트랜잭션 저장 · 실패하면 아무것도 안 남음 · 빈 행사 지우기 · 사람 지우기 · 사용자 유형 |
| `domain/gift/ledger/export/ledger_csv_test.dart` | BOM · CRLF · 열 순서 · 따옴표 · 수식 막기 · 파일 이름 |
| `domain/gift/person/` | 전화번호 맞추기 · 연락처 맞추기 · 사람 저장 · 찾기 |
| `domain/gift/common/calendar_date_test.dart` | 날짜 변환 · 비교 |
| `data/gift/database/gift_database_test.dart` | 기본 유형 여섯 · check · 외래 키 · 스키마 1 → 2 |
| `data/gift/ledger/ledger_exporter_test.dart` | 캐시 비우고 파일 쓰기 · 공유 실패 |
| `data/gift/ledger/prefs_last_event_type_store_test.dart` | 마지막 유형 기억 · 깨진 값 |
| `data/gift/person/contacts_permission_source_test.dart` | 묻지 않은 권한은 거부로 |
| `data/backup/area/gift_backup_area_test.dart` | 다른 기기로 복원 · 주인 지운 행사 · 깨진 데이터 막기 |
| `data/backup/default_backup_service_test.dart` | 옛 스키마 영역만 건너뛰고 나머지 복원 |
| `presentation/backup/widget/restore_areas_sheet_test.dart` | 옛 형식 영역은 고를 수 없음 |
| `presentation/gift/home/give_and_take_page_test.dart` | 행사 · 사람 · 유형 · 합계 · 빈 화면 · 넘침 |
| `presentation/gift/home/export_test.dart` | 내보내기 메뉴 · 확인 · 영어 · 실패 |
| `presentation/gift/entry/entry_flow_test.dart` | 저장 · 두 번 누르기 · 행사 줄 · 지난 기록 띠 · 계속 추가 · 닫기 |
| `presentation/gift/event/event_flow_test.dart` | 행사 상세 · 만들기 · 고치기 · 지우기 |
| `presentation/gift/person/person_compare_test.dart` | 비교 표 · 좁은 폭 · 사람 지우기 |
| `presentation/gift/person/person_ref_picker_test.dart` | 권한 · 전화번호부 · 같은 사람 묻기 · 새 이름 |
| `presentation/gift/person/person_edit_test.dart` | 고치기 · 겹친 번호 |
| `presentation/gift/common/` | 행사 이름 · 합계 · 금액 형식 |
| `presentation/shell/page/tools_tab_test.dart` | 상단 탭 · ⋮ · 라벨 폭 |
| `core/di/gift_di_test.dart` | 유스케이스 · 권한 · 백업 영역 등록 |

화면의 넘침 검사는 360×640dp · 1.3배 · ko/en/ja 위젯 테스트다. 테스트에는 한글 · 일본어 글꼴이 없어 폭이 실제와 다를 수 있다.
도구 탭의 일정 · 번역 "360dp" 폭 검사는 실제로는 800dp 에서 돈다.

마지막 전체 실행(2026-12-25, `5d609180`): 7419 통과 · 1 건너뜀, `flutter analyze` 0. CSV 내보내기를 더한 뒤의 전체 실행과 release APK 는 확인 중이다.

## 기기

| # | 시나리오 | 결과 |
|---|---|---|
| GT-1 | 연락처 거부 → 이름으로 저장. 허용 → 전화번호부에서 골라 저장 | 확인 중 |
| GT-2 | 민수 결혼에 10만 → 내 결혼식 만들기 → 민수 8만과 두 명 더 이어 적기 → 민수 비교에 10만과 8만이 나란히 | 확인 중 |
| GT-3 | 옛 APK 의 선물 데이터 위에 덮어 깔기 → 선물만 비고 일기 · 알람은 그대로 | 확인 중 |
| GT-4 | 옛 APK 로 만든 백업 → 선물은 꺼져 있고 일기는 복원 | 확인 중 |
| GT-5 | ⋮ 내보내기 → CSV 공유 시트 | 확인 중 |
| GT-6 | 내보낸 CSV 를 엑셀에서 열기 — 한글 · 전화번호 · 금액 | 사용자 확인 대기 |
| GT-7 | 실제 폰의 연락처 — 권한 창 · 제조사 전화번호부 | 사용자 확인 대기 |

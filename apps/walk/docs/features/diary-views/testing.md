# 일기 보기 방식 — 테스트

> [계획](plan.md) · [기록](history.md)

## 자동

| 파일 | 확인하는 것 |
|---|---|
| `test/domain/diary/view/diary_folders_test.dart` | 날짜별 최신순 · 달 안 · 달 폴더 순서 · 스토리 · 장소(빈 장소 제외) · 태그 중복 |
| `test/data/diary/prefs_diary_view_preferences_test.dart` | 기본값 · 기억 · 깨진 값 |
| `test/presentation/diary/view/diary_views_test.dart` | 달력 날 고르기 · 빈 날 · 이전 달 · 오늘 · 주 시작 · 폴더 기준 바꾸기 · 360dp · 글자 1.6배 |
| `test/presentation/diary/page/diary_tab_test.dart` | 기존 피드 동작(보기 고르기 줄이 생긴 뒤에도) |

## 기기(대기)

| # | 시나리오 |
|---|---|
| DV-1 | 달력으로 바꾸고 앱을 다시 켜도 달력 · 점이 쓴 날에만 |
| DV-2 | 빈 날 "그날로 쓰기" → 저장하면 그 날짜에 점 |
| DV-3 | 폴더 태그 기준 → 태그 하나 누르면 그 태그 기록만 |

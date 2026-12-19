# 일기 보기 방식 — 기록

> [계획](plan.md) · [테스트](testing.md)

## 2026-12-19 1차

- `domain/diary/view/` — `DiaryViewMode` · `DiaryFolderGroup` · `DiaryFolders`(날짜별 · 달 안 · 기준별 묶기,
  태그는 `TagName.searchKey` 로 한 기록 안 중복 제거) · `DiaryViewPreferences`
- `data/diary/prefs_diary_view_preferences.dart` — SharedPreferences, 모르는 값은 기본값
- `presentation/diary/widget/diary_feed.dart` — 일기 탭의 피드 열기 · 카드 동작을 떼어 냄
- `presentation/diary/view/` — `DiaryCalendarView` · `DiaryFolderView` · `MonthEntriesPage`
- 일기 탭 `_Timeline` 이 보기 고르기 + 세 보기를 그린다. 돌아보기 · 하루 되짚기 카드는 피드 머리에만
- 결정: 일정 캘린더와 잇기보다 일기 안 보기가 낫다(사용자 선호, 충돌 없음)

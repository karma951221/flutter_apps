# 주간 · 월간 돌아보기 — 테스트

> [계획](plan.md) · [기록](history.md)

## 자동

| 파일 | 확인하는 것 |
|---|---|
| `test/domain/period_review/review_period_test.dart` | 월요일 시작 · 해 넘김 · 윤년 2월 · 키 왕복 · 끝난 기간 |
| `test/domain/period_review/review_stats_test.dart` | 걸음 채우기 · 평균 · 목표 · 첫 기상 · 스누즈 · 머문 날 · 기록 부족 |
| `test/domain/period_review/review_prompt_test.dart` | 일기 고르기(빈 글 · 최근 60) · 짧은 id · 파싱 검증 · 저장 JSON 왕복 |
| `test/domain/period_review/review_writer_test.dart` | 고른 모델 · 쓰임 · 기록 부족 · 자동(꺼짐 · 주 4 · 달 1 · 하루 한 번 · 키 없음 · 키 거부) · 피드 카드 글 |
| `test/data/period_review/prefs_review_store_test.dart` | 저장 · 바꿔 넣기 · 지우기 · 알림 · 스위치 · 열어 봄 · 깨진 값 |
| `test/presentation/period_review/review_detail_page_test.dart` | 숫자 · 글 만들기 · 칩 · 실패 띠 · 360dp · 글자 1.6배 |

## 기기(대기)

| # | 시나리오 |
|---|---|
| PR-1 | 일기 ⋮ 돌아보기 → 주간 스위치 켜기(안내 다이얼로그) → 일기 탭으로 돌아오면 지난주 글이 만들어져 피드 카드 |
| PR-2 | 한 편 화면의 걸음 막대가 걷기 탭 주간 그래프와 같다 |
| PR-3 | 실제 키로 쓴 글이 일기에 없는 일을 짓지 않고 숫자를 쓰지 않는다 · 칩을 누르면 그 일기 |
| PR-4 | 비행기 모드에서 글 만들기 → 경고 띠 · 다시 시도 |
| PR-5 | 근거 일기를 지운 뒤 열면 칩이 '지운 일기'로 꺼지고 안내 한 줄 |

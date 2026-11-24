# Task 9 보고 — 알림 계획

구현: apps/walk/lib/domain/schedule/usecase/reminder_plan.dart (PlannedReminder · ReminderPlan · planReminders), 생성 reminder_plan.freezed.dart.
- 펼치기 범위: from = 오늘 0시(오늘 걸친 여러 날 일정은 겹침으로 들어옴), to = 오늘 + horizon + 가장 큰 알림 오프셋(일, 올림) + 2일, 오늘 + 400일로 상한. 오프셋은 일정 본문과 예외 override 모두에서 본다.
- 알림 값: 음수 제외 · 종일은 1440 단위 내림 · 중복 합침(키 공유) · 정렬 후 앞 5개. 키의 분은 정리된 값, 날짜는 원래 회차 날짜.
- 정렬: at, start, key. 경계: at==now → due, end==now 제외, at==now+30일 포함.
테스트: test/domain/schedule/usecase/reminder_plan_test.dart 18개 통과. 전체 flutter test 5310 통과, flutter analyze 0.
TDD: 테스트와 구현을 같은 단계에 써서 별도 RED 출력은 없다(구현 파일이 없던 상태에서 먼저 실패하는 실행은 하지 않았음). 테스트 기대값 몇 개를 처음 잘못 적어 구현이 아니라 테스트를 고쳤다.
우려: 반복(Task 12) 테스트는 이 태스크에 없음. 규칙 펼치기가 from 에 의존한다면 Task 12 에서 오늘 이전 시작 시리즈가 잘 들어오는지 확인 필요.

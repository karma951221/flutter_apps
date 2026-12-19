/// 일정 화면의 보기. 할 일은 따로 보기가 없고 월 · 일 · 목록 보기에 함께 보인다(2026-12-19).
enum ScheduleView { month, week, day, list }

/// 일정 설정. 읽기는 동기, 저장된 값이 깨졌으면 기본값.
abstract interface class SchedulePreferences {
  /// 한 주의 시작(`DateTime.sunday` · `DateTime.monday`). 기본 일요일.
  int get weekStart;
  Future<void> setWeekStart(int v);

  /// 시각 있는 일정의 기본 알림(몇 분 전). 기본 10, null = 없음.
  int? get defaultTimedReminder;
  Future<void> setDefaultTimedReminder(int? minutes);

  /// 종일 일정의 기본 알림(분 단위, 1440 의 배수 · 0 = 당일). 기본 0, null = 없음.
  int? get defaultAllDayReminder;
  Future<void> setDefaultAllDayReminder(int? minutes);

  /// 종일 일정 알림이 울리는 시각(자정부터 분). 기본 540(오전 9시).
  int get allDayReminderMinuteOfDay;
  Future<void> setAllDayReminderMinuteOfDay(int v);

  /// 마지막에 본 보기. 기본 월. 예전 할 일 보기(`todo`)는 목록으로 읽는다.
  ScheduleView get lastView;
  Future<void> setLastView(ScheduleView v);
}

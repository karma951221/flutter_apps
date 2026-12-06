import '../../chat/chat_vendor.dart';

/// 일정 화면의 보기. [todo] 는 일정이 아니라 할 일 목록이다(2026-12-06).
enum ScheduleView { month, week, day, list, todo }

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

  /// 마지막에 본 보기. 기본 월.
  ScheduleView get lastView;
  Future<void> setLastView(ScheduleView v);

  /// 할 일 입력을 AI(물어보기 연결)로 항목별로 정리하는가. 기본 켬.
  bool get todoAiEnabled;
  Future<void> setTodoAiEnabled(bool v);

  /// 할 일 AI 정리로 보내도 된다고 동의한 벤더. 물어보기 동의와 따로다(보내는 것은 적은 글뿐). 없으면 null.
  ChatVendor? get todoAiVendor;
  Future<void> setTodoAiVendor(ChatVendor v);
}

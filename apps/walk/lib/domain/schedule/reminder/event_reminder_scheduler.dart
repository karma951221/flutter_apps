import '../usecase/reminder_plan.dart';

/// 일정 알림의 네이티브 경계.
abstract interface class EventReminderScheduler {
  /// 걸린 알림을 [plan] 으로 바꾼다. 하나라도 걸지 못했으면 던진다(나머지는 걸려 있다).
  Future<void> replaceAll(ReminderPlan plan);

  /// 알림을 눌러 앱을 열었으면 그 회차 — 한 번 읽으면 비워진다. `day` 는 회차의 원래 시작 날짜.
  Future<({String eventId, DateTime day})?> takeOpen();
}

import '../usecase/reminder_plan.dart';

/// 일정 알림의 글. 화면 밖(헤드리스 엔진)에서도 기기 언어로 만든다.
abstract interface class EventReminderTexts {
  /// 글을 만들 준비(날짜 기호). [title] · [body] 앞에 기다린다.
  Future<void> prepare();

  String title(PlannedReminder r);

  /// 시각과 장소. '오늘 · 내일'은 알림이 보일 때 기준 — 앞으로 뜰 것은 뜨는 날, 지난 것은 [now].
  /// [is24Hour] 는 기기의 24시간제 설정.
  String body(PlannedReminder r, DateTime now, {required bool is24Hour});
}

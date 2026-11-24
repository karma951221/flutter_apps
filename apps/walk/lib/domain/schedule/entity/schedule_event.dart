import 'package:freezed_annotation/freezed_annotation.dart';

import 'recurrence.dart';

part 'schedule_event.freezed.dart';

/// 일정마다 걸 수 있는 알림 수.
const kMaxReminders = 5;

/// 알림이 일정보다 앞설 수 있는 최대 분(365일). 저장과 계획이 같이 쓴다.
const kMaxReminderMinutes = 365 * 1440;

/// 고를 수 있게 보이는 알림 — 시각 있는 일정은 몇 분 전, 종일은 '며칠 전 × 1440'.
const kTimedReminderPresets = [0, 5, 10, 30, 60, 1440];
const kAllDayReminderPresets = [0, 1440, 2 * 1440, 7 * 1440];

/// 글자 제한 — 제목 · 장소 · 메모.
const kEventTitleMax = 60;
const kEventPlaceMax = 50;
const kEventNoteMax = 1000;

/// [EventContent.reminders] 의 약속(오름차순 · 중복 없음 · 최대 [kMaxReminders]개)에 맞춘다.
/// 넘치면 시작에 가까운 것을 남긴다. 저장할 때 유스케이스가 부른다.
List<int> normalizeReminders(Iterable<int> minutes) =>
    (minutes.where((m) => m >= 0 && m <= kMaxReminderMinutes).toSet().toList()
          ..sort())
        .take(kMaxReminders)
        .toList();

/// 일정의 내용 칸 전부. 시리즈와 따로 고친 회차가 같은 모양을 쓴다.
///
/// [reminders]: 시각 있는 일정은 '몇 분 전', 종일은 '며칠 전 × 1440'(0 = 당일).
/// 오름차순 · 중복 없음 · 최대 5개.
/// [end]: 종일이면 마지막 날(포함), 시각 있으면 포함하지 않는 끝.
@freezed
class EventContent with _$EventContent {
  @override
  final String categoryId;
  @override
  final String title;
  @override
  final String note;
  @override
  final String place;
  @override
  final double? lat;
  @override
  final double? lng;
  @override
  final bool allDay;
  @override
  final DateTime start;
  @override
  final DateTime end;
  @override
  final List<int> reminders;

  const EventContent({
    required this.categoryId,
    required this.title,
    required this.note,
    required this.place,
    this.lat,
    this.lng,
    required this.allDay,
    required this.start,
    required this.end,
    required this.reminders,
  });
}

/// [c] 를 [days] 일 옮긴 것. 시계 시각과 달력 길이는 그대로다(DST 날에도).
EventContent shiftDays(EventContent c, int days) {
  if (days == 0) return c;
  DateTime shift(DateTime t) =>
      DateTime(t.year, t.month, t.day + days, t.hour, t.minute);
  final start = shift(c.start);
  final end = shift(c.end);
  // 없는 시각(DST)이라 시작만 뒤로 밀렸으면 끝도 함께.
  final pushed = end.isBefore(start) && !c.end.isBefore(c.start);
  return c.copyWith(start: start, end: pushed ? start : end);
}

/// 일정 한 건(시리즈 또는 홑 일정).
///
/// [rawRule]: 읽을 수 없는 규칙 원문(스펙 §11). `rule == null && rawRule != null`
/// 이면 첫 회차만 보인다.
@freezed
class ScheduleEvent with _$ScheduleEvent {
  @override
  final String id;
  @override
  final EventContent content;
  @override
  final Recurrence? rule;
  @override
  final String? rawRule;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  const ScheduleEvent({
    required this.id,
    required this.content,
    this.rule,
    this.rawRule,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}

/// 작성 화면이 비교하는 칸. 장소는 place · lat · lng 를 함께 본다.
enum EventField { category, title, note, place, allDay, start, end, reminders }

/// [a] 와 [b] 사이에 값이 다른 칸.
Set<EventField> changedFields(EventContent a, EventContent b) => {
  if (a.categoryId != b.categoryId) EventField.category,
  if (a.title != b.title) EventField.title,
  if (a.note != b.note) EventField.note,
  if (a.place != b.place || a.lat != b.lat || a.lng != b.lng) EventField.place,
  if (a.allDay != b.allDay) EventField.allDay,
  if (a.start != b.start) EventField.start,
  if (a.end != b.end) EventField.end,
  if (!_sameList(a.reminders, b.reminders)) EventField.reminders,
};

bool _sameList(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

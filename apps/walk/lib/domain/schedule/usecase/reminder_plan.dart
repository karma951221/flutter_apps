import 'package:freezed_annotation/freezed_annotation.dart';

import '../entity/event_exception.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';
import 'occurrences.dart';

part 'reminder_plan.freezed.dart';

/// 걸어 둘 알림 하나(스펙 §7). [key] 는 `일정 id|원래 회차 날짜|몇 분 전`.
///
/// [at] 알림 시각 · [start] 일정 시작 · [end] 자동으로 닫히는 시각. 시각과 글은
/// 옮겨진 회차의 실제 값([content])을 따르고 [occurrenceDay] 만 원래 날짜다.
@freezed
class PlannedReminder with _$PlannedReminder {
  @override
  final String key;
  @override
  final String eventId;
  @override
  final DateTime occurrenceDay;
  @override
  final DateTime at;
  @override
  final DateTime start;
  @override
  final DateTime end;
  @override
  final EventContent content;

  const PlannedReminder({
    required this.key,
    required this.eventId,
    required this.occurrenceDay,
    required this.at,
    required this.start,
    required this.end,
    required this.content,
  });
}

/// [future] 앞으로 걸 것(최대 `max`개) · [due] 알림 시각은 지났지만 일정이 안 끝난 것.
@freezed
class ReminderPlan with _$ReminderPlan {
  @override
  final List<PlannedReminder> future;
  @override
  final List<PlannedReminder> due;

  const ReminderPlan({required this.future, required this.due});
}

/// 일정 알림 계획. 숨긴 분류도 포함하고, 삭제된 일정 · 취소된 회차는 뺀다.
ReminderPlan planReminders({
  required Iterable<ScheduleEvent> events,
  required Map<String, List<EventException>> exceptions,
  required DateTime now,
  required int allDayMinuteOfDay,
  int horizonDays = 30,
  int max = 100,
}) {
  final today = dayOf(now);
  // 어제부터: 어제 밤에 시작해 자정 뒤에 닫히는 일정도 due 에 든다.
  final from = DateTime(today.year, today.month, today.day - 1);
  final limit = DateTime(
    now.year,
    now.month,
    now.day + horizonDays,
    now.hour,
    now.minute,
  );

  // 알림이 일정보다 얼마나 앞설 수 있는지(일). 그만큼 먼 회차까지 펼쳐야 한다.
  var maxMinutes = 0;
  void scan(EventContent c) {
    for (final m in c.reminders) {
      if (m > maxMinutes && m <= kMaxReminderMinutes) maxMinutes = m;
    }
  }

  for (final e in events) {
    scan(e.content);
    for (final x in exceptions[e.id] ?? const <EventException>[]) {
      final o = x.overrideContent;
      if (o != null) scan(o);
    }
  }
  final offsetDays = (maxMinutes + 1439) ~/ 1440;
  var to = DateTime(
    today.year,
    today.month,
    today.day + horizonDays + offsetDays + 2,
  );
  final cap = DateTime(from.year, from.month, from.day + maxExpandDays);
  if (to.isAfter(cap)) to = cap;

  // 어제부터 보면 이미 시작했지만 안 끝난 여러 날 일정도 겹침으로 들어온다.
  final occurrences = occurrencesIn(events, exceptions, from, to);

  final future = <PlannedReminder>[];
  final due = <PlannedReminder>[];
  for (final o in occurrences) {
    final c = o.content;
    final end = _autoCloseAt(c);
    for (final minutes in _offsets(c)) {
      final at = _reminderAt(c, minutes, allDayMinuteOfDay);
      final planned = PlannedReminder(
        key: '${o.eventId}|${formatWallDate(o.occurrenceDay)}|$minutes',
        eventId: o.eventId,
        occurrenceDay: o.occurrenceDay,
        at: at,
        start: c.start,
        end: end,
        content: c,
      );
      if (at.isAfter(now)) {
        if (!at.isAfter(limit)) future.add(planned);
      } else if (now.isBefore(end)) {
        due.add(planned);
      }
    }
  }
  future.sort(_byAt);
  due.sort(_byAt);
  return ReminderPlan(
    future: future.length > max ? future.sublist(0, max) : future,
    due: due,
  );
}

/// 알림이 붙은 안 끝난 일정이 있는지 — 계획 기간 밖도 본다. 알림 권한 안내가 쓴다.
bool anyUpcomingReminder({
  required Iterable<ScheduleEvent> events,
  required Map<String, List<EventException>> exceptions,
  required DateTime now,
}) {
  bool upcoming(EventContent c) =>
      c.reminders.isNotEmpty && now.isBefore(_autoCloseAt(c));
  return events.any((e) {
    final rule = e.rule;
    if (rule == null) return upcoming(e.content);
    final until = rule.until;
    return e.content.reminders.isNotEmpty &&
            (until == null || !until.isBefore(dayOf(now))) ||
        (exceptions[e.id] ?? const []).any(
          (x) => switch (x.overrideContent) {
            final c? => upcoming(c),
            null => false,
          },
        );
  });
}

/// 음수는 버리고, 종일은 하루 단위로 내림하고, 겹치면 합치고, 앞에서 5개.
List<int> _offsets(EventContent c) {
  final set = <int>{
    for (final m in c.reminders)
      if (m >= 0 && m <= kMaxReminderMinutes) c.allDay ? m ~/ 1440 * 1440 : m,
  };
  return (set.toList()..sort()).take(kMaxReminders).toList();
}

DateTime _reminderAt(EventContent c, int minutes, int allDayMinuteOfDay) {
  if (c.allDay) {
    final s = c.start;
    return DateTime(
      s.year,
      s.month,
      s.day - minutes ~/ 1440,
      0,
      allDayMinuteOfDay,
    );
  }
  final s = c.start;
  return DateTime(s.year, s.month, s.day, s.hour, s.minute - minutes);
}

DateTime _autoCloseAt(EventContent c) {
  if (c.allDay) {
    final e = c.end;
    return DateTime(e.year, e.month, e.day + 1);
  }
  if (c.end == c.start) {
    final s = c.start;
    return DateTime(s.year, s.month, s.day, s.hour + 1, s.minute);
  }
  return c.end;
}

int _byAt(PlannedReminder a, PlannedReminder b) {
  final t = a.at.compareTo(b.at);
  if (t != 0) return t;
  final s = a.start.compareTo(b.start);
  if (s != 0) return s;
  return a.key.compareTo(b.key);
}

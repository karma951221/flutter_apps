import '../entity/event_exception.dart';
import '../entity/occurrence.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';

/// 한 번에 펼칠 수 있는 최대 일수(스펙 §6.1).
const maxExpandDays = 400;

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// [from, to) 날짜 범위와 겹치는 회차, 시작 순. to - from ≤ 400일(넘으면 ArgumentError).
///
/// 날짜 계산은 모두 달력 산술이라 DST 날에도 날짜가 밀리지 않는다.
List<Occurrence> occurrencesOf(
  ScheduleEvent e,
  List<EventException> exceptions,
  DateTime from,
  DateTime to,
) {
  final f = dayOf(from);
  final t = dayOf(to);
  if (t.isAfter(_addDays(f, maxExpandDays))) {
    throw ArgumentError('범위는 최대 $maxExpandDays일: $from ~ $to');
  }
  if (e.deletedAt != null) return const [];

  final result = <Occurrence>[];
  for (final day in _seriesDays(e, f, t)) {
    EventException? ex;
    for (final x in exceptions) {
      if (x.eventId == e.id && dayOf(x.occurrenceDay) == day) {
        ex = x;
        break;
      }
    }
    if (ex != null && ex.cancelled) continue;
    final override = ex?.overrideContent;
    final content = override ?? e.content;
    if (!_overlaps(content, f, t)) continue;
    result.add(
      Occurrence(
        eventId: e.id,
        occurrenceDay: day,
        content: content,
        repeats: e.rule != null || e.rawRule != null,
        overridden: override != null,
      ),
    );
  }
  result.sort(_compare);
  return result;
}

/// [day] 를 원래 시작 날짜로 갖는 회차. 따로 옮긴 회차도 원래 날짜로 찾는다. 없거나 지운 회차면
/// null. 반복하지 않는 일정은 회차가 하나뿐이라 [day] 를 보지 않는다.
Occurrence? occurrenceOn(
  ScheduleEvent e,
  List<EventException> exceptions,
  DateTime day,
) {
  if (e.deletedAt != null) return null;
  final repeats = e.rule != null || e.rawRule != null;
  final d = dayOf(repeats ? day : e.content.start);
  final base = occurrencesOf(
    e,
    const [],
    d,
    _addDays(d, 1),
  ).where((o) => o.occurrenceDay == d).firstOrNull;
  final ex = exceptions
      .where((x) => x.eventId == e.id && dayOf(x.occurrenceDay) == d)
      .firstOrNull;
  if (base == null || ex == null) return base;
  if (ex.cancelled) return null;
  final override = ex.overrideContent;
  return override == null
      ? base
      : base.copyWith(content: override, overridden: true);
}

/// 시리즈가 만드는 회차의 "원래 시작 날짜" 들.
///
/// 규칙 펼치기(Task 12)는 여기서만 더한다. 지금은 규칙이 있든(읽을 수 없는
/// `rawRule` 포함) 없든 첫 회차 하나만 낸다. 예외로 옮겨진 회차가 범위에
/// 들 수 있으므로 범위로 미리 거르지 않는다 — 겹침 판단은 호출자가 한다.
List<DateTime> _seriesDays(ScheduleEvent e, DateTime from, DateTime to) {
  return [dayOf(e.content.start)];
}

/// 여러 일정 합치기 + 숨긴 분류 거르기는 호출자 몫. 정렬: start, 종일 먼저, 제목.
List<Occurrence> occurrencesIn(
  Iterable<ScheduleEvent> events,
  Map<String, List<EventException>> ex,
  DateTime from,
  DateTime to,
) {
  final all = <Occurrence>[
    for (final e in events) ...occurrencesOf(e, ex[e.id] ?? const [], from, to),
  ];
  all.sort(_compare);
  return all;
}

/// 회차가 걸치는 날들(달력 칸 배치용). 시각 있는 일정에서 end 가 자정 정각이면
/// 그날은 빼고, end == start 면 그날 하나.
List<DateTime> daysCovered(EventContent c) {
  final first = dayOf(c.start);
  var last = dayOf(c.end);
  if (!c.allDay && c.end.isAfter(c.start) && c.end == last) {
    last = _addDays(last, -1);
  }
  if (last.isBefore(first)) last = first;
  final days = <DateTime>[];
  for (var d = first; !d.isAfter(last); d = _addDays(d, 1)) {
    days.add(d);
  }
  return days;
}

/// 날짜별로 나눈 회차 — 며칠짜리는 걸친 날마다 든다. 날짜 순이고 하루 안의 순서는 [all] 그대로.
/// [from] 앞 · [to] 부터의 날은 뺀다.
Map<DateTime, List<Occurrence>> occurrencesByDay(
  Iterable<Occurrence> all, {
  DateTime? from,
  DateTime? to,
}) {
  final byDay = <DateTime, List<Occurrence>>{};
  for (final o in all) {
    for (final day in daysCovered(o.content)) {
      if (from != null && day.isBefore(from)) continue;
      if (to != null && !day.isBefore(to)) break;
      (byDay[day] ??= []).add(o);
    }
  }
  final days = byDay.keys.toList()..sort();
  return {for (final d in days) d: byDay[d]!};
}

bool _overlaps(EventContent c, DateTime from, DateTime to) {
  final days = daysCovered(c);
  return days.first.isBefore(to) && !days.last.isBefore(from);
}

int _compare(Occurrence a, Occurrence b) {
  final s = a.content.start.compareTo(b.content.start);
  if (s != 0) return s;
  if (a.content.allDay != b.content.allDay) return a.content.allDay ? -1 : 1;
  return a.content.title.compareTo(b.content.title);
}

import 'dart:math';

import '../entity/event_exception.dart';
import '../entity/occurrence.dart';
import '../entity/recurrence.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';

/// 한 번에 펼칠 수 있는 최대 일수(스펙 §6.1).
const maxExpandDays = 400;

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// [from, to) 날짜 범위와 겹치는 회차, 시작 순. to - from ≤ 400일(넘으면 ArgumentError).
///
/// 날짜 계산은 모두 달력 산술이라 DST 날에도 날짜가 밀리지 않는다. 범위 앞에서 시작해 걸친
/// 회차도 든다.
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

  final byDay = _exceptionsByDay(e, exceptions);
  final first = dayNumber(f);
  final end = dayNumber(t);
  final days = seriesDays(e, first - _spanDays(e.content), end).toSet();
  // 따로 고친 회차는 밖에서 범위 안으로 옮겨 왔을 수 있다 — 그날이 시리즈의 날일 때만.
  for (final MapEntry(key: day, value: x) in byDay.entries) {
    if (x.overrideContent != null && isSeriesDay(e, day)) days.add(day);
  }

  final result = <Occurrence>[];
  for (final day in days) {
    final o = _occurrence(e, day, byDay[day]);
    if (o != null && _overlaps(o.content, f, t)) result.add(o);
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
  final d = dayNumber(_repeats(e) ? day : e.content.start);
  if (!isSeriesDay(e, d)) return null;
  return _occurrence(e, d, _exceptionsByDay(e, exceptions)[d]);
}

/// [day] 부터는 회차가 없는지(지운 회차 · 옮긴 회차는 보지 않는다).
bool seriesEndedBefore(ScheduleEvent e, DateTime day) {
  final start = dayNumber(e.content.start);
  final last = dayNumber(day) - 1;
  final rule = e.rule;
  if (start > last) return false;
  if (rule == null) return true;
  final until = rule.until;
  return until != null && dayNumber(until) <= last ||
      _countEnd(rule, start, last) != null;
}

bool _repeats(ScheduleEvent e) => e.rule != null || e.rawRule != null;

/// [e] 의 예외를 원래 날짜([dayNumber])로.
Map<int, EventException> _exceptionsByDay(
  ScheduleEvent e,
  List<EventException> exceptions,
) => {
  for (final x in exceptions)
    if (x.eventId == e.id) dayNumber(x.occurrenceDay): x,
};

/// 시리즈의 날 [day] 의 회차. 지운 회차면 null.
Occurrence? _occurrence(ScheduleEvent e, int day, EventException? x) {
  if (x != null && x.cancelled) return null;
  final override = x?.overrideContent;
  return Occurrence(
    eventId: e.id,
    occurrenceDay: dayFromNumber(day),
    content: override ?? shiftDays(e.content, day - dayNumber(e.content.start)),
    repeats: _repeats(e),
    overridden: override != null,
  );
}

/// [day]([dayNumber])가 시리즈가 만드는 회차의 날인지. 지운 회차도 센다.
bool isSeriesDay(ScheduleEvent e, int day) =>
    seriesDays(e, day, day + 1).isNotEmpty;

/// [day] 와 같거나 뒤의 첫 회차의 원래 시작 날짜, 없으면 앞의 마지막. 지운 회차는 뺀다 — 보이는 것이
/// 없으면 시작 날.
DateTime nearestSeriesDay(
  ScheduleEvent e,
  List<EventException> exceptions,
  DateTime day,
) {
  final byDay = _exceptionsByDay(e, exceptions);
  bool visible(int d) => !(byDay[d]?.cancelled ?? false);
  final start = dayNumber(e.content.start);
  final d = max(dayNumber(day), start);
  return dayFromNumber(
    seriesDays(e, d, endOfWallClock).where(visible).firstOrNull ??
        seriesDays(e, start, d).where(visible).lastOrNull ??
        start,
  );
}

/// 시리즈가 만드는 회차의 "원래 시작 날짜"([dayNumber]) 가운데 [from, to) 의 것, 날짜 순.
///
/// 첫 회차는 규칙과 맞지 않아도 늘 시작 날짜다. 읽을 수 없는 규칙(`rawRule`)은 첫 회차뿐이다.
Iterable<int> seriesDays(ScheduleEvent e, int from, int to) sync* {
  final start = dayNumber(e.content.start);
  if (from <= start && start < to) yield start;
  final rule = e.rule;
  if (rule == null) return;
  var last = to - 1;
  if (rule.until case final until?) last = min(last, dayNumber(until));
  if (rule.count != null) last = _countEnd(rule, start, last) ?? last;
  yield* _ruleDays(rule, start, from, last);
}

/// [start] 에 맞춘 [cycleDays] 가운데 [start] 뒤의 것.
Iterable<int> _ruleDays(Recurrence rule, int start, int from, int last) =>
    cycleDays(rule, start, max(from, start + 1), last);

/// [anchor]([dayNumber])가 든 주기에 맞춘 [rule] 의 날 가운데 [from] 부터 [last] 까지(포함), 날짜 순.
/// 앞뒤로 끝이 없다 — [anchor] 앞의 날도 주고 `UNTIL` · `COUNT` 는 보지 않는다. [from] 이 든 주기로
/// 건너뛴다.
Iterable<int> cycleDays(Recurrence rule, int anchor, int from, int last) sync* {
  if (from > last) return;
  // 나머지(%)는 늘 0 이상이라 앵커 앞에서도 내림이 된다.
  int cycleOf(int n, int base, int period) => n - (n - base) % period;
  switch (rule.freq) {
    case RecurFreq.daily || RecurFreq.weekly:
      final (:base, :period, :offsets) = _cycle(rule, anchor);
      for (
        var cycle = cycleOf(from, base, period);
        cycle <= last;
        cycle += period
      ) {
        for (final o in offsets) {
          final day = cycle + o;
          if (from <= day && day <= last) yield day;
        }
      }
    case RecurFreq.monthly || RecurFreq.yearly:
      final a = _utcDay(anchor);
      final by = switch (rule) {
        Recurrence(freq: RecurFreq.monthly, :final monthly?) => monthly,
        _ => MonthlyBy.day(a.day),
      };
      final step = rule.interval * (rule.freq == RecurFreq.yearly ? 12 : 1);
      final lastMonth = _monthNumber(_utcDay(last));
      for (
        var m = cycleOf(_monthNumber(_utcDay(from)), _monthNumber(a), step);
        m <= lastMonth;
        m += step
      ) {
        final (year, month) = (m ~/ 12, m % 12 + 1);
        final d = monthlyDay(by, year, month);
        if (d == null) continue; // 없는 날은 건너뛴다.
        final day = dayNumber(DateTime.utc(year, month, d));
        if (from <= day && day <= last) yield day;
      }
  }
}

/// `COUNT` 의 마지막 회차. [limit] 뒤면 null. 시작이 첫 회차이고 지운 회차도 센다.
int? _countEnd(Recurrence rule, int start, int limit) {
  final count = rule.count;
  if (count == null) return null;
  if (count <= 1) return start <= limit ? start : null;
  var rest = count - 1;
  switch (rule.freq) {
    case RecurFreq.daily || RecurFreq.weekly:
      final (:base, :period, :offsets) = _cycle(rule, start);
      // 시작이 든 주기에 남은 날 뒤로는 주기마다 같은 수다.
      final head = [
        for (final o in offsets)
          if (base + o > start) base + o,
      ];
      var day = 0;
      if (rest <= head.length) {
        day = head[rest - 1];
      } else {
        rest -= head.length + 1;
        final cycles = 1 + rest ~/ offsets.length;
        if (cycles > (limit - base) ~/ period) return null;
        day = base + cycles * period + offsets[rest % offsets.length];
      }
      return day <= limit ? day : null;
    case RecurFreq.monthly || RecurFreq.yearly:
      for (final day in _ruleDays(rule, start, start + 1, limit)) {
        if (--rest == 0) return day;
      }
      return null;
  }
}

/// 매일 · 매주 규칙의 되풀이 — [base] 부터 [period] 일마다 [offsets] 번째 날들. 매주는 시작이 든
/// 주(`WKST`)가 첫 주기다.
({int base, int period, List<int> offsets}) _cycle(Recurrence rule, int start) {
  if (rule.freq == RecurFreq.daily) {
    return (base: start, period: rule.interval, offsets: const [0]);
  }
  final weekday = _utcDay(start).weekday;
  int offset(int day) => (day - rule.weekStart) % DateTime.daysPerWeek;
  return (
    base: start - offset(weekday),
    period: rule.interval * DateTime.daysPerWeek,
    offsets: rule.weekdays.isEmpty
        ? [offset(weekday)]
        : (rule.weekdays.map(offset).toList()..sort()),
  );
}

DateTime _utcDay(int n) => DateTime.utc(1970, 1, 1 + n);

int _monthNumber(DateTime d) => d.year * 12 + d.month - 1;

/// 여러 일정 합치기 + 숨긴 분류 거르기는 호출자 몫. 정렬: start, 종일 먼저, 제목, 일정 id, 회차 날짜.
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
  final (first, last) = _coveredRange(c);
  return [for (var d = first; !d.isAfter(last); d = _addDays(d, 1)) d];
}

(DateTime first, DateTime last) _coveredRange(EventContent c) {
  final first = dayOf(c.start);
  var last = dayOf(c.end);
  if (!c.allDay && c.end.isAfter(c.start) && c.end == last) {
    last = _addDays(last, -1);
  }
  return (first, last.isBefore(first) ? first : last);
}

/// 첫날에서 마지막 날까지의 날수(하루짜리는 0).
int _spanDays(EventContent c) {
  final (first, last) = _coveredRange(c);
  return dayNumber(last) - dayNumber(first);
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
    final (first, last) = _coveredRange(o.content);
    for (
      var day = from != null && first.isBefore(from) ? dayOf(from) : first;
      !day.isAfter(last) && (to == null || day.isBefore(to));
      day = _addDays(day, 1)
    ) {
      (byDay[day] ??= []).add(o);
    }
  }
  final days = byDay.keys.toList()..sort();
  return {for (final d in days) d: byDay[d]!};
}

bool _overlaps(EventContent c, DateTime from, DateTime to) {
  final (first, last) = _coveredRange(c);
  return first.isBefore(to) && !last.isBefore(from);
}

int _compare(Occurrence a, Occurrence b) {
  final s = a.content.start.compareTo(b.content.start);
  if (s != 0) return s;
  if (a.content.allDay != b.content.allDay) return a.content.allDay ? -1 : 1;
  final title = a.content.title.compareTo(b.content.title);
  if (title != 0) return title;
  final id = a.eventId.compareTo(b.eventId);
  return id != 0 ? id : a.occurrenceDay.compareTo(b.occurrenceDay);
}

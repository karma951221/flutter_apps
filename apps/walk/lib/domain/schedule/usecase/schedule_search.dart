import 'dart:math';

import '../entity/event_exception.dart';
import '../entity/occurrence.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';
import 'occurrences.dart';

/// [query] 낱말이 모두 들어 있는 일정(휴지통 제외), 입력 순서대로.
///
/// 대소문자를 가리지 않고 앞뒤 공백을 다듬는다. 낱말이 여럿이면 모두 같은 내용(시리즈의 내용 또는
/// 따로 고친 한 회차의 내용) 안에 — 제목 · 메모 · 장소 어느 칸이든 — 있어야 한다. 따로 고친 회차는
/// [exceptions] 에 있고, 지운 회차나 시리즈의 날이 아니게 된 날의 것은 세지 않는다. 분류가 숨겨져
/// 있어도 찾는다.
List<ScheduleEvent> searchEvents(
  Iterable<ScheduleEvent> events,
  Map<String, List<EventException>> exceptions,
  String query,
) {
  final terms = _terms(query);
  if (terms.isEmpty) return const [];
  return [
    for (final e in events)
      if (e.deletedAt == null &&
          (_matches(e.content, terms) ||
              _matchingOverrides(
                e,
                exceptions[e.id] ?? const [],
                terms,
              ).isNotEmpty))
        e,
  ];
}

/// [searchEvents] 의 결과를 한 일정에 한 줄(회차 하나)로. 보이는 회차가 없는 일정은 뺀다.
///
/// 줄이 되는 회차는 일치하는 회차 가운데 [now] 부터의 다음 것, 없으면 마지막 것이다. 일치가 따로 고친
/// 회차에만 있으면 그 회차(고친 내용)다. 순서는 다가오는 것이 날짜 순, 그다음 지난 것이 최신순.
List<Occurrence> searchOccurrences(
  Iterable<ScheduleEvent> events,
  Map<String, List<EventException>> exceptions,
  String query,
  DateTime now,
) {
  final terms = _terms(query);
  final upcoming = <Occurrence>[];
  final past = <Occurrence>[];
  for (final e in searchEvents(events, exceptions, query)) {
    final o = _representative(e, exceptions[e.id] ?? const [], terms, now);
    if (o == null) continue;
    (_endsAfter(o.content, now) ? upcoming : past).add(o);
  }
  upcoming.sort(_byStart);
  past.sort((a, b) => _byStart(b, a));
  return [...upcoming, ...past];
}

int _byStart(Occurrence a, Occurrence b) {
  final s = a.content.start.compareTo(b.content.start);
  if (s != 0) return s;
  final t = a.content.title.compareTo(b.content.title);
  return t != 0 ? t : a.eventId.compareTo(b.eventId);
}

List<String> _terms(String query) {
  final q = query.trim().toLowerCase();
  return q.isEmpty ? const [] : q.split(RegExp(r'\s+'));
}

bool _matches(EventContent c, List<String> terms) {
  final text = '${c.title}\n${c.note}\n${c.place}'.toLowerCase();
  return terms.every(text.contains);
}

/// 일치하는, 유효한 따로 고친 회차들의 예외.
List<EventException> _matchingOverrides(
  ScheduleEvent e,
  List<EventException> exceptions,
  List<String> terms,
) => [
  for (final x in exceptions)
    if (x.eventId == e.id &&
        !x.cancelled &&
        x.overrideContent != null &&
        _matches(x.overrideContent!, terms) &&
        isSeriesDay(e, dayNumber(x.occurrenceDay)))
      x,
];

/// 아직 끝나지 않았다(종일의 `end` 는 마지막 날 포함).
bool _endsAfter(EventContent c, DateTime now) =>
    (c.allDay ? addDays(dayOf(c.end), 1) : c.end).isAfter(now);

Occurrence? _representative(
  ScheduleEvent e,
  List<EventException> exceptions,
  List<String> terms,
  DateTime now,
) {
  final overrides = [
    for (final x in _matchingOverrides(e, exceptions, terms))
      ?occurrenceOn(e, exceptions, x.occurrenceDay),
  ];
  final base = _matches(e.content, terms);
  // 시리즈의 기본 내용을 따르는 회차(따로 고치거나 지운 날은 뺀다 — 고친 것은 위 [overrides]).
  final plain = base ? _PlainDays(e, exceptions) : null;

  // 다음 것: 따로 고친 후보와 기본 회차 가운데 가장 이른 것.
  final next = [
    ...overrides.where((o) => _endsAfter(o.content, now)),
    ?plain?.firstEndingAfter(now),
  ]..sort(_byStart);
  if (next.isNotEmpty) return next.first;

  final last = [...overrides, ?plain?.last(now)]..sort(_byStart);
  return last.lastOrNull;
}

/// 시리즈 [e] 의 날 가운데 기본 내용 그대로인 회차들. 날을 게으르게([seriesDays]) 걸으므로 한 회차를
/// 찾는 데 시리즈 길이가 들지 않는다.
class _PlainDays {
  _PlainDays(this._e, List<EventException> exceptions)
    : _special = {
        for (final x in exceptions)
          if (x.eventId == _e.id && (x.cancelled || x.overrideContent != null))
            dayNumber(x.occurrenceDay),
      };

  final ScheduleEvent _e;

  /// 지웠거나 따로 고친 날([dayNumber]).
  final Set<int> _special;

  late final int _start = dayNumber(_e.content.start);

  Occurrence _at(int day) => Occurrence(
    eventId: _e.id,
    occurrenceDay: dayFromNumber(day),
    content: shiftDays(_e.content, day - _start),
    repeats: _e.rule != null || _e.rawRule != null,
    overridden: false,
  );

  Iterable<int> _days(int from, int to) =>
      seriesDays(_e, from, to).where((d) => !_special.contains(d));

  /// [now] 에도 안 끝난 첫 회차. 진행 중인 여러 날 회차도 든다.
  Occurrence? firstEndingAfter(DateTime now) {
    final (first, last) = coveredRange(_e.content);
    final from = dayNumber(now) - (dayNumber(last) - dayNumber(first));
    for (final d in _days(max(from, _start), endOfWallClock)) {
      final o = _at(d);
      if (_endsAfter(o.content, now)) return o;
    }
    return null;
  }

  /// 마지막 회차 — [firstEndingAfter] 가 없을 때 쓴다(모든 회차가 지났다).
  Occurrence? last(DateTime now) {
    final d = _days(_start, dayNumber(now) + 1).lastOrNull;
    return d == null ? null : _at(d);
  }
}

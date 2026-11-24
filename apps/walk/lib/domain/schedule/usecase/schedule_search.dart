import '../entity/event_exception.dart';
import '../entity/occurrence.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';
import 'occurrences.dart';

/// 한 번의 검색이 시리즈 하나에 펼쳐 볼 구간 수의 끝(구간당 [maxExpandDays]일, 약 110년).
/// 끝없는 시리즈가 이것을 넘도록 찾지 못하는 일은 없지만 멈춤을 보장하는 안전망이다.
const _maxWindows = 100;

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
  bool matches(Occurrence o) => _matches(o.content, terms);
  final overrides = [
    for (final x in _matchingOverrides(e, exceptions, terms))
      ?occurrenceOn(e, exceptions, x.occurrenceDay),
  ];
  final base = _matches(e.content, terms);

  // 다음 것: 따로 고친 후보와 시리즈를 펼쳐 찾은 것 가운데 가장 이른 것.
  final next = [
    ...overrides.where((o) => _endsAfter(o.content, now)),
    ?(base ? _firstMatch(e, exceptions, now, matches) : null),
  ]..sort(_byStart);
  if (next.isNotEmpty) return next.first;

  final last = [
    ...overrides,
    ?(base ? _lastMatch(e, exceptions, now, matches) : null),
  ]..sort(_byStart);
  return last.lastOrNull;
}

/// [now] 이후에도 안 끝난 첫 회차 가운데 [matches] 인 것. 구간을 [maxExpandDays]일씩 펼쳐 간다.
Occurrence? _firstMatch(
  ScheduleEvent e,
  List<EventException> exceptions,
  DateTime now,
  bool Function(Occurrence) matches,
) {
  var from = dayOf(now);
  for (var i = 0; i < _maxWindows; i++) {
    if (seriesEndedBefore(e, from) || dayNumber(from) >= endOfWallClock) {
      return null;
    }
    final to = addDays(from, maxExpandDays);
    for (final o in occurrencesOf(e, exceptions, from, to)) {
      if (_endsAfter(o.content, now) && matches(o)) return o;
    }
    from = to;
  }
  return null;
}

/// [now] 까지의 마지막 회차 가운데 [matches] 인 것. 구간을 뒤로 [maxExpandDays]일씩 가며 시리즈의
/// 시작까지만 본다.
Occurrence? _lastMatch(
  ScheduleEvent e,
  List<EventException> exceptions,
  DateTime now,
  bool Function(Occurrence) matches,
) {
  final first = dayOf(e.content.start);
  var to = addDays(dayOf(now), 1);
  for (var i = 0; i < _maxWindows * 4 && to.isAfter(first); i++) {
    final from = addDays(to, -maxExpandDays);
    final found = occurrencesOf(e, exceptions, from, to).where(matches).toList()
      ..sort(_byStart);
    if (found.isNotEmpty) return found.last;
    to = from;
  }
  return null;
}

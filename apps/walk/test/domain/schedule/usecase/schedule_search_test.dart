import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/domain/schedule/usecase/occurrences.dart';
import 'package:walk/domain/schedule/usecase/schedule_search.dart';

import '../../../support/schedule_fakes.dart';

final _now = DateTime(2026, 11, 25, 12);

EventContent _c({
  String title = '회의',
  String note = '',
  String place = '',
  bool allDay = false,
  required DateTime start,
  DateTime? end,
}) => eventContent(
  title: title,
  place: place,
  allDay: allDay,
  start: start,
  end: end,
).copyWith(note: note);

EventException _override(String id, DateTime day, EventContent c) =>
    EventException(
      eventId: id,
      occurrenceDay: day,
      cancelled: false,
      overrideContent: c,
      updatedAt: DateTime(2026),
    );

EventException _cancel(String id, DateTime day) => EventException(
  eventId: id,
  occurrenceDay: day,
  cancelled: true,
  updatedAt: DateTime(2026),
);

/// 옛 구현(400일 구간을 통째로 펼치는)을 그대로 옮긴 기준 — 새 구현과 같은 답을 내야 한다.
List<Occurrence> _oracle(
  List<ScheduleEvent> events,
  Map<String, List<EventException>> exceptions,
  String query,
  DateTime now,
) {
  final terms = query.trim().toLowerCase().split(RegExp(r'\s+'));
  bool text(EventContent c) {
    final t = '${c.title}\n${c.note}\n${c.place}'.toLowerCase();
    return terms.every(t.contains);
  }

  bool endsAfter(EventContent c) =>
      (c.allDay ? addDays(dayOf(c.end), 1) : c.end).isAfter(now);
  int byStart(Occurrence a, Occurrence b) {
    final s = a.content.start.compareTo(b.content.start);
    if (s != 0) return s;
    final t = a.content.title.compareTo(b.content.title);
    return t != 0 ? t : a.eventId.compareTo(b.eventId);
  }

  Occurrence? representative(ScheduleEvent e, List<EventException> ex) {
    bool matches(Occurrence o) => text(o.content);
    final overrides = [
      for (final x in ex)
        if (!x.cancelled &&
            x.overrideContent != null &&
            text(x.overrideContent!) &&
            isSeriesDay(e, dayNumber(x.occurrenceDay)))
          ?occurrenceOn(e, ex, x.occurrenceDay),
    ];
    final base = text(e.content);
    Occurrence? first() {
      var from = dayOf(now);
      for (var i = 0; i < 100; i++) {
        if (seriesEndedBefore(e, from)) return null;
        final to = addDays(from, maxExpandDays);
        for (final o in occurrencesOf(e, ex, from, to)) {
          if (endsAfter(o.content) && matches(o)) return o;
        }
        from = to;
      }
      return null;
    }

    Occurrence? last() {
      final start = dayOf(e.content.start);
      var to = addDays(dayOf(now), 1);
      for (var i = 0; i < 400 && to.isAfter(start); i++) {
        final from = addDays(to, -maxExpandDays);
        final found = occurrencesOf(e, ex, from, to).where(matches).toList()
          ..sort(byStart);
        if (found.isNotEmpty) return found.last;
        to = from;
      }
      return null;
    }

    final next = [
      ...overrides.where((o) => endsAfter(o.content)),
      ?(base ? first() : null),
    ]..sort(byStart);
    if (next.isNotEmpty) return next.first;
    return ([...overrides, ?(base ? last() : null)]..sort(byStart)).lastOrNull;
  }

  final upcoming = <Occurrence>[];
  final past = <Occurrence>[];
  for (final e in searchEvents(events, exceptions, query)) {
    final o = representative(e, exceptions[e.id] ?? const []);
    if (o == null) continue;
    (endsAfter(o.content) ? upcoming : past).add(o);
  }
  upcoming.sort(byStart);
  past.sort((a, b) => byStart(b, a));
  return [...upcoming, ...past];
}

List<String> _ids(Iterable<ScheduleEvent> es) => [for (final e in es) e.id];

void main() {
  group('searchEvents', () {
    final events = [
      scheduleEvent(
        _c(title: '치과', note: '스케일링 예약', place: '강남', start: _now),
        id: 'dentist',
      ),
      scheduleEvent(
        _c(title: '점심', start: _now),
        id: 'lunch',
      ),
    ];

    test('제목 · 메모 · 장소에서 찾는다', () {
      expect(_ids(searchEvents(events, {}, '치과')), ['dentist']);
      expect(_ids(searchEvents(events, {}, '스케일링')), ['dentist']);
      expect(_ids(searchEvents(events, {}, '강남')), ['dentist']);
    });

    test('빈 검색어는 빈 결과', () {
      expect(searchEvents(events, {}, ''), isEmpty);
      expect(searchEvents(events, {}, '   '), isEmpty);
    });

    test('대소문자를 가리지 않고 앞뒤 공백을 다듬는다', () {
      final en = [scheduleEvent(_c(title: 'Team Sync', start: _now))];
      expect(searchEvents(en, {}, '  team sync ').length, 1);
      expect(searchEvents(en, {}, 'TEAM').length, 1);
    });

    test('여러 낱말은 모두 한 일정 안에(칸은 달라도) 있어야 한다', () {
      expect(_ids(searchEvents(events, {}, '치과 강남')), ['dentist']);
      expect(_ids(searchEvents(events, {}, '강남 스케일링')), ['dentist']);
      expect(searchEvents(events, {}, '치과 점심'), isEmpty);
    });

    test('휴지통 일정은 뺀다', () {
      final trashed = [
        scheduleEvent(
          _c(title: '치과', start: _now),
          deletedAt: DateTime(2026, 11, 1),
        ),
      ];
      expect(searchEvents(trashed, {}, '치과'), isEmpty);
    });

    test('덮어쓴 회차의 글도 대상이다', () {
      final day = DateTime(2026, 11, 25);
      final series = scheduleEvent(
        _c(title: '운동', start: _now),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      final ex = {
        'e': [_override('e', day, _c(title: '병원 검진', start: _now))],
      };
      expect(_ids(searchEvents([series], ex, '검진')), ['e']);
      expect(_ids(searchEvents([series], ex, '운동')), ['e']);
    });

    test('덮어쓴 회차의 메모 · 장소도 대상이다', () {
      final day = DateTime(2026, 11, 26);
      final series = scheduleEvent(
        _c(title: '운동', start: _now),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      final ex = {
        'e': [
          _override(
            'e',
            day,
            _c(title: '운동', note: '준비물 수건', place: '체육관', start: _now),
          ),
        ],
      };
      expect(searchEvents([series], ex, '수건').length, 1);
      expect(searchEvents([series], ex, '체육관').length, 1);
    });

    test('지운 회차의 글은 세지 않는다', () {
      final day = DateTime(2026, 11, 25);
      final series = scheduleEvent(
        _c(title: '운동', start: _now),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      final ex = {
        'e': [
          EventException(
            eventId: 'e',
            occurrenceDay: day,
            cancelled: true,
            overrideContent: _c(title: '검진', start: _now),
            updatedAt: DateTime(2026),
          ),
        ],
      };
      expect(searchEvents([series], ex, '검진'), isEmpty);
    });

    test('회차가 아니게 된 날의 덮어쓰기는 세지 않는다', () {
      // 매주 수요일(11/25) 시리즈 — 11/26 은 회차가 아니다.
      final series = scheduleEvent(
        _c(title: '운동', start: _now),
        rule: const Recurrence(
          freq: RecurFreq.weekly,
          weekdays: {DateTime.wednesday},
        ),
      );
      final ex = {
        'e': [
          _override(
            'e',
            DateTime(2026, 11, 26),
            _c(title: '검진', start: DateTime(2026, 11, 26, 12)),
          ),
        ],
      };
      expect(searchEvents([series], ex, '검진'), isEmpty);
    });

    test('다른 일정의 덮어쓰기는 세지 않는다', () {
      final series = scheduleEvent(
        _c(title: '운동', start: _now),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      final ex = {
        'other': [
          _override(
            'other',
            DateTime(2026, 11, 25),
            _c(title: '검진', start: _now),
          ),
        ],
      };
      expect(searchEvents([series], ex, '검진'), isEmpty);
    });
  });

  group('searchOccurrences', () {
    test('홑 일정은 그 회차 하나', () {
      final e = scheduleEvent(_c(title: '치과', start: DateTime(2026, 12, 1, 9)));
      final r = searchOccurrences([e], {}, '치과', _now);
      expect(r.length, 1);
      expect(r.single.content.title, '치과');
      expect(r.single.repeats, isFalse);
    });

    test('반복 시리즈는 한 줄 — 지금부터의 다음 회차', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2026, 11, 1, 9)),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      final r = searchOccurrences([e], {}, '운동', _now);
      expect(r.length, 1);
      expect(r.single.occurrenceDay, DateTime(2026, 11, 26));
      expect(r.single.repeats, isTrue);
    });

    test('오늘 이미 끝난 회차는 건너뛰고, 아직 안 끝난 회차는 다음이다', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2026, 11, 1, 9)),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      // 11/25 9~10시는 12시 기준 끝남 → 11/26.
      expect(
        searchOccurrences([e], {}, '운동', _now).single.occurrenceDay,
        DateTime(2026, 11, 26),
      );
      // 11시 기준이면 오늘 9~10시도 끝남, 8시 기준이면 오늘.
      expect(
        searchOccurrences(
          [e],
          {},
          '운동',
          DateTime(2026, 11, 25, 9, 30),
        ).single.occurrenceDay,
        DateTime(2026, 11, 25),
      );
    });

    test('지운 다음 회차는 건너뛴다', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2026, 11, 1, 9)),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      final ex = {
        'e': [_cancel('e', DateTime(2026, 11, 26))],
      };
      expect(
        searchOccurrences([e], ex, '운동', _now).single.occurrenceDay,
        DateTime(2026, 11, 27),
      );
    });

    test('끝난 시리즈는 마지막 회차', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2026, 11, 1, 9)),
        rule: Recurrence(freq: RecurFreq.daily, until: DateTime(2026, 11, 10)),
      );
      expect(
        searchOccurrences([e], {}, '운동', _now).single.occurrenceDay,
        DateTime(2026, 11, 10),
      );
    });

    test('COUNT 로 끝난 오래된 시리즈도 마지막 회차를 찾는다', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2010, 1, 1, 9)),
        rule: const Recurrence(freq: RecurFreq.weekly, count: 3),
      );
      expect(
        searchOccurrences([e], {}, '운동', _now).single.occurrenceDay,
        DateTime(2010, 1, 15),
      );
    });

    test('끝난 시리즈의 마지막 회차가 지워졌으면 그 앞', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2026, 11, 1, 9)),
        rule: Recurrence(freq: RecurFreq.daily, until: DateTime(2026, 11, 10)),
      );
      final ex = {
        'e': [_cancel('e', DateTime(2026, 11, 10))],
      };
      expect(
        searchOccurrences([e], ex, '운동', _now).single.occurrenceDay,
        DateTime(2026, 11, 9),
      );
    });

    test('보이는 회차가 하나도 없으면 싣지 않는다', () {
      final e = scheduleEvent(_c(title: '치과', start: DateTime(2026, 12, 1, 9)));
      final ex = {
        'e': [_cancel('e', DateTime(2026, 12, 1))],
      };
      expect(searchOccurrences([e], ex, '치과', _now), isEmpty);
    });

    test('끝없는 시리즈도 멈춘다', () {
      final e = scheduleEvent(
        _c(title: '생일', start: DateTime(2024, 2, 29, 9)),
        rule: const Recurrence(freq: RecurFreq.yearly),
      );
      final r = searchOccurrences([e], {}, '생일', _now);
      expect(r.single.occurrenceDay, DateTime(2028, 2, 29));
    });

    test('일치가 덮어쓴 회차에만 있으면 그 회차를 보인다(고친 내용으로)', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2026, 11, 1, 9)),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      final ex = {
        'e': [
          _override(
            'e',
            DateTime(2026, 12, 5),
            _c(title: '병원 검진', start: DateTime(2026, 12, 5, 15)),
          ),
        ],
      };
      final r = searchOccurrences([e], ex, '검진', _now).single;
      expect(r.occurrenceDay, DateTime(2026, 12, 5));
      expect(r.content.title, '병원 검진');
      expect(r.overridden, isTrue);
    });

    test('덮어쓴 회차가 여럿이면 다음 것, 모두 지났으면 마지막 것', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2026, 11, 1, 9)),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      EventException o(int day) => _override(
        'e',
        DateTime(2026, 11, day),
        _c(title: '검진', start: DateTime(2026, 11, day, 15)),
      );
      expect(
        searchOccurrences(
          [e],
          {
            'e': [o(5), o(20), o(28), o(30)],
          },
          '검진',
          _now,
        ).single.occurrenceDay,
        DateTime(2026, 11, 28),
      );
      expect(
        searchOccurrences(
          [e],
          {
            'e': [o(5), o(20)],
          },
          '검진',
          _now,
        ).single.occurrenceDay,
        DateTime(2026, 11, 20),
      );
    });

    test('다른 날로 옮긴 회차는 원래 날짜로 연다', () {
      final e = scheduleEvent(
        _c(title: '운동', start: DateTime(2026, 11, 1, 9)),
        rule: const Recurrence(freq: RecurFreq.daily),
      );
      final ex = {
        'e': [
          _override(
            'e',
            DateTime(2026, 12, 5),
            _c(title: '검진', start: DateTime(2026, 12, 8, 15)),
          ),
        ],
      };
      final r = searchOccurrences([e], ex, '검진', _now).single;
      expect(r.occurrenceDay, DateTime(2026, 12, 5));
      expect(r.content.start, DateTime(2026, 12, 8, 15));
    });

    test('순서 — 다가오는 것은 날짜 순, 그다음 지난 것은 최신순', () {
      ScheduleEvent at(String id, DateTime start) => scheduleEvent(
        _c(title: '모임', start: start),
        id: id,
      );
      final r = searchOccurrences(
        [
          at('past-old', DateTime(2026, 1, 1, 9)),
          at('later', DateTime(2026, 12, 20, 9)),
          at('past-new', DateTime(2026, 11, 20, 9)),
          at('soon', DateTime(2026, 11, 26, 9)),
        ],
        {},
        '모임',
        _now,
      );
      expect(
        [for (final o in r) o.eventId],
        ['soon', 'later', 'past-new', 'past-old'],
      );
    });

    test('종일 일정은 오늘 안이면 다가오는 것', () {
      final e = scheduleEvent(
        _c(title: '휴가', allDay: true, start: DateTime(2026, 11, 25)),
        id: 'today',
      );
      final past = scheduleEvent(
        _c(title: '휴가', allDay: true, start: DateTime(2026, 11, 24)),
        id: 'yesterday',
      );
      final r = searchOccurrences([past, e], {}, '휴가', _now);
      expect([for (final o in r) o.eventId], ['today', 'yesterday']);
    });

    test('빈 검색어 · 휴지통 · 숨은 분류', () {
      final hidden =
          scheduleEvent(
            _c(title: '치과', start: DateTime(2026, 12, 1, 9)),
            id: 'hidden',
          ).copyWith(
            content: _c(
              title: '치과',
              start: DateTime(2026, 12, 1, 9),
            ).copyWith(categoryId: 'secret'),
          );
      final trashed = scheduleEvent(
        _c(title: '치과', start: DateTime(2026, 12, 1, 9)),
        id: 'trash',
        deletedAt: DateTime(2026, 11, 1),
      );
      expect(searchOccurrences([hidden], {}, '', _now), isEmpty);
      expect(
        [
          for (final o in searchOccurrences([hidden, trashed], {}, '치과', _now))
            o.eventId,
        ],
        ['hidden'],
      );
    });
  });

  group('기준 구현과 같은 답', () {
    List<(String, DateTime, DateTime, String)> shape(List<Occurrence> l) => [
      for (final o in l)
        (o.eventId, o.occurrenceDay, o.content.start, o.content.title),
    ];

    test('무작위 일정 · 예외 · 시각', () {
      final rnd = Random(16);
      for (var round = 0; round < 300; round++) {
        final events = <ScheduleEvent>[];
        final exceptions = <String, List<EventException>>{};
        final now = DateTime(
          2026,
          11,
          25,
          12,
        ).add(Duration(days: rnd.nextInt(60) - 30, hours: rnd.nextInt(24)));
        for (var i = 0; i < 1 + rnd.nextInt(4); i++) {
          final id = 'e$i';
          final start = DateTime(
            2026,
            11,
            25 + rnd.nextInt(120) - 90,
            rnd.nextInt(24),
            rnd.nextInt(2) * 30,
          );
          final allDay = rnd.nextInt(4) == 0;
          final days = rnd.nextInt(4) == 0 ? 1 + rnd.nextInt(4) : 0;
          final content = allDay
              ? eventContent(
                  title: rnd.nextBool() ? '회의' : '점심',
                  allDay: true,
                  start: DateTime(start.year, start.month, start.day),
                  end: DateTime(start.year, start.month, start.day + days),
                )
              : eventContent(
                  title: rnd.nextBool() ? '회의' : '점심',
                  start: start,
                  end: addDays(start, days).add(const Duration(hours: 1)),
                );
          final rule = switch (rnd.nextInt(6)) {
            0 => null,
            1 => Recurrence(
              freq: RecurFreq.daily,
              interval: 1 + rnd.nextInt(3),
              count: rnd.nextBool() ? 1 + rnd.nextInt(40) : null,
            ),
            2 => Recurrence(
              freq: RecurFreq.weekly,
              interval: 1 + rnd.nextInt(2),
              weekdays: {1 + rnd.nextInt(7), 1 + rnd.nextInt(7)},
              until: rnd.nextBool()
                  ? addDays(start, rnd.nextInt(90) - 10)
                  : null,
            ),
            3 => Recurrence(
              freq: RecurFreq.monthly,
              interval: 1 + rnd.nextInt(2),
              count: rnd.nextBool() ? 1 + rnd.nextInt(6) : null,
            ),
            4 => const Recurrence(freq: RecurFreq.yearly),
            _ => Recurrence(
              freq: RecurFreq.daily,
              until: addDays(start, rnd.nextInt(60) - 5),
            ),
          };
          events.add(
            scheduleEvent(
              content,
              id: id,
              rule: rule,
              deletedAt: rnd.nextInt(15) == 0 ? DateTime(2026) : null,
            ),
          );
          // 예외: 시리즈의 날 근처를 지우거나 고치거나 옮긴다.
          final list = <EventException>[];
          for (var k = 0; k < rnd.nextInt(8); k++) {
            final day = addDays(dayOf(start), rnd.nextInt(80) - 20);
            final kind = rnd.nextInt(3);
            final moved = addDays(day, rnd.nextInt(9) - 4);
            list.add(
              EventException(
                eventId: id,
                occurrenceDay: day,
                cancelled: kind == 0,
                overrideContent: kind == 0
                    ? null
                    : kind == 1
                    ? eventContent(
                        title: rnd.nextBool() ? '회의 바뀜' : '병원',
                        start: DateTime(day.year, day.month, day.day, 15),
                      )
                    : eventContent(
                        title: '회의 옮김',
                        start: DateTime(
                          moved.year,
                          moved.month,
                          moved.day,
                          8 + rnd.nextInt(10),
                        ),
                      ),
                updatedAt: DateTime(2026),
              ),
            );
          }
          exceptions[id] = list;
        }
        final query = ['회의', '점심', '병원', '회의 바뀜'][rnd.nextInt(4)];
        expect(
          shape(searchOccurrences(events, exceptions, query, now)),
          shape(_oracle(events, exceptions, query, now)),
          reason: 'round $round, $query, now $now',
        );
      }
    });

    test('진행 중인 여러 날 일정은 다가오는 것이다', () {
      final e = scheduleEvent(
        _c(
          title: '캠프',
          allDay: true,
          start: DateTime(2026, 11, 23),
          end: DateTime(2026, 11, 27),
        ),
        rule: const Recurrence(freq: RecurFreq.weekly),
      );
      final r = searchOccurrences([e], {}, '캠프', _now).single;
      expect(r.occurrenceDay, DateTime(2026, 11, 23));
    });

    test('300개 시리즈도 기준 구현보다 훨씬 빨리 찾는다', () {
      final events = [
        for (var i = 0; i < 300; i++)
          scheduleEvent(
            _c(title: '회의', start: DateTime(2026, 11, 1, 9)),
            id: 'e$i',
            rule: const Recurrence(freq: RecurFreq.daily),
          ),
      ];
      // 처음 도는 값은 JIT 예열이 섞이니 한 번 돌려 둔다.
      searchOccurrences(events, {}, '회의', _now);
      final sw = Stopwatch()..start();
      final r = searchOccurrences(events, {}, '회의', _now);
      final fast = sw.elapsedMicroseconds;
      sw.reset();
      final oracle = _oracle(events, {}, '회의', _now);
      final slow = sw.elapsedMicroseconds;
      expect(r, hasLength(300));
      expect(shape(r), shape(oracle));
      expect(fast * 5, lessThan(slow));
    });
  });
}

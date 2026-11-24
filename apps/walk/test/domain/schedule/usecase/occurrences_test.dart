import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/occurrences.dart';

EventContent content({
  String title = '일정',
  bool allDay = false,
  required DateTime start,
  required DateTime end,
}) => EventContent(
  categoryId: 'c',
  title: title,
  note: '',
  place: '',
  allDay: allDay,
  start: start,
  end: end,
  reminders: const [],
);

ScheduleEvent event(
  EventContent c, {
  String id = 'e',
  Recurrence? rule,
  String? rawRule,
  DateTime? deletedAt,
}) => ScheduleEvent(
  id: id,
  content: c,
  rule: rule,
  rawRule: rawRule,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  deletedAt: deletedAt,
);

void main() {
  final d24 = DateTime(2026, 11, 24);
  final d25 = DateTime(2026, 11, 25);
  final d26 = DateTime(2026, 11, 26);

  test('crosses midnight', () {
    final c = content(
      start: DateTime(2026, 11, 24, 23),
      end: DateTime(2026, 11, 25, 1),
    );
    expect(daysCovered(c), [d24, d25]);
    final r = occurrencesOf(event(c), const [], d25, d26);
    expect(r, hasLength(1));
    expect(r.single.occurrenceDay, d24);
  });

  test('ends exactly at midnight stays one day', () {
    final c = content(
      start: DateTime(2026, 11, 24, 22),
      end: DateTime(2026, 11, 25),
    );
    expect(daysCovered(c), [d24]);
    expect(occurrencesOf(event(c), const [], d25, d26), isEmpty);
  });

  test('multi-day all-day inclusive end', () {
    final c = content(allDay: true, start: d24, end: d26);
    expect(daysCovered(c), [d24, d25, d26]);
    expect(
      occurrencesOf(event(c), const [], d26, DateTime(2026, 11, 27)),
      hasLength(1),
    );
  });

  test('zero-length timed event', () {
    final c = content(
      start: DateTime(2026, 11, 24, 19),
      end: DateTime(2026, 11, 24, 19),
    );
    expect(daysCovered(c), [d24]);
    expect(occurrencesOf(event(c), const [], d24, d25), hasLength(1));
  });

  test('deleted event yields nothing', () {
    final c = content(allDay: true, start: d24, end: d24);
    expect(
      occurrencesOf(event(c, deletedAt: DateTime(2026)), const [], d24, d25),
      isEmpty,
    );
  });

  test('out of range yields nothing', () {
    final c = content(allDay: true, start: d24, end: d24);
    expect(occurrencesOf(event(c), const [], d25, d26), isEmpty);
    expect(
      occurrencesOf(event(c), const [], DateTime(2026, 11, 20), d24),
      isEmpty,
    );
  });

  test('range limit is 400 days, calendar-safe', () {
    final c = content(allDay: true, start: d24, end: d24);
    final from = DateTime(2026, 3, 1); // DST 를 낀 범위
    expect(
      () => occurrencesOf(event(c), const [], from, DateTime(2027, 4, 6)),
      throwsArgumentError,
    );
    expect(
      () => occurrencesOf(event(c), const [], from, DateTime(2027, 4, 5)),
      returnsNormally,
    );
  });

  test('rawRule only yields first occurrence', () {
    final c = content(allDay: true, start: d24, end: d24);
    final r = occurrencesOf(
      event(c, rawRule: 'FREQ=BOGUS'),
      const [],
      d24,
      DateTime(2027),
    );
    expect(r, hasLength(1));
    expect(r.single.repeats, isTrue);
  });

  test('rule event yields first occurrence only (until Task 12)', () {
    final c = content(allDay: true, start: d24, end: d24);
    final r = occurrencesOf(
      event(c, rule: const Recurrence(freq: RecurFreq.daily)),
      const [],
      d24,
      DateTime(2026, 12, 24),
    );
    expect(r, hasLength(1));
  });

  group('exceptions', () {
    final c = content(allDay: true, start: d24, end: d24);
    EventException ex({bool cancelled = false, EventContent? o}) =>
        EventException(
          eventId: 'e',
          occurrenceDay: d24,
          cancelled: cancelled,
          overrideContent: o,
          updatedAt: DateTime(2026),
        );

    test('cancelled removes the occurrence', () {
      expect(
        occurrencesOf(event(c, rawRule: 'x'), [ex(cancelled: true)], d24, d25),
        isEmpty,
      );
    });

    test('override replaces content and decides overlap by new dates', () {
      final o = content(title: '옮김', allDay: true, start: d26, end: d26);
      final e = event(c);
      expect(occurrencesOf(e, [ex(o: o)], d24, d25), isEmpty);
      final r = occurrencesOf(e, [ex(o: o)], d26, DateTime(2026, 11, 27));
      expect(r.single.content.title, '옮김');
      expect(r.single.overridden, isTrue);
      expect(r.single.occurrenceDay, d24);
    });
  });

  test('occurrencesIn sorts by start, all-day first, title', () {
    final a = event(
      content(
        title: 'b',
        start: DateTime(2026, 11, 24, 9),
        end: DateTime(2026, 11, 24, 10),
      ),
      id: 'a',
    );
    final b = event(
      content(title: 'z', allDay: true, start: d24, end: d24),
      id: 'b',
    );
    final c = event(
      content(
        title: 'a',
        start: DateTime(2026, 11, 24, 9),
        end: DateTime(2026, 11, 24, 10),
      ),
      id: 'c',
    );
    final r = occurrencesIn([a, b, c], const {}, d24, d25);
    expect(r.map((o) => o.eventId), ['b', 'c', 'a']);
  });

  group('occurrencesByDay', () {
    List<String> titles(List<Occurrence>? l) => [
      for (final o in l ?? const <Occurrence>[]) o.content.title,
    ];
    List<Occurrence> expand(List<EventContent> list) => occurrencesIn(
      [for (var i = 0; i < list.length; i++) event(list[i], id: 'e$i')],
      const {},
      DateTime(2026, 11),
      DateTime(2026, 12),
    );

    test('며칠짜리는 걸친 날마다, 순서는 그대로', () {
      final byDay = occurrencesByDay(
        expand([
          content(
            title: '회의',
            start: DateTime(2026, 11, 25, 9),
            end: DateTime(2026, 11, 25, 10),
          ),
          content(title: '워크숍', allDay: true, start: d24, end: d26),
        ]),
      );
      expect(byDay.keys, [d24, d25, d26]);
      expect(titles(byDay[d24]), ['워크숍']);
      expect(titles(byDay[d25]), ['워크숍', '회의']);
    });

    test('from · to 밖의 날은 뺀다', () {
      final byDay = occurrencesByDay(
        expand([content(title: '워크숍', allDay: true, start: d24, end: d26)]),
        from: d25,
        to: d26,
      );
      expect(byDay.keys, [d25]);
    });

    test('날짜 키는 날짜 순', () {
      final byDay = occurrencesByDay(
        expand([
          content(title: '긴 것', allDay: true, start: d24, end: d26),
          content(title: '짧은 것', allDay: true, start: d25, end: d25),
        ]),
      );
      expect(byDay.keys, [d24, d25, d26]);
    });
  });
}

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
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

  group('nearestSeriesDay', () {
    final start = DateTime(2026, 11, 3, 9); // 화요일
    ScheduleEvent series(Recurrence? rule) => event(
      content(start: start, end: start),
      rule: rule,
    );
    const weekly = Recurrence(freq: RecurFreq.weekly);

    test('그날이나 그 뒤의 첫 회차', () {
      final e = series(weekly);
      expect(nearestSeriesDay(e, const [], DateTime(2026, 11, 24)), d24);
      expect(nearestSeriesDay(e, const [], DateTime(2026, 11, 18, 23)), d24);
      expect(
        nearestSeriesDay(e, const [], DateTime(2020)),
        DateTime(2026, 11, 3),
      );
      expect(
        nearestSeriesDay(
          series(const Recurrence(freq: RecurFreq.yearly, interval: 50)),
          const [],
          d24,
        ),
        DateTime(2076, 11, 3),
      );
    });

    test('뒤에 없으면 마지막 회차', () {
      expect(
        nearestSeriesDay(series(weekly.copyWith(count: 2)), const [], d24),
        DateTime(2026, 11, 10),
      );
      expect(
        nearestSeriesDay(series(null), const [], d24),
        DateTime(2026, 11, 3),
      );
    });

    test('지운 회차는 건너뛴다 — 다른 일정의 예외 · 고친 회차는 아니다', () {
      EventException x(
        DateTime day, {
        String id = 'e',
        bool cancelled = true,
      }) => EventException(
        eventId: id,
        occurrenceDay: day,
        cancelled: cancelled,
        overrideContent: cancelled ? null : content(start: day, end: day),
        updatedAt: day,
      );
      final e = series(weekly.copyWith(count: 5)); // 3 · 10 · 17 · 24 · 12-01
      final last = DateTime(2026, 12);
      expect(nearestSeriesDay(e, [x(d24)], d24), last);
      expect(
        nearestSeriesDay(e, [x(d24), x(last)], d24),
        DateTime(2026, 11, 17),
      );
      expect(nearestSeriesDay(e, [x(d24, id: 'z')], d24), d24);
      expect(nearestSeriesDay(e, [x(d24, cancelled: false)], d24), d24);
      // 모두 지웠으면 시작.
      expect(
        nearestSeriesDay(e, [
          for (final d in [3, 10, 17, 24]) x(DateTime(2026, 11, d)),
          x(last),
        ], d24),
        DateTime(2026, 11, 3),
      );
    });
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

    test('다른 일정의 예외는 보지 않는다', () {
      final other = ex(cancelled: true).copyWith(eventId: 'other');
      expect(occurrencesOf(event(c), [other], d24, d25), hasLength(1));
      expect(occurrenceOn(event(c), [other], d24)?.overridden, isFalse);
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

  test('occurrencesIn 은 일정 id 로 예외를 찾고 지운 일정은 뺀다', () {
    final c = content(allDay: true, start: d24, end: d24);
    EventException cancel(String id) => EventException(
      eventId: id,
      occurrenceDay: d24,
      cancelled: true,
      updatedAt: DateTime(2026),
    );
    final r = occurrencesIn(
      [
        event(c, id: 'kept'),
        event(c, id: 'cancelled'),
        event(c, id: 'deleted', deletedAt: DateTime(2026)),
        event(c, id: 'misfiled'),
      ],
      {
        'cancelled': [cancel('cancelled')],
        'misfiled': [cancel('kept')],
      },
      d24,
      d25,
    );
    expect(r.map((o) => o.eventId), ['kept', 'misfiled']);
  });

  test('시작 · 종일 · 제목이 같으면 일정 id, 회차 날짜 순', () {
    final c = content(allDay: true, start: d25, end: d25);
    final daily = event(
      c.copyWith(start: d24, end: d24),
      id: 'a',
      rule: const Recurrence(freq: RecurFreq.daily),
    );
    final moved = [
      for (final day in [DateTime(2026, 11, 27), d26, d24])
        EventException(
          eventId: 'a',
          occurrenceDay: day,
          cancelled: false,
          overrideContent: c,
          updatedAt: DateTime(2026),
        ),
    ];
    final r = occurrencesIn([event(c, id: 'b'), daily], {'a': moved}, d25, d26);
    expect(r.map((o) => (o.eventId, o.occurrenceDay)), [
      ('a', d24),
      ('a', d25),
      ('a', d26),
      ('a', DateTime(2026, 11, 27)),
      ('b', d25),
    ]);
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

  _recurrenceTests();
}

/// 반복 펼치기. 2026-11-01 은 일요일, 11-24 는 화요일.
void _recurrenceTests() {
  Recurrence rule(String s) => Recurrence.tryParse(s)!;

  ScheduleEvent allDay(DateTime start, String r, {int days = 1}) => event(
    content(
      allDay: true,
      start: start,
      end: DateTime(start.year, start.month, start.day + days - 1),
    ),
    rule: rule(r),
  );

  EventException exception(DateTime day, [EventContent? o]) => EventException(
    eventId: 'e',
    occurrenceDay: day,
    cancelled: o == null,
    overrideContent: o,
    updatedAt: DateTime(2026),
  );

  /// [from, to) 의 회차 날짜, `MM-dd`.
  List<String> days(
    ScheduleEvent e,
    DateTime from,
    DateTime to, [
    List<EventException> exceptions = const [],
  ]) => [
    for (final o in occurrencesOf(e, exceptions, from, to))
      formatWallDate(o.occurrenceDay).substring(5),
  ];

  final nov = DateTime(2026, 11);
  final dec = DateTime(2026, 12);

  group('반복 규칙', () {
    final cases =
        <(String, DateTime, String, DateTime, DateTime, List<String>)>[
          (
            '매일 간격 3',
            DateTime(2026, 10, 30),
            'FREQ=DAILY;INTERVAL=3',
            nov,
            DateTime(2026, 11, 13),
            ['11-02', '11-05', '11-08', '11-11'],
          ),
          (
            '매주 화목',
            DateTime(2026, 11, 10),
            'FREQ=WEEKLY;BYDAY=TU,TH;WKST=SU',
            nov,
            DateTime(2026, 11, 25),
            ['11-10', '11-12', '11-17', '11-19', '11-24'],
          ),
          (
            '매주, 요일이 없으면 시작일의 요일',
            DateTime(2026, 11, 4),
            'FREQ=WEEKLY;WKST=SU',
            nov,
            dec,
            ['11-04', '11-11', '11-18', '11-25'],
          ),
          (
            '격주 일화 — 한 주가 일요일에 시작',
            nov,
            'FREQ=WEEKLY;INTERVAL=2;BYDAY=SU,TU;WKST=SU',
            nov,
            DateTime(2026, 12, 2),
            ['11-01', '11-03', '11-15', '11-17', '11-29', '12-01'],
          ),
          (
            '격주 일화 — 한 주가 월요일에 시작',
            nov,
            'FREQ=WEEKLY;INTERVAL=2;BYDAY=SU,TU;WKST=MO',
            nov,
            DateTime(2026, 12, 2),
            ['11-01', '11-10', '11-15', '11-24', '11-29'],
          ),
          (
            '격주 일화 — WKST 가 없으면 월요일',
            nov,
            'FREQ=WEEKLY;INTERVAL=2;BYDAY=SU,TU',
            nov,
            DateTime(2026, 12, 2),
            ['11-01', '11-10', '11-15', '11-24', '11-29'],
          ),
          (
            '매월 31일은 없는 달을 건너뛴다',
            DateTime(2026, 1, 31),
            'FREQ=MONTHLY;BYMONTHDAY=31',
            DateTime(2026),
            DateTime(2027),
            ['01-31', '03-31', '05-31', '07-31', '08-31', '10-31', '12-31'],
          ),
          (
            '매월, 날이 없으면 시작일의 일',
            DateTime(2026, 1, 30),
            'FREQ=MONTHLY',
            DateTime(2026),
            DateTime(2026, 6),
            ['01-30', '03-30', '04-30', '05-30'],
          ),
          (
            '매월 둘째 화요일',
            DateTime(2026, 9, 8),
            'FREQ=MONTHLY;BYDAY=2TU',
            DateTime(2026, 9),
            DateTime(2027),
            ['09-08', '10-13', '11-10', '12-08'],
          ),
          (
            '매월 마지막 금요일',
            DateTime(2026, 9, 25),
            'FREQ=MONTHLY;BYDAY=-1FR',
            DateTime(2026, 9),
            DateTime(2027),
            ['09-25', '10-30', '11-27', '12-25'],
          ),
          (
            '격월 마지막 날',
            DateTime(2026, 8, 31),
            'FREQ=MONTHLY;INTERVAL=2;BYMONTHDAY=-1',
            DateTime(2026, 8),
            DateTime(2027, 7),
            ['08-31', '10-31', '12-31', '02-28', '04-30', '06-30'],
          ),
          (
            '매월 마지막 날 — 윤년 2월',
            DateTime(2026, 8, 31),
            'FREQ=MONTHLY;BYMONTHDAY=-1',
            DateTime(2028, 2),
            DateTime(2028, 4),
            ['02-29', '03-31'],
          ),
          (
            '격년',
            DateTime(2020, 11, 24),
            'FREQ=YEARLY;INTERVAL=2',
            DateTime(2025, 12),
            dec,
            ['11-24'],
          ),
          (
            'UNTIL 은 그날까지',
            nov,
            'FREQ=DAILY;UNTIL=20261103',
            nov,
            dec,
            ['11-01', '11-02', '11-03'],
          ),
          (
            'COUNT',
            nov,
            'FREQ=WEEKLY;BYDAY=SU,WE;WKST=SU;COUNT=4',
            nov,
            dec,
            ['11-01', '11-04', '11-08', '11-11'],
          ),
          (
            'COUNT 는 없는 날을 세지 않는다',
            DateTime(2026, 1, 31),
            'FREQ=MONTHLY;BYMONTHDAY=31;COUNT=3',
            DateTime(2026),
            DateTime(2027),
            ['01-31', '03-31', '05-31'],
          ),
          ('COUNT 1', nov, 'FREQ=DAILY;COUNT=1', nov, dec, ['11-01']),
        ];
    for (final (name, start, r, from, to, expected) in cases) {
      test(name, () => expect(days(allDay(start, r), from, to), expected));
    }

    test('2월 29일 매년은 평년을 건너뛴다', () {
      final e = allDay(DateTime(2024, 2, 29), 'FREQ=YEARLY');
      expect(days(e, DateTime(2027, 1, 1), DateTime(2028)), isEmpty);
      expect(days(e, DateTime(2028), DateTime(2029)), ['02-29']);
      // 2100 년은 평년이다.
      expect(days(e, DateTime(2100), DateTime(2101)), isEmpty);
    });
  });

  group('COUNT 는 시리즈 시작부터 센다', () {
    ScheduleEvent weekly(int count) =>
        allDay(DateTime(2024, 11, 26), 'FREQ=WEEKLY;BYDAY=TU;COUNT=$count');

    test('count measured from series start, not range', () {
      final w = Stopwatch()..start();
      expect(days(weekly(200), nov, dec), ['11-03', '11-10', '11-17', '11-24']);
      expect(w.elapsedMilliseconds, lessThan(100));
      // 2026-11-24 가 105번째.
      expect(days(weekly(105), nov, dec), ['11-03', '11-10', '11-17', '11-24']);
      expect(days(weekly(104), nov, dec), ['11-03', '11-10', '11-17']);
      expect(days(weekly(101), nov, dec), isEmpty);
    });

    test('매월 · 매년도', () {
      final monthly = allDay(
        DateTime(2016, 1, 31),
        'FREQ=MONTHLY;BYMONTHDAY=31;COUNT=14',
      );
      // 한 해에 7번 — 14번째는 2017-12-31.
      expect(days(monthly, DateTime(2017, 12), DateTime(2018, 12)), ['12-31']);
      final yearly = allDay(DateTime(2016, 2, 29), 'FREQ=YEARLY;COUNT=3');
      expect(days(yearly, DateTime(2024), DateTime(2025)), ['02-29']);
      expect(days(yearly, DateTime(2028), DateTime(2029)), isEmpty);
    });

    test('지운 회차 · 따로 고친 회차도 한 번으로 센다', () {
      final e = allDay(nov, 'FREQ=DAILY;COUNT=4');
      final x = [
        exception(DateTime(2026, 11, 2)),
        exception(
          DateTime(2026, 11, 3),
          content(
            allDay: true,
            start: DateTime(2027, 5),
            end: DateTime(2027, 5),
          ),
        ),
      ];
      expect(days(e, nov, dec, x), ['11-01', '11-04']);
    });

    test('터무니없이 큰 COUNT', () {
      for (final f in ['DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY']) {
        final e = allDay(nov, 'FREQ=$f;INTERVAL=99;COUNT=9223372036854775807');
        expect(days(e, nov, dec), ['11-01'], reason: f);
      }
    });
  });

  group('회차의 시각', () {
    test('시계 시각과 달력 길이를 지킨다 — DST 로 하루 길이가 달라도', () {
      // America/New_York 은 2026-03-08 에 하루가 23시간, 11-01 에 25시간이다.
      for (final start in [
        DateTime(2026, 3, 5, 22, 30),
        DateTime(2026, 10, 29, 22, 30),
      ]) {
        final e = event(
          content(
            start: start,
            end: DateTime(start.year, start.month, start.day + 1, 8, 15),
          ),
          rule: rule('FREQ=DAILY'),
        );
        final r = occurrencesOf(
          e,
          const [],
          start,
          DateTime(start.year, start.month, start.day + 7),
        );
        expect(r, hasLength(7));
        for (final (i, o) in r.indexed) {
          final d = DateTime(start.year, start.month, start.day + i);
          expect(o.occurrenceDay, d);
          expect(o.content.start, DateTime(d.year, d.month, d.day, 22, 30));
          expect(o.content.end, DateTime(d.year, d.month, d.day + 1, 8, 15));
          expect(o.repeats, isTrue);
          expect(o.overridden, isFalse);
        }
      }
    });

    test('없는 시각(DST)에 시작해도 끝이 시작보다 앞서지 않는다', () {
      final e = event(
        content(
          start: DateTime(2026, 3, 7, 2, 30),
          end: DateTime(2026, 3, 7, 3),
        ),
        rule: rule('FREQ=DAILY'),
      );
      for (final o in occurrencesOf(
        e,
        const [],
        DateTime(2026, 3, 7),
        DateTime(2026, 3, 10),
      )) {
        expect(o.content.end.isBefore(o.content.start), isFalse);
      }
    });

    test('며칠짜리 종일은 같은 날수, 범위 앞에서 시작해도 걸치면 보인다', () {
      final e = allDay(DateTime(2026, 10, 1), 'FREQ=MONTHLY', days: 3);
      final r = occurrencesOf(
        e,
        const [],
        DateTime(2026, 12, 3),
        DateTime(2027, 1, 2),
      );
      expect(r.map((o) => o.content.start), [
        DateTime(2026, 12),
        DateTime(2027),
      ]);
      expect(r.map((o) => o.content.end), [
        DateTime(2026, 12, 3),
        DateTime(2027, 1, 3),
      ]);
      expect(days(e, DateTime(2026, 12, 4), DateTime(2026, 12, 31)), isEmpty);
    });

    test('자정을 넘는 회차는 다음 날에도 든다', () {
      final e = event(
        content(
          start: DateTime(2026, 11, 2, 23),
          end: DateTime(2026, 11, 3, 1),
        ),
        rule: rule('FREQ=WEEKLY'),
      );
      expect(days(e, DateTime(2026, 11, 10), DateTime(2026, 11, 11)), [
        '11-09',
      ]);
      expect(days(e, DateTime(2026, 11, 11), DateTime(2026, 11, 16)), isEmpty);
    });
  });

  group('예외', () {
    final e = allDay(DateTime(2026, 9, 1), 'FREQ=WEEKLY'); // 화요일
    EventContent on(DateTime d, {int days = 1}) => content(
      title: '옮김',
      allDay: true,
      start: d,
      end: DateTime(d.year, d.month, d.day + days - 1),
    );

    test('지운 회차만 빠진다', () {
      expect(days(e, nov, dec, [exception(DateTime(2026, 11, 10))]), [
        '11-03',
        '11-17',
        '11-24',
      ]);
    });

    test('범위 밖으로 옮긴 회차는 원래 날에 안 보인다', () {
      final x = [exception(DateTime(2026, 11, 10), on(DateTime(2027, 1, 5)))];
      expect(days(e, nov, dec, x), ['11-03', '11-17', '11-24']);
    });

    test('범위 밖에서 옮겨 온 회차는 보인다 — 앞에서도 뒤에서도', () {
      final x = [
        exception(DateTime(2026, 9, 8), on(DateTime(2026, 11, 5))),
        exception(DateTime(2027, 1, 5), on(DateTime(2026, 11, 6))),
        // 여러 날로 늘어나 걸친 것.
        exception(DateTime(2026, 10, 27), on(DateTime(2026, 10, 27), days: 7)),
      ];
      final r = occurrencesOf(e, x, nov, DateTime(2026, 11, 9));
      expect(
        [
          for (final o in r)
            (
              formatWallDate(o.occurrenceDay),
              o.content.start.day,
              o.overridden,
            ),
        ],
        [
          ('2026-10-27', 27, true),
          ('2026-11-03', 3, false),
          ('2026-09-08', 5, true),
          ('2027-01-05', 6, true),
        ],
      );
    });

    test('시리즈에 없는 날의 덮어쓰기는 보지 않는다', () {
      final moved = on(DateTime(2026, 11, 5));
      for (final (r, day) in [
        ('FREQ=WEEKLY', DateTime(2026, 9, 9)), // 요일이 다르다
        ('FREQ=WEEKLY', DateTime(2026, 8, 25)), // 시작 앞
        ('FREQ=WEEKLY;INTERVAL=2', DateTime(2026, 9, 8)), // 쉬는 주
        ('FREQ=WEEKLY;UNTIL=20260914', DateTime(2026, 9, 15)),
        ('FREQ=WEEKLY;COUNT=2', DateTime(2026, 9, 15)),
      ]) {
        final s = allDay(DateTime(2026, 9, 1), r);
        final found = occurrencesOf(
          s,
          [exception(day, moved)],
          DateTime(2026, 11, 5),
          DateTime(2026, 11, 6),
        );
        expect(found, isEmpty, reason: '$r $day');
        expect(occurrenceOn(s, [exception(day, moved)], day), isNull);
      }
    });
  });

  group('앞뒤가 안 맞는 시리즈(백업)', () {
    test('시작이 규칙에 안 맞아도 첫 회차는 시작, 그 뒤는 규칙대로', () {
      // 수요일에 시작하는 화요일 반복.
      expect(
        days(
          allDay(DateTime(2026, 11, 4), 'FREQ=WEEKLY;BYDAY=TU;COUNT=3'),
          nov,
          dec,
        ),
        ['11-04', '11-10', '11-17'],
      );
      expect(
        days(
          allDay(DateTime(2026, 4, 15), 'FREQ=MONTHLY;BYMONTHDAY=31'),
          DateTime(2026, 4),
          DateTime(2026, 8),
        ),
        ['04-15', '05-31', '07-31'],
      );
    });

    test('UNTIL 이 시작보다 앞이면 첫 회차만', () {
      expect(days(allDay(nov, 'FREQ=DAILY;UNTIL=20261001'), nov, dec), [
        '11-01',
      ]);
    });

    test('다시 오지 않는 규칙도 끝난다', () {
      // 2월부터 12달마다 31일.
      final e = allDay(
        DateTime(2000, 2, 1),
        'FREQ=MONTHLY;INTERVAL=12;BYMONTHDAY=31',
      );
      expect(days(e, nov, dec), isEmpty);
      expect(
        days(
          e.copyWith(rule: e.rule!.copyWith(count: 1 << 40)),
          DateTime(9998),
          DateTime(9999),
        ),
        isEmpty,
      );
    });

    test('끝이 시작보다 앞인 내용', () {
      final e = event(
        content(allDay: true, start: nov, end: DateTime(2026, 10, 1)),
        rule: rule('FREQ=DAILY'),
      );
      expect(days(e, DateTime(2026, 11, 5), DateTime(2026, 11, 7)), [
        '11-05',
        '11-06',
      ]);
    });
  });

  group('occurrenceOn', () {
    final e = allDay(DateTime(2026, 9, 1), 'FREQ=WEEKLY;COUNT=5', days: 2);

    test('어느 회차든', () {
      final o = occurrenceOn(e, const [], DateTime(2026, 9, 29, 13));
      expect(o?.occurrenceDay, DateTime(2026, 9, 29));
      expect(o?.content.end, DateTime(2026, 9, 30));
      expect(o?.repeats, isTrue);
    });

    test('회차가 아닌 날 · 시작 앞 · COUNT 뒤는 null', () {
      for (final d in [
        DateTime(2026, 9, 2), // 걸치기만 한 날
        DateTime(2026, 8, 25),
        DateTime(2026, 10, 6),
      ]) {
        expect(occurrenceOn(e, const [], d), isNull);
      }
    });

    test('지운 회차 · 옮긴 회차', () {
      final day = DateTime(2026, 9, 15);
      expect(occurrenceOn(e, [exception(day)], day), isNull);
      final moved = content(start: nov, end: nov);
      final o = occurrenceOn(e, [exception(day, moved)], day);
      expect(o?.content, moved);
      expect(o?.overridden, isTrue);
      expect(o?.occurrenceDay, day);
    });
  });

  test('하루씩 세어 본 것과 같다 — 규칙 · 시작 · 범위를 바꿔 가며', () {
    final random = Random(12);
    for (var i = 0; i < 400; i++) {
      final start = DateTime(
        2020,
        1 + random.nextInt(12),
        1 + random.nextInt(31),
      );
      final limit = switch (random.nextInt(3)) {
        0 => ';COUNT=${1 + random.nextInt(60)}',
        1 => ';UNTIL=202${random.nextInt(4)}0615',
        _ => '',
      };
      final step = 1 + random.nextInt(4);
      final freq = switch (random.nextInt(7)) {
        0 => 'FREQ=DAILY',
        1 => 'FREQ=WEEKLY;BYDAY=SU,TU,FR;WKST=SU',
        2 => 'FREQ=WEEKLY;BYDAY=SU,TU,FR;WKST=MO',
        3 => 'FREQ=MONTHLY;BYMONTHDAY=${1 + random.nextInt(31)}',
        4 => 'FREQ=MONTHLY;BYDAY=${[-1, 1, 3, 4][random.nextInt(4)]}SA',
        5 => 'FREQ=MONTHLY;BYMONTHDAY=-1',
        _ => 'FREQ=YEARLY',
      };
      final text = '$freq;INTERVAL=$step$limit';
      final e = allDay(start, text);
      final from = DateTime(2019, 12, 1 + random.nextInt(1200));
      final to = DateTime(from.year, from.month, from.day + 400);
      expect(
        [
          for (final o in occurrencesOf(e, const [], from, to))
            formatWallDate(o.occurrenceDay),
        ],
        [
          for (final d in _naiveDays(e, to))
            if (!d.isBefore(from)) formatWallDate(d),
        ],
        reason: '$text 시작 $start 범위 $from',
      );
    }
  });

  test('오래된 시리즈 300개를 펼치는 시간', () {
    final rules = [
      'FREQ=DAILY',
      'FREQ=DAILY;COUNT=99999',
      'FREQ=WEEKLY;BYDAY=MO,WE,FR;COUNT=99999',
      'FREQ=MONTHLY;BYMONTHDAY=31;COUNT=999',
      'FREQ=MONTHLY;INTERVAL=12;BYMONTHDAY=31;COUNT=999',
      'FREQ=YEARLY',
    ];
    final events = [
      for (var i = 0; i < 300; i++)
        allDay(
          DateTime(2016, 2, 1 + i % 28),
          rules[i % rules.length],
          days: 1 + i % 3,
        ).copyWith(id: 'e$i'),
    ];
    final w = Stopwatch()..start();
    final r = occurrencesIn(
      events,
      const {},
      DateTime(2026, 10),
      DateTime(2027),
    );
    expect(r.length, greaterThan(100 * 92));
    expect(w.elapsedMilliseconds, lessThan(1000));
  });
}

/// 시작부터 [to] 앞까지 하루씩 규칙을 물어 세는 느린 답.
List<DateTime> _naiveDays(ScheduleEvent e, DateTime to) {
  final r = e.rule!;
  final start = e.content.start;
  DateTime weekOf(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day - (d.weekday - r.weekStart) % 7);
  bool matches(DateTime d) {
    final months = (d.year - start.year) * 12 + d.month - start.month;
    final lastDay = DateTime(d.year, d.month + 1, 0).day;
    switch (r.freq) {
      case RecurFreq.daily:
        return wallDifference(d, start).inDays % r.interval == 0;
      case RecurFreq.weekly:
        final weeks = weekOf(d).difference(weekOf(start)).inDays ~/ 7;
        return weeks % r.interval == 0 && r.weekdays.contains(d.weekday);
      case RecurFreq.monthly:
        return months % r.interval == 0 &&
            switch (r.monthly!) {
              MonthlyByDay(:final day) => d.day == day,
              MonthlyByLastDay() => d.day == lastDay,
              MonthlyByNthWeekday(nth: -1, :final weekday) =>
                d.weekday == weekday && d.day + 7 > lastDay,
              MonthlyByNthWeekday(:final nth, :final weekday) =>
                d.weekday == weekday && (d.day - 1) ~/ 7 == nth - 1,
            };
      case RecurFreq.yearly:
        return (d.year - start.year) % r.interval == 0 &&
            d.month == start.month &&
            d.day == start.day;
    }
  }

  final result = <DateTime>[start];
  for (
    var d = DateTime(start.year, start.month, start.day + 1);
    d.isBefore(to);
    d = DateTime(d.year, d.month, d.day + 1)
  ) {
    if (r.until?.isBefore(d) ?? false) break;
    if (result.length == r.count) break;
    if (matches(d)) result.add(d);
  }
  return result;
}

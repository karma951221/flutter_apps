import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';

void main() {
  final cases = <String, Recurrence>{
    'FREQ=DAILY;WKST=SU': const Recurrence(freq: RecurFreq.daily),
    'FREQ=WEEKLY;INTERVAL=2;BYDAY=TU,TH;WKST=SU;UNTIL=20261230': Recurrence(
      freq: RecurFreq.weekly,
      interval: 2,
      weekdays: {DateTime.tuesday, DateTime.thursday},
      until: DateTime(2026, 12, 30),
    ),
    'FREQ=WEEKLY;BYDAY=MO;WKST=MO;COUNT=10': const Recurrence(
      freq: RecurFreq.weekly,
      weekdays: {DateTime.monday},
      weekStart: DateTime.monday,
      count: 10,
    ),
    'FREQ=MONTHLY;BYMONTHDAY=15;WKST=SU': const Recurrence(
      freq: RecurFreq.monthly,
      monthly: MonthlyBy.day(15),
    ),
    'FREQ=MONTHLY;BYDAY=2TU;WKST=SU': const Recurrence(
      freq: RecurFreq.monthly,
      monthly: MonthlyBy.nthWeekday(2, DateTime.tuesday),
    ),
    'FREQ=MONTHLY;BYDAY=-1FR;WKST=SU': const Recurrence(
      freq: RecurFreq.monthly,
      monthly: MonthlyBy.nthWeekday(-1, DateTime.friday),
    ),
    'FREQ=MONTHLY;BYMONTHDAY=-1;WKST=SU': const Recurrence(
      freq: RecurFreq.monthly,
      monthly: MonthlyBy.lastDay(),
    ),
    'FREQ=YEARLY;INTERVAL=3;WKST=SU': const Recurrence(
      freq: RecurFreq.yearly,
      interval: 3,
    ),
  };

  group('toRRule <-> tryParse 왕복', () {
    cases.forEach((text, rule) {
      test(text, () {
        expect(rule.toRRule(), text);
        expect(Recurrence.tryParse(text), rule);
      });
    });
  });

  test('WKST 는 아무 요일이나 — 날짜를 옮긴 격주 규칙이 쓴다', () {
    const codes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
    for (final (i, code) in codes.indexed) {
      final rule = Recurrence(
        freq: RecurFreq.weekly,
        interval: 2,
        weekdays: const {DateTime.tuesday},
        weekStart: i + 1,
      );
      final text = 'FREQ=WEEKLY;INTERVAL=2;BYDAY=TU;WKST=$code';
      expect(rule.toRRule(), text);
      expect(Recurrence.tryParse(text), rule);
    }
  });

  test('WKST 가 없으면 RFC 기본(월요일)', () {
    expect(Recurrence.tryParse('FREQ=DAILY')!.weekStart, DateTime.monday);
  });

  test('집합 동등은 순서와 무관', () {
    expect(
      Recurrence.tryParse('FREQ=WEEKLY;BYDAY=TH,TU'),
      Recurrence.tryParse('FREQ=WEEKLY;BYDAY=TU,TH'),
    );
  });

  test('부분집합 밖은 null', () {
    const bad = [
      '',
      'FREQ=HOURLY',
      'FREQ=WEEKLY;BYSETPOS=1',
      'FREQ=DAILY;FREQ=DAILY',
      'FREQ=DAILY;INTERVAL=0',
      'FREQ=DAILY;INTERVAL=100',
      'FREQ=DAILY;INTERVAL=x',
      'FREQ=DAILY;COUNT=0',
      'FREQ=DAILY;COUNT=-2',
      'FREQ=DAILY;UNTIL=20261230;COUNT=3',
      'FREQ=DAILY;UNTIL=20260231',
      'FREQ=DAILY;UNTIL=2026-12-30',
      'FREQ=DAILY;UNTIL=20261230T000000Z',
      'FREQ=DAILY;WKST=XX',
      'FREQ=DAILY;WKST=1',
      'FREQ=DAILY;WKST=MO,TU',
      'FREQ=DAILY;BYDAY=MO',
      'FREQ=WEEKLY;BYDAY=2MO',
      'FREQ=WEEKLY;BYDAY=MO,MO',
      'FREQ=WEEKLY;BYMONTHDAY=3',
      'FREQ=MONTHLY;BYDAY=5MO',
      'FREQ=MONTHLY;BYDAY=0MO',
      'FREQ=MONTHLY;BYMONTHDAY=32',
      'FREQ=MONTHLY;BYMONTHDAY=0',
      'FREQ=MONTHLY;BYMONTHDAY=-2',
      'FREQ=MONTHLY;BYMONTHDAY=1;BYDAY=1MO',
      'FREQ=MONTHLY;BYDAY=MO',
      'FREQ=YEARLY;BYMONTH=3',
      'FREQ=DAILY;',
      'FREQ',
      'INTERVAL=2',
    ];
    for (final s in bad) {
      expect(Recurrence.tryParse(s), isNull, reason: s);
    }
  });

  group('normalizeStart — 규칙에 맞는 첫 날로', () {
    // 2026-11-25 는 수요일.
    for (final (text, start, expected) in [
      ('FREQ=DAILY;INTERVAL=3', '2026-11-25T09:30', '2026-11-25T09:30'),
      ('FREQ=WEEKLY', '2026-11-25T09:30', '2026-11-25T09:30'),
      ('FREQ=WEEKLY;BYDAY=WE,TU', '2026-11-25T09:30', '2026-11-25T09:30'),
      ('FREQ=WEEKLY;BYDAY=MO,FR', '2026-11-25T09:30', '2026-11-27T09:30'),
      (
        'FREQ=WEEKLY;INTERVAL=2;BYDAY=TU',
        '2026-11-25T09:30',
        '2026-12-01T09:30',
      ),
      ('FREQ=MONTHLY', '2026-11-25T09:30', '2026-11-25T09:30'),
      ('FREQ=MONTHLY;BYMONTHDAY=25', '2026-11-25T09:30', '2026-11-25T09:30'),
      ('FREQ=MONTHLY;BYMONTHDAY=26', '2026-11-25T09:30', '2026-11-26T09:30'),
      ('FREQ=MONTHLY;BYMONTHDAY=24', '2026-11-25T09:30', '2026-12-24T09:30'),
      ('FREQ=MONTHLY;BYMONTHDAY=31', '2026-11-25T09:30', '2026-12-31T09:30'),
      ('FREQ=MONTHLY;BYMONTHDAY=30', '2027-01-31T09:30', '2027-03-30T09:30'),
      ('FREQ=MONTHLY;BYMONTHDAY=-1', '2028-02-10T09:30', '2028-02-29T09:30'),
      ('FREQ=MONTHLY;BYMONTHDAY=-1', '2026-12-31T09:30', '2026-12-31T09:30'),
      ('FREQ=MONTHLY;BYDAY=2TU', '2026-12-31T09:30', '2027-01-12T09:30'),
      ('FREQ=MONTHLY;BYDAY=2TU', '2026-11-01T09:30', '2026-11-10T09:30'),
      ('FREQ=MONTHLY;BYDAY=-1FR', '2026-11-25T09:30', '2026-11-27T09:30'),
      ('FREQ=YEARLY;INTERVAL=2', '2028-02-29T09:30', '2028-02-29T09:30'),
    ]) {
      test('$text $start', () {
        expect(
          Recurrence.tryParse(text)!.normalizeStart(parseWallClock(start)),
          parseWallClock(expected),
        );
      });
    }
  });
}

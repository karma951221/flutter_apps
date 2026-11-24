import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';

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
      'FREQ=DAILY;WKST=WE',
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
}

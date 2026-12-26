import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';

void main() {
  test('글로 바꿨다 되돌리면 같다', () {
    expect(CalendarDate(2026, 3, 5).toIso(), '2026-03-05');
    expect(CalendarDate.parse('2026-03-05'), CalendarDate(2026, 3, 5));
  });

  test('있을 수 없는 날짜는 거부한다', () {
    expect(() => CalendarDate(2026, 2, 29), throwsArgumentError);
    expect(CalendarDate(2028, 2, 29).day, 29);
    for (final bad in ['2026-02-30', '2026-13-01', '2026-3-5', '']) {
      expect(() => CalendarDate.parse(bad), throwsFormatException, reason: bad);
    }
  });

  test('날짜순으로 비교한다', () {
    final dates = [CalendarDate(2027, 1, 1), CalendarDate(2026, 12, 31)]
      ..sort();
    expect(dates.first, CalendarDate(2026, 12, 31));
  });

  test('날수 차이는 뒤의 날짜면 양수다', () {
    expect(CalendarDate(2026, 2, 28).daysTo(CalendarDate(2026, 3, 1)), 1);
    expect(CalendarDate(2026, 3, 1).daysTo(CalendarDate(2026, 2, 28)), -1);
  });
}

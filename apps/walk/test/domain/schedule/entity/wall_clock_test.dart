import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';

void main() {
  test('formatWallClock', () {
    expect(formatWallClock(DateTime(2026, 11, 24, 19)), '2026-11-24T19:00');
    expect(formatWallClock(DateTime(2026, 1, 2, 3, 4)), '2026-01-02T03:04');
  });

  test('formatWallDate', () {
    expect(formatWallDate(DateTime(2026, 11, 24, 19)), '2026-11-24');
  });

  test('왕복', () {
    final t = DateTime(2026, 11, 24, 19, 30);
    expect(parseWallClock(formatWallClock(t)), t);
    expect(parseWallClock('2026-11-24'), DateTime(2026, 11, 24));
    expect(parseWallClock(formatWallDate(t)), DateTime(2026, 11, 24));
  });

  test('틀린 글은 FormatException', () {
    expect(() => parseWallClock('2026-02-31'), throwsFormatException);
    expect(() => parseWallClock('2026-11-24T25:00'), throwsFormatException);
    expect(() => parseWallClock('hello'), throwsFormatException);
  });

  test('틀린 시각 · 분', () {
    expect(() => parseWallClock('2026-11-24T10:60'), throwsFormatException);
  });

  test('DST 로 없는 시각은 던지지 않고 다음 시각으로 본다', () {
    // TZ=America/New_York 에서 2026-03-08 02:30 은 없다. 다른 시간대에선 그대로.
    final t = parseWallClock('2026-03-08T02:30');
    expect(t.year, 2026);
    expect(t.month, 3);
    expect(t.day, 8);
    expect(t.isUtc, isFalse);
    expect(t, DateTime(2026, 3, 8, 2, 30));
    if (DateTime(2026, 3, 8, 2, 30).hour != 2) expect(t.hour, 3);
  });

  test('dayOf 는 시각을 버린다', () {
    expect(dayOf(DateTime(2026, 11, 24, 19, 5)), DateTime(2026, 11, 24));
  });

  test('wallDifference · addWall — 달력 위의 길이라 DST 날에도 그대로', () {
    final start = DateTime(2026, 3, 7, 22, 30);
    final end = DateTime(2026, 3, 8, 8);
    final length = wallDifference(end, start);
    expect(length, const Duration(hours: 9, minutes: 30));
    expect(addWall(start, length), end);
    expect(addWall(end, -length), start);
    expect(
      addWall(DateTime(2026, 12, 31, 23), const Duration(hours: 1)),
      DateTime(2027),
    );
    expect(addWall(start, length).isUtc, isFalse);
  });

  test('dayNumber · dayFromNumber — 시각과 DST 에 흔들리지 않는 날짜 번호', () {
    expect(dayNumber(DateTime(1970)), 0);
    expect(dayNumber(DateTime(1969, 12, 31, 23)), -1);
    expect(
      dayNumber(DateTime(2026, 11, 25, 23, 59)) -
          dayNumber(DateTime(2026, 3, 1)),
      269,
    );
    for (final d in [DateTime(1960, 2, 29), DateTime(2026, 3, 8)]) {
      expect(dayFromNumber(dayNumber(d)), d);
    }
  });

  test('startOfWeek — 주 시작 요일부터, 달 · 해를 넘는다', () {
    final wed = DateTime(2026, 11, 25, 18);
    expect(startOfWeek(wed, DateTime.sunday), DateTime(2026, 11, 22));
    expect(startOfWeek(wed, DateTime.monday), DateTime(2026, 11, 23));
    final sun = DateTime(2026, 11, 22);
    expect(startOfWeek(sun, DateTime.sunday), sun);
    expect(startOfWeek(sun, DateTime.monday), DateTime(2026, 11, 16));
    expect(
      startOfWeek(DateTime(2027, 1, 2), DateTime.sunday),
      DateTime(2026, 12, 27),
    );
    // 뉴욕의 DST 주(3월 8일 · 11월 1일)도 자정.
    expect(
      startOfWeek(DateTime(2026, 3, 11), DateTime.sunday),
      DateTime(2026, 3, 8),
    );
    expect(
      startOfWeek(DateTime(2026, 11, 5), DateTime.monday),
      DateTime(2026, 11, 2),
    );
  });
}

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

  test('dayOf 는 시각을 버린다', () {
    expect(dayOf(DateTime(2026, 11, 24, 19, 5)), DateTime(2026, 11, 24));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/period_review/review_period.dart';

void main() {
  test('주는 월요일 시작 7일, 해를 넘겨도', () {
    final w = ReviewPeriod.weekOf(DateTime(2027, 1, 2, 15)); // 토
    expect(w.start, DateTime(2026, 12, 28));
    expect(w.end, DateTime(2027, 1, 3));
    expect(w.days, 7);
    expect(w.key, 'week:2026-12-28');
    expect(w.previous.start, DateTime(2026, 12, 21));
  });

  test('달은 1일 ~ 말일(윤년 2월)', () {
    final m = ReviewPeriod.monthOf(DateTime(2028, 2, 10));
    expect(m.start, DateTime(2028, 2));
    expect(m.end, DateTime(2028, 2, 29));
    expect(m.days, 29);
    expect(m.previous.key, 'month:2028-01-01');
  });

  test('키로 되살린다', () {
    final w = ReviewPeriod.weekOf(DateTime(2026, 12, 9));
    expect(ReviewPeriod.fromKey(w.key), w);
    expect(ReviewPeriod.fromKey('day:2026-12-09'), isNull);
    expect(ReviewPeriod.fromKey('nope'), isNull);
  });

  test('끝난 기간 — 월요일 0시에 지난주가 끝난다', () {
    final sunday = DateTime(2026, 12, 20, 23, 59);
    final monday = DateTime(2026, 12, 21);
    final week = ReviewPeriod.weekOf(DateTime(2026, 12, 15));
    expect(week.isEndedAt(sunday), isFalse);
    expect(week.isEndedAt(monday), isTrue);
    expect(ReviewPeriod.recentEnded(ReviewKind.week, monday).single, week);
    expect(
      ReviewPeriod.recentEnded(
        ReviewKind.month,
        monday,
        count: 2,
      ).map((p) => p.key),
      ['month:2026-11-01', 'month:2026-10-01'],
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/usage_cost/chat_usage_period.dart';

void main() {
  group('startOf', () {
    test('주는 월요일 시작 — 일요일은 앞 월요일, 월요일은 그날', () {
      // 2026-12-14 월 · 2026-12-20 일.
      expect(
        ChatUsagePeriod.week.startOf(DateTime(2026, 12, 20, 23, 59)),
        DateTime(2026, 12, 14),
      );
      expect(
        ChatUsagePeriod.week.startOf(DateTime(2026, 12, 14, 0, 0)),
        DateTime(2026, 12, 14),
      );
      expect(
        ChatUsagePeriod.week.startOf(DateTime(2026, 12, 13, 23, 59)),
        DateTime(2026, 12, 7),
      );
    });

    test('주가 달 · 해를 넘어도 월요일', () {
      // 2027-01-01 금 → 2026-12-28 월.
      expect(
        ChatUsagePeriod.week.startOf(DateTime(2027, 1, 1)),
        DateTime(2026, 12, 28),
      );
    });

    test('달 · 날', () {
      expect(
        ChatUsagePeriod.month.startOf(DateTime(2026, 12, 31, 23, 59)),
        DateTime(2026, 12),
      );
      expect(
        ChatUsagePeriod.day.startOf(DateTime(2026, 12, 17, 15, 30)),
        DateTime(2026, 12, 17),
      );
    });
  });

  group('bucketStarts', () {
    final now = DateTime(2026, 12, 17, 10); // 목요일.

    test('일 30개 — 마지막이 오늘, 달 경계를 날짜로 넘는다', () {
      final s = ChatUsagePeriod.day.bucketStarts(now);
      expect(s, hasLength(30));
      expect(s.last, DateTime(2026, 12, 17));
      expect(s.first, DateTime(2026, 11, 18));
      for (final d in s) {
        expect(d.hour, 0);
      }
    });

    test('주 12개 — 마지막이 이번 주 월요일, 모두 월요일', () {
      final s = ChatUsagePeriod.week.bucketStarts(now);
      expect(s, hasLength(12));
      expect(s.last, DateTime(2026, 12, 14));
      expect(s.first, DateTime(2026, 9, 28));
      expect(s.every((d) => d.weekday == DateTime.monday), isTrue);
    });

    test('월 13개 — 해를 넘는다', () {
      final s = ChatUsagePeriod.month.bucketStarts(now);
      expect(s, hasLength(13));
      expect(s.first, DateTime(2025, 12));
      expect(s.last, DateTime(2026, 12));
    });

    test('earliestStart 는 세 단위 중 가장 이른 시작(13개월 전 1일)', () {
      expect(ChatUsagePeriod.earliestStart(now), DateTime(2025, 12));
    });
  });

  test('shift 는 달력 단위 — 달 · 해 경계를 날짜로 넘는다', () {
    expect(
      ChatUsagePeriod.month.shift(DateTime(2026, 1), 1),
      DateTime(2026, 2),
    );
    expect(
      ChatUsagePeriod.day.shift(DateTime(2026, 2, 28), 1),
      DateTime(2026, 3, 1),
    );
    expect(
      ChatUsagePeriod.week.shift(DateTime(2026, 12, 28), 1),
      DateTime(2027, 1, 4),
    );
  });
}

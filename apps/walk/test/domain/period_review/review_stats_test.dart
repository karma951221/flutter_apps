import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/life_review/life_facts.dart';
import 'package:walk/domain/period_review/review_period.dart';
import 'package:walk/domain/period_review/review_stats.dart';
import 'package:walk/domain/walk/entity/daily_activity.dart';

import '../../support/life_facts_fixtures.dart';

final _week = ReviewPeriod.weekOf(DateTime(2026, 12, 14));

StayFact _stay(int day, String? place) => StayFact(
  start: DateTime(2026, 12, day, 9),
  end: DateTime(2026, 12, day, 18),
  place: place,
);

void main() {
  test('걸음 · 목표 · 기상 · 자주 간 곳 · 일기를 센다', () {
    final stats = ReviewStats.of(
      _week,
      LifeFacts(
        from: _week.start,
        to: _week.end,
        steps: [
          DailyActivity(date: DateTime(2026, 12, 14), steps: 9000),
          DailyActivity(date: DateTime(2026, 12, 15), steps: 3000),
        ],
        stepGoal: 8000,
        wakes: [
          WakeFact(
            at: DateTime(2026, 12, 14, 7),
            rangAt: DateTime(2026, 12, 14, 7),
            snoozes: 1,
          ),
          // 같은 날 두 번째 알람은 첫 기상에서 빠진다(스누즈는 센다).
          WakeFact(
            at: DateTime(2026, 12, 14, 14),
            rangAt: DateTime(2026, 12, 14, 14),
            snoozes: 2,
          ),
          WakeFact(
            at: DateTime(2026, 12, 15, 8),
            rangAt: DateTime(2026, 12, 15, 7, 30),
          ),
          WakeFact(at: DateTime(2026, 12, 16, 7), skipped: true),
        ],
        stays: [
          _stay(14, '회사'),
          _stay(14, '회사'),
          _stay(15, '회사'),
          _stay(15, '망원동'),
          _stay(16, null),
        ],
        entries: [lifeEntry('e1', DateTime(2026, 12, 14, 21), body: 'a')],
        locationOn: true,
        stepsOn: true,
      ),
    );
    expect(stats.days, hasLength(7));
    expect(stats.days[1].steps, 3000);
    expect(stats.days[6].steps, 0);
    expect(stats.averageSteps, 6000);
    expect(stats.goalDays, 1);
    expect(stats.wakes, [
      DateTime(2026, 12, 14, 7),
      DateTime(2026, 12, 15, 7, 30),
    ]);
    expect(stats.averageWakeMinutes, 7 * 60 + 15);
    expect(stats.snoozes, 3);
    expect(stats.places.map((p) => (p.name, p.days)), [('회사', 2), ('망원동', 1)]);
    expect(stats.locationDays, 3);
    expect(stats.entryCount, 1);
    expect(stats.enoughForText, isTrue); // 위치 3일
  });

  test('일기 1편 · 위치 2일이면 글을 만들지 않는다', () {
    final stats = ReviewStats.of(
      _week,
      LifeFacts(
        from: _week.start,
        to: _week.end,
        stays: [_stay(14, 'a'), _stay(15, 'b')],
        entries: [lifeEntry('e1', DateTime(2026, 12, 14), body: 'a')],
      ),
    );
    expect(stats.enoughForText, isFalse);
    expect(stats.averageWakeMinutes, isNull);
    expect(stats.hasSteps, isFalse);
  });
}

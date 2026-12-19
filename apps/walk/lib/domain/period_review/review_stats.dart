import '../life_review/life_facts.dart';
import '../walk/entity/daily_activity.dart';
import 'review_period.dart';

/// 자주 간 곳 한 줄 — 그곳에 머문 날 수.
final class PlaceDays {
  const PlaceDays(this.name, this.days);

  final String name;
  final int days;
}

/// 돌아보기 화면 · 글 요청의 숫자. 모두 [LifeFacts] 에서 센다(순수 함수) — **그래프 숫자는 여기서만** 나온다.
final class ReviewStats {
  const ReviewStats({
    required this.period,
    required this.days,
    required this.stepGoal,
    required this.goalDays,
    required this.averageSteps,
    required this.wakes,
    required this.averageWakeMinutes,
    required this.snoozes,
    required this.places,
    required this.entryCount,
    required this.locationDays,
    required this.stepsOn,
    required this.locationOn,
  });

  /// 글을 만들 만큼 기록이 있는가 — 일기 2편 이상 또는 머문 곳 기록 3일 이상(후보 문서 §5-3).
  static const minEntries = 2;
  static const minLocationDays = 3;

  /// 자주 간 곳 상한.
  static const maxPlaces = 5;

  factory ReviewStats.of(ReviewPeriod period, LifeFacts facts) {
    final byDay = {
      for (final d in facts.steps)
        DateTime(d.date.year, d.date.month, d.date.day): d.steps,
    };
    final days = [
      for (var i = 0; i < period.days; i++)
        () {
          final date = DateTime(
            period.start.year,
            period.start.month,
            period.start.day + i,
          );
          return DailyActivity(date: date, steps: byDay[date] ?? 0);
        }(),
    ];
    final walked = days.where((d) => d.steps > 0).toList();
    final goal = facts.stepGoal;

    // 하루 첫 기상만 센다(낮잠 알람 등은 빼고).
    final firstWake = <DateTime, DateTime>{};
    var snoozes = 0;
    for (final w in facts.wakes) {
      final rang = w.rangAt;
      if (w.skipped || rang == null) continue;
      snoozes += w.snoozes;
      final day = DateTime(rang.year, rang.month, rang.day);
      final prev = firstWake[day];
      if (prev == null || rang.isBefore(prev)) firstWake[day] = rang;
    }
    final wakeList = firstWake.values.toList()..sort();
    final avgWake = wakeList.isEmpty
        ? null
        : (wakeList.fold<int>(0, (s, t) => s + t.hour * 60 + t.minute) /
                  wakeList.length)
              .round();

    final placeDays = <String, Set<DateTime>>{};
    for (final s in facts.stays) {
      final name = s.place;
      if (name == null) continue;
      (placeDays[name] ??= {}).add(
        DateTime(s.start.year, s.start.month, s.start.day),
      );
    }
    final places =
        [
          for (final MapEntry(:key, :value) in placeDays.entries)
            PlaceDays(key, value.length),
        ]..sort(
          (a, b) =>
              b.days != a.days ? b.days - a.days : a.name.compareTo(b.name),
        );

    return ReviewStats(
      period: period,
      days: days,
      stepGoal: goal,
      goalDays: goal <= 0 ? 0 : days.where((d) => d.steps >= goal).length,
      averageSteps: walked.isEmpty
          ? 0
          : (walked.fold<int>(0, (s, d) => s + d.steps) / walked.length)
                .round(),
      wakes: wakeList,
      averageWakeMinutes: avgWake,
      snoozes: snoozes,
      places: places.take(maxPlaces).toList(),
      entryCount: facts.entries.length,
      locationDays: facts.locationDays,
      stepsOn: facts.stepsOn,
      locationOn: facts.locationOn,
    );
  }

  final ReviewPeriod period;

  /// 기간의 날마다(걸음이 없으면 0).
  final List<DailyActivity> days;
  final int stepGoal;
  final int goalDays;

  /// 걸음이 있는 날의 평균.
  final int averageSteps;

  /// 날마다 첫 기상 시각, 시간순.
  final List<DateTime> wakes;

  /// 첫 기상의 평균(0시부터 분). 기상 기록이 없으면 null.
  final int? averageWakeMinutes;
  final int snoozes;
  final List<PlaceDays> places;
  final int entryCount;
  final int locationDays;
  final bool stepsOn;
  final bool locationOn;

  bool get enoughForText =>
      entryCount >= minEntries || locationDays >= minLocationDays;

  bool get hasSteps => days.any((d) => d.steps > 0);
}

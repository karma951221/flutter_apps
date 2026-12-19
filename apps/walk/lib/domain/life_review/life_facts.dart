import '../diary/entity/diary_entry.dart';
import '../walk/entity/daily_activity.dart';

/// 머문 곳 한 칸. 이름을 얻지 못했으면 [place] 가 null 이다(좌표는 담지 않는다).
final class StayFact {
  const StayFact({required this.start, required this.end, this.place});

  final DateTime start;
  final DateTime end;
  final String? place;

  Duration get duration => end.difference(start);
}

/// 알람 한 회차. 울리지 않고 건너뛴 회차는 [skipped].
final class WakeFact {
  const WakeFact({
    required this.at,
    this.rangAt,
    this.endedAt,
    this.snoozes = 0,
    this.skipped = false,
  });

  /// 회차 시각 — 울렸으면 처음 울린 시각.
  final DateTime at;
  final DateTime? rangAt;
  final DateTime? endedAt;
  final int snoozes;
  final bool skipped;
}

/// 하루 되짚기 · 돌아보기가 함께 쓰는, 기간 [from] ~ [to](로컬 날짜, 양 끝 포함)의 기록 묶음.
///
/// 앱이 기기 안에서 모은 것만 — 모델을 부르지 않고도 만들어진다(오프라인에서도 화면이 그려진다).
/// 각 원천은 따로 실패할 수 있어, 읽지 못한 원천은 빈 목록이고 [locationOn] · [stepsOn] 이 false 다.
final class LifeFacts {
  const LifeFacts({
    required this.from,
    required this.to,
    this.stays = const [],
    this.steps = const [],
    this.wakes = const [],
    this.entries = const [],
    this.stepGoal = 0,
    this.locationOn = false,
    this.stepsOn = false,
  });

  /// 첫날 0시(로컬).
  final DateTime from;

  /// 끝날 0시(로컬). 그날 하루 전체가 든다.
  final DateTime to;

  /// 머문 곳, 시작 오름차순.
  final List<StayFact> stays;

  /// 날짜별 걸음, 날짜 오름차순. Health Connect 를 읽지 못하면 비어 있다.
  final List<DailyActivity> steps;

  /// 알람 회차, 시각 오름차순.
  final List<WakeFact> wakes;

  /// 그 기간 일기(휴지통 제외, 모든 스토리), 시각 오름차순.
  final List<DiaryEntry> entries;

  /// 하루 걸음 목표.
  final int stepGoal;

  /// 위치 기록을 읽었는가(점이 하나라도 있었다).
  final bool locationOn;

  /// 걸음을 읽었는가(Health Connect 권한).
  final bool stepsOn;

  int get totalSteps => steps.fold(0, (sum, d) => sum + d.steps);

  /// 걸음 · 머문 곳 · 알람 · 일기 중 무엇 하나라도 있는가.
  bool get hasAny =>
      stays.isNotEmpty ||
      steps.any((d) => d.steps > 0) ||
      wakes.isNotEmpty ||
      entries.isNotEmpty;

  /// 머문 곳 기록이 있는 날 수.
  int get locationDays => {
    for (final s in stays) DateTime(s.start.year, s.start.month, s.start.day),
  }.length;
}

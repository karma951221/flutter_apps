import 'wall_clock.dart';

/// 휴지통 보관 기간. 지나면 앱을 열 때 완전히 지운다.
const kScheduleTrashKeep = Duration(days: 30);

/// [deletedAt] 에 지운 일정이 완전히 지워지기까지 남은 날(올림). 지났으면 0.
int trashDaysLeft(DateTime deletedAt, DateTime now) {
  final left = kScheduleTrashKeep - wallDifference(now, deletedAt);
  return (left.inMinutes / Duration.minutesPerDay).ceil().clamp(
    0,
    kScheduleTrashKeep.inDays,
  );
}

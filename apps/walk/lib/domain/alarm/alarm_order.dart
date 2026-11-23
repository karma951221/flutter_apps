import 'entity/alarm.dart';
import 'entity/alarm_pause.dart';
import 'upcoming_triggers.dart';

/// 알람 목록 화면의 순서. 켜진 알람이 먼저, 그 안에서 남은 시간이 짧은 순.
///
/// 1. 켜졌고 걸린 예약([nextAt], 스누즈 포함)이 있는 알람 — 그 시각 순.
/// 2. 켜졌지만 예약이 없는 알람(쉬는 기간 · 권한 없음) — 쉬는 기간이 없다면 울릴 시각 순.
/// 3. 꺼진 알람 — 지금 켜면 울릴 시각([ringAtIfEnabled]) 순.
///
/// 2 · 3 에서 시각을 알 수 없으면 그 묶음 뒤에 하루 중 시각 순. 다 같으면 하루 중 시각 · id 순.
List<Alarm> alarmsInListOrder(
  List<Alarm> alarms, {
  required Map<int, DateTime> nextAt,
  required DateTime now,
  AlarmPause? pause,
}) {
  final keyed = [
    for (final alarm in alarms)
      (
        alarm: alarm,
        group: !alarm.enabled
            ? 2
            : nextAt.containsKey(alarm.id)
            ? 0
            : 1,
        at: !alarm.enabled
            ? ringAtIfEnabled(alarm, now, pause: pause)
            : nextAt[alarm.id] ?? upcomingTriggers(alarm, now).firstOrNull,
      ),
  ];
  keyed.sort((a, b) {
    final byGroup = a.group.compareTo(b.group);
    if (byGroup != 0) return byGroup;
    final byAt = switch ((a.at, b.at)) {
      (null, null) => 0,
      (null, _) => 1,
      (_, null) => -1,
      (final a?, final b?) => a.compareTo(b),
    };
    if (byAt != 0) return byAt;
    final byTime = (a.alarm.hour * 60 + a.alarm.minute).compareTo(
      b.alarm.hour * 60 + b.alarm.minute,
    );
    return byTime != 0 ? byTime : a.alarm.id.compareTo(b.alarm.id);
  });
  return [for (final k in keyed) k.alarm];
}

/// [alarm] 을 지금 켜면 처음 울릴 시각(스위치가 정하는 것과 같다 — 1회성은 다음 `hour:minute`).
/// 쉬는 기간([pause])과 건너뛴 회차는 뺀다. 울릴 회차가 없으면 null.
DateTime? ringAtIfEnabled(Alarm alarm, DateTime now, {AlarmPause? pause}) => upcomingTriggers(
  alarm.copyWith(
    enabled: true,
    oneShotAt: alarm.isOneShot ? nextOccurrence(alarm.hour, alarm.minute, now) : null,
  ),
  now,
  pause: pause,
).firstOrNull;

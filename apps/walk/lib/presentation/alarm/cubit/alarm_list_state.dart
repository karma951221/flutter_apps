import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/alarm/entity/alarm.dart';
import '../../../domain/alarm/entity/alarm_pause.dart';

part 'alarm_list_state.freezed.dart';

@freezed
sealed class AlarmListState with _$AlarmListState {
  const factory AlarmListState.loading() = AlarmListLoading;

  /// [alarms] 는 화면에 그릴 순서 — 켜진 알람 먼저, 남은 시간 순(`alarmsInListOrder`).
  /// [nextAt] 은 켜진 알람 id → 실제 다음 울림(스누즈 포함). 예약이 없으면 키가 없다.
  /// 남은 시간은 상태에 두지 않고 화면이 `nextAt[id]!.difference(now)` 로 센다.
  /// [now] 는 표시 기준 시각 — `load` · `tick` 때 정한다.
  /// [canRing] 이 false 면 알림 · 정확한 알람 중 하나가 거부된 상태(경고 배너).
  /// [holidays] 는 다음 울림이 공휴일 미리 알림 리드(24시간) 안의 공휴일인 반복 알람 id →
  /// 공휴일 이름("공휴일" 칩).
  /// [pause] 는 모든 알람을 쉬는 기간(쉬는 중 배너). 쉬지 않으면 null.
  /// [pausedOut] 은 쉬는 기간 때문에 예약이 없는 켜진 알람 id("쉬는 중" 표시).
  const factory AlarmListState.loaded({
    required List<Alarm> alarms,
    required Map<int, DateTime> nextAt,
    required DateTime now,
    @Default(true) bool canRing,
    @Default(<int, String>{}) Map<int, String> holidays,
    AlarmPause? pause,
    @Default(<int>{}) Set<int> pausedOut,
  }) = AlarmListLoaded;

  /// 저장된 알람 목록을 읽지 못했다. 다시 시도 · 복귀 때 [AlarmListCubit.load] 로 돌아온다.
  const factory AlarmListState.failure() = AlarmListFailure;
}

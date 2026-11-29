import 'package:freezed_annotation/freezed_annotation.dart';

import 'record_mode.dart';

part 'record_interval.freezed.dart';

/// 위치 기록 주기 — 사용자가 고른다.
///
/// [RecordInterval.normal] 은 평소(배터리 아낌): 몇 분 간격 · 50m · 묶음 전달 · 멈추면 정지 감지로
/// 쉰다. [RecordInterval.fixed] 는 고정 주기(초) 기록이다(네이티브 모드 `dense`, 정확도 우선 ·
/// 10m 넘게 움직일 때만). 초는 [minSeconds]~[maxSeconds] 사이에서 마음대로 고른다 — 시트는
/// [presets] 를 빠른 선택으로 보이고 나머지는 직접 적는다. 예전 "자세히 기록"은 5초와 같다.
@freezed
sealed class RecordInterval with _$RecordInterval {
  const RecordInterval._();

  /// 평소 — 배터리 아낌 · 정지 감지.
  const factory RecordInterval.normal() = RecordIntervalNormal;

  /// [seconds] 초마다 기록. [minSeconds]~[maxSeconds].
  @Assert(
    'seconds >= RecordInterval.minSeconds && '
    'seconds <= RecordInterval.maxSeconds',
  )
  const factory RecordInterval.fixed(int seconds) = RecordIntervalFixed;

  /// 고를 수 있는 가장 짧은 고정 주기(초). 네이티브 `LocationRecordRules.MIN_INTERVAL_SEC` 와 같다.
  static const minSeconds = 5;

  /// 고를 수 있는 가장 긴 고정 주기(초). 네이티브 `LocationRecordRules.MAX_INTERVAL_SEC` 와 같다.
  static const maxSeconds = 600;

  /// 이 이하 고정 주기는 "자세히" — 지도에서 굵게 그리고 설명도 배터리를 많이 쓴다고 한다.
  static const detailedMaxSeconds = 30;

  /// 시트에 빠른 선택으로 보이는 고정 주기 — 5초 · 10초 · 30초 · 1분.
  static const presets = [
    RecordInterval.fixed(5),
    RecordInterval.fixed(10),
    RecordInterval.fixed(30),
    RecordInterval.fixed(60),
  ];

  /// [seconds] 가 고정 주기로 고를 수 있는 값인지.
  static bool isValidSeconds(int seconds) =>
      seconds >= minSeconds && seconds <= maxSeconds;

  /// 고정 주기(초). 평소면 null.
  int? get fixedSeconds => switch (this) {
    RecordIntervalNormal() => null,
    RecordIntervalFixed(:final seconds) => seconds,
  };

  /// 네이티브 기록 모드.
  RecordMode get mode => switch (this) {
    RecordIntervalNormal() => RecordMode.normal,
    RecordIntervalFixed() => RecordMode.dense,
  };

  /// [detailedMaxSeconds] 이하 고정 주기인지.
  bool get isDetailed => switch (this) {
    RecordIntervalNormal() => false,
    RecordIntervalFixed(:final seconds) => seconds <= detailedMaxSeconds,
  };

  /// 상태 → 주기. 평소 모드면 평소, 아니면 [seconds] 그대로(범위 밖이면 끝값 — 네이티브도 그렇게 맞춘다).
  static RecordInterval of(RecordMode mode, int seconds) =>
      mode == RecordMode.normal
      ? const RecordInterval.normal()
      : RecordInterval.fixed(seconds.clamp(minSeconds, maxSeconds));
}

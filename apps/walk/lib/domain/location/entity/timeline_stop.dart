import 'package:freezed_annotation/freezed_annotation.dart';

import 'timeline_item.dart';

part 'timeline_stop.freezed.dart';

/// 지도에 마커 하나로 찍는 자리. 다시 들른 곳은 [visits] 에 모인다. 비어 있으면 머문 곳이 아닌
/// 그 기간의 시작점 · 끝점이다.
@freezed
class TimelineStop with _$TimelineStop {
  @override
  final double lat;

  @override
  final double lng;

  /// 번호 오름차순.
  @override
  final List<TimelineVisit> visits;

  /// 그 기간의 시작점 · 끝점. 끝점이면서 지금도 기록 중이면 [isNow].
  @override
  final bool isStart;

  @override
  final bool isEnd;

  @override
  final bool isNow;

  /// 이 자리에 처음 있었던 시각.
  @override
  final DateTime at;

  const TimelineStop({
    required this.lat,
    required this.lng,
    required this.visits,
    required this.at,
    this.isStart = false,
    this.isEnd = false,
    this.isNow = false,
  });
}

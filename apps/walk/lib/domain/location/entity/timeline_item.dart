import 'package:freezed_annotation/freezed_annotation.dart';

import 'location_point.dart';
import 'stay.dart';

part 'timeline_item.freezed.dart';

/// 머문 곳 하나와 그 기간에서의 순번(1부터).
@freezed
class TimelineVisit with _$TimelineVisit {
  @override
  final int number;

  @override
  final Stay stay;

  const TimelineVisit({required this.number, required this.stay});
}

/// 하루 · 스토리를 시간순으로 읽는 한 줄.
@freezed
sealed class TimelineItem with _$TimelineItem {
  const TimelineItem._();

  /// 머문 곳.
  const factory TimelineItem.stay(TimelineVisit visit) = TimelineStay;

  /// 이동. [from] · [to] 는 이어진 머문 곳이고, 기록이 끊겼거나 기간 끝이라 모르면 null.
  /// [paths] 는 이어 그리는 토막들(기록 주기를 바꾸면 나뉜다), [meters] 는 그 토막들을 따라간 거리 —
  /// 토막 사이 빈 곳은 재지 않는다.
  const factory TimelineItem.move({
    required TimelineVisit? from,
    required TimelineVisit? to,
    required DateTime start,
    required DateTime end,
    required double meters,
    required List<List<LocationPoint>> paths,
  }) = TimelineMove;

  /// 기록이 끊겨 어디 있었는지 모르는 사이.
  const factory TimelineItem.gap({
    required DateTime start,
    required DateTime end,
  }) = TimelineGap;

  DateTime get startedAt => switch (this) {
    TimelineStay(:final visit) => visit.stay.start,
    TimelineMove(:final start) || TimelineGap(:final start) => start,
  };
}

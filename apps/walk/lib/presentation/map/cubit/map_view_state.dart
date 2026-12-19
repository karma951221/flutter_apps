import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/spot.dart';
import '../../../domain/location/entity/day_track.dart';
import '../../../domain/location/entity/frequent_place.dart';
import '../../../domain/location/entity/map_period.dart';
import '../../../domain/location/entity/timeline_item.dart';
import '../../../domain/location/entity/timeline_stop.dart';

part 'map_view_state.freezed.dart';

@freezed
sealed class MapViewState with _$MapViewState {
  const factory MapViewState.loading(MapPeriod period) = MapViewLoading;
  const factory MapViewState.ready(MapViewData data) = MapViewReady;
  const factory MapViewState.empty(MapPeriod period) = MapViewEmpty;
  const factory MapViewState.failure(MapPeriod period) = MapViewFailure;
}

/// 한 기간의 지도 데이터. [stayNames] 의 키는 `gridKey` — 오늘 보기는 이름을 물어 채우고, 한 달 ·
/// 스토리는 격자 캐시에 있는 것만 채운다(자주 간 곳 · 머문 곳).
@freezed
class MapViewData with _$MapViewData {
  @override
  final MapPeriod period;

  @override
  final DayTrack track;

  @override
  final List<FrequentPlace> frequent;

  @override
  final List<DiaryEntry> entries;

  @override
  final Map<String, String> stayNames;

  /// 하루 · 스토리의 시간순 머문 곳 · 이동. 한 달은 빈 목록.
  @override
  final List<TimelineItem> timeline;

  /// 하루 · 스토리에 번호 마커로 찍을 자리. 한 달은 빈 목록.
  @override
  final List<TimelineStop> stops;

  /// 기록 중이고 마지막 점이 지금까지 이어진다 — 끝이 "도착"이 아니라 "지금"이다.
  @override
  final bool live;

  /// 마지막 머문 곳을 지금까지 이었으면 그 끝 시각(읽은 때의 지금).
  @override
  final DateTime? openEnd;

  /// 이 기간에 기록이 있는 일기 장소 묶음, 기록 수 순(기록 많은 곳 · 장소 핀, 스펙 2026-12-17).
  @override
  final List<SpotSummary> diarySpots;

  const MapViewData({
    required this.period,
    required this.track,
    required this.frequent,
    required this.entries,
    required this.stayNames,
    this.timeline = const [],
    this.stops = const [],
    this.live = false,
    this.openEnd,
    this.diarySpots = const [],
  });
}

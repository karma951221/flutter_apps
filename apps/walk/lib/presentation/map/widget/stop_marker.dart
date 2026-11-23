import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:l10n/l10n.dart';
import 'package:latlong2/latlong.dart';

import '../../../domain/location/entity/timeline_item.dart';
import '../../../domain/location/entity/timeline_stop.dart';
import 'entry_pin.dart';
import 'route_palette.dart';
import 'timeline_format.dart';

/// 화면에서 겹치는 자리들을 한 마커로 모은 것. 번호는 오름차순이다.
typedef StopGroup = ({
  List<TimelineStop> stops,
  List<TimelineVisit> visits,
  bool isStart,
  bool isEnd,
  bool isNow,
});

StopGroup mergeStops(List<TimelineStop> stops) => (
  stops: stops,
  visits: [for (final s in stops) ...s.visits]
    ..sort((a, b) => a.number.compareTo(b.number)),
  isStart: stops.any((s) => s.isStart),
  isEnd: stops.any((s) => s.isEnd),
  isNow: stops.any((s) => s.isNow),
);

/// 마커 글자 — `출발 1` · `1·4` · `지금`. 번호가 많으면 앞 셋과 나머지 개수.
String stopLabel(AppLocalizations l10n, StopGroup group) {
  const shown = 3;
  final numbers = [for (final v in group.visits) v.number];
  final tags = [
    if (group.isStart) l10n.walkMapStart,
    if (group.isNow) l10n.walkMapNow else if (group.isEnd) l10n.walkMapEnd,
  ].join('·');
  final more = numbers.length - shown;
  final numberText =
      '${numbers.take(shown).join('·')}${more > 0 ? ' +$more' : ''}';
  return [tags, numberText].where((t) => t.isNotEmpty).join(' ');
}

/// 머문 곳 번호 마커와 출발 · 도착 · 지금 표시. `FlutterMap` 의 자식이어야 한다.
///
/// 화면에서 [mergeRadius] 안에 드는 자리는 한 마커로 모은다. 같은 자리에 일기 핀([pins])이 있으면 핀을
/// 가리지 않게 그 위(위가 지도 밖이면 아래)로 비킨다. 누르면 [onSelect] 에 그 묶음의 첫 자리 시각을 넘기고(열린 것을 다시
/// 누르면 null), [selected] 인 묶음의 이름 · 시각을 [StopPopupLayer] 가 보인다.
class StopMarkerLayer extends StatelessWidget {
  const StopMarkerLayer({
    required this.stops,
    required this.palette,
    required this.names,
    required this.pins,
    required this.selected,
    required this.onSelect,
    this.highlighted,
    super.key,
  });

  final List<TimelineStop> stops;
  final RoutePalette palette;
  final Map<String, String> names;
  final List<LatLng> pins;
  final DateTime? selected;
  final ValueChanged<DateTime?> onSelect;

  /// 강조한 이동의 양 끝 번호. 나머지 마커는 흐리게. 강조가 없으면 null.
  final Set<int>? highlighted;

  static const mergeRadius = 30.0;
  static const _dimmedOpacity = 0.6;

  /// 마커가 받는 탭 영역 높이. 폭은 글자만큼이다.
  static const _tapHeight = 40.0;
  static const _maxWidth = 140.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final camera = MapCamera.of(context);
    return MarkerLayer(
      markers: [
        for (final group in groupStops(stops, camera))
          Marker(
            point: _latLng(group.stops.first),
            width: _maxWidth,
            height: _tapHeight,
            alignment: Alignment(
              0,
              2 * pinShift(group, pins, camera) / _tapHeight,
            ),
            child: Center(
              child: Opacity(
                opacity: _dimmed(group) ? _dimmedOpacity : 1,
                child: StopMarker(
                  key: ValueKey('map-stop-${stopLabel(l10n, group)}'),
                  label: stopLabel(l10n, group),
                  semanticLabel: [
                    stopLabel(l10n, group),
                    for (final v in group.visits) ?visitName(names, v),
                  ].join(', '),
                  color: group.isEnd && !group.isStart
                      ? palette.end
                      : palette.start,
                  selected: _contains(group, selected),
                  onTap: () => onSelect(
                    _contains(group, selected) ? null : group.stops.first.at,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  bool _dimmed(StopGroup group) {
    final keep = highlighted;
    return keep != null && !group.visits.any((v) => keep.contains(v.number));
  }

  static bool _contains(StopGroup group, DateTime? at) =>
      at != null && group.stops.any((s) => s.at.isAtSameMomentAs(at));

  static LatLng _latLng(TimelineStop s) => LatLng(s.lat, s.lng);

  static List<StopGroup> groupStops(
    List<TimelineStop> stops,
    MapCamera camera,
  ) => [
    for (final c in clusterByDistance(
      stops,
      (s) => camera.projectAtZoom(_latLng(s)),
      radius: mergeRadius,
    ))
      mergeStops(c),
  ];

  /// 같은 자리 일기 핀을 비켜 세로로 옮길 화면 픽셀(위로 음수). 핀이 없으면 0, 위가 지도 밖이면 아래로.
  static double pinShift(StopGroup group, List<LatLng> pins, MapCamera camera) {
    final point = _latLng(group.stops.first);
    final at = camera.projectAtZoom(point);
    final covered = pins.any(
      (p) => (camera.projectAtZoom(p) - at).distance < EntryPinLayer.pinSize,
    );
    if (!covered) return 0;
    const shift = (EntryPinLayer.pinSize + _tapHeight) / 2;
    final up = camera.latLngToScreenOffset(point).dy - shift - _tapHeight / 2;
    return up < 0 ? shift : -shift;
  }
}

/// 마커 하나 — 흰 바탕 알약에 글자. 일기 핀(색으로 채운 원)과 모양이 다르다.
class StopMarker extends StatelessWidget {
  const StopMarker({
    required this.label,
    required this.semanticLabel,
    required this.color,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final String label;
  final String semanticLabel;

  /// 테두리(고르면 바탕) 색.
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  static const _border = 2.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fill = selected ? scheme.primary : scheme.surface;
    final ink = selected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: StopMarkerLayer._tapHeight,
            minHeight: StopMarkerLayer._tapHeight,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: AppRadius.smAll,
                border: Border.all(color: color, width: _border),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs / 2,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 누른 번호 마커의 이름 · 시각 카드. 모든 마커 위에 그리도록 따로 둔다.
class StopPopupLayer extends StatelessWidget {
  const StopPopupLayer({
    required this.stops,
    required this.names,
    required this.pins,
    required this.selected,
    required this.showDate,
    super.key,
  });

  final List<TimelineStop> stops;
  final Map<String, String> names;
  final List<LatLng> pins;
  final DateTime? selected;
  final bool showDate;

  static const _width = 240.0;
  static const _height = 168.0;
  static const _elevation = 3.0;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final group = StopMarkerLayer.groupStops(
      stops,
      camera,
    ).where((g) => StopMarkerLayer._contains(g, selected)).firstOrNull;
    if (group == null) return const SizedBox.shrink();
    final at = StopMarkerLayer._latLng(group.stops.first);
    final screen = camera.latLngToScreenOffset(at);
    // 마커(핀을 비켰으면 비킨 자리) 바로 위에 띄우고, 지도 위쪽 끝이면 아래로. 좌우로는 지도 안에 든다.
    final shift = StopMarkerLayer.pinShift(group, pins, camera);
    const half = StopMarkerLayer._tapHeight / 2;
    final below = screen.dy + shift - half - _height < 0;
    final room = camera.nonRotatedSize.width - _width - AppSpacing.sm;
    final left = (screen.dx - _width / 2).clamp(
      AppSpacing.sm,
      math.max(AppSpacing.sm, room),
    );
    return MarkerLayer(
      markers: [
        Marker(
          point: at,
          width: _width,
          height: _height,
          alignment: Alignment(
            2 * (left - screen.dx + _width) / _width - 1,
            below
                ? 2 * (shift + half) / _height + 1
                : 2 * (shift - half) / _height - 1,
          ),
          child: Align(
            alignment: below ? Alignment.topCenter : Alignment.bottomCenter,
            child: Material(
              key: const Key('map-stop-popup'),
              color: Theme.of(context).colorScheme.surface,
              elevation: _elevation,
              borderRadius: AppRadius.smAll,
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: _PopupBody(
                  group: group,
                  names: names,
                  showDate: showDate,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PopupBody extends StatelessWidget {
  const _PopupBody({
    required this.group,
    required this.names,
    required this.showDate,
  });

  final StopGroup group;
  final Map<String, String> names;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final rows = <(String title, String detail)>[
      for (final v in group.visits)
        (
          visitName(names, v) ?? l10n.walkMapStopNumber(v.number),
          l10n.walkMapStayDetail(
            formatTimeRange(l10n, v.stay.start, v.stay.end, showDate: showDate),
            formatStayDuration(l10n, v.stay.duration),
          ),
        ),
      // 머문 곳이 아닌 시작점 · 끝점.
      for (final s in group.stops)
        if (s.visits.isEmpty)
          (
            s.isStart
                ? l10n.walkMapStart
                : s.isNow
                ? l10n.walkMapNow
                : l10n.walkMapEnd,
            formatClock(l10n, s.at, showDate: showDate),
          ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          Text(row.$1, style: theme.textTheme.titleSmall),
          Text(row.$2, style: muted),
        ],
      ],
    );
  }
}

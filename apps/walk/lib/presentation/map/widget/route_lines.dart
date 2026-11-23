import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../domain/location/entity/day_track.dart';
import '../../../domain/location/entity/location_point.dart';
import '../../../domain/location/entity/timeline_item.dart';
import '../../../domain/location/entity/track_segment.dart';
import '../../../domain/location/geo/geo_math.dart';
import 'route_palette.dart';

/// 하루 · 스토리 동선의 선과, 시각 → 진행(0 처음 ~ 1 끝, 다닌 거리 기준) 관계.
///
/// flutter_map 의 선 그라데이션은 첫 점과 끝 점을 잇는 직선 방향이라 오간 길에서 순서를 나타내지 못한다.
/// 그래서 진행을 [steps] 칸으로 나눠 칸마다 한 색의 선으로 그린다 — 선 수는 토막 수 + 칸 수를 넘지 않는다.
class RouteLines {
  RouteLines(DayTrack track) {
    var total = 0.0;
    for (final segment in track.segments) {
      final reached = <double>[];
      for (final (i, p) in segment.points.indexed) {
        if (i > 0) {
          final q = segment.points[i - 1];
          total += haversineMeters(q.lat, q.lng, p.lat, p.lng);
        }
        reached.add(total);
      }
      _segments.add((
        points: segment.points,
        reached: reached,
        detailed: isDetailedSegment(segment),
      ));
    }
    _total = total;
  }

  /// 그라데이션 칸 수.
  static const steps = 32;

  /// 선 굵기. 시각 토큰이 아니라 이 지도의 모양이다.
  static const denseStroke = 5.0;
  static const normalStroke = 3.0;
  static const casingWidth = 1.5;
  static const focusExtra = 2.0;

  /// 강조한 이동이 있을 때 나머지 선의 진하기.
  static const dimAlpha = 0.35;

  final _segments =
      <({List<LocationPoint> points, List<double> reached, bool detailed})>[];
  late final double _total;

  double _progress(double meters) => _total == 0 ? 0 : meters / _total;

  /// 그 시각까지 다닌 거리의 비율. 점 사이는 시간으로 나눈다.
  double progressAt(DateTime at) {
    var before = 0.0;
    for (final s in _segments) {
      if (s.points.isEmpty || at.isBefore(s.points.first.recordedAt)) break;
      before = s.reached.last;
      if (!at.isBefore(s.points.last.recordedAt)) continue;
      var lo = 0, hi = s.points.length - 1;
      while (hi - lo > 1) {
        final mid = (lo + hi) ~/ 2;
        s.points[mid].recordedAt.isAfter(at) ? hi = mid : lo = mid;
      }
      final from = s.points[lo].recordedAt;
      final span = s.points[hi].recordedAt.difference(from).inMilliseconds;
      final t = span == 0 ? 0.0 : at.difference(from).inMilliseconds / span;
      before = s.reached[lo] + (s.reached[hi] - s.reached[lo]) * t;
      break;
    }
    return _progress(before);
  }

  /// 그릴 선들 — 테두리를 먼저, 그 위에 색 칸. [focus] 가 있으면 나머지를 흐리고 그 이동을 맨 위에
  /// 굵게 한 번 더 그린다.
  List<Polyline> build(RoutePalette palette, {TimelineMove? focus}) {
    return [
      for (final s in _segments)
        if (s.points.length > 1 && focus == null)
          _casing(
            [for (final p in s.points) LatLng(p.lat, p.lng)],
            s.detailed ? denseStroke : normalStroke,
            palette.casing,
          ),
      // 흐릴 때는 토막마다 한 선 — 반투명한 칸을 이으면 이음매가 진해진다.
      for (final s in _segments)
        if (focus == null)
          for (final c in _chunks(s.points, s.reached))
            _line(
              c.points,
              s.detailed ? denseStroke : normalStroke,
              palette.at(c.progress),
            )
        else if (s.points.length > 1)
          _line(
            [for (final p in s.points) LatLng(p.lat, p.lng)],
            s.detailed ? denseStroke : normalStroke,
            palette
                .at(_progress(s.reached[s.reached.length ~/ 2]))
                .withValues(alpha: dimAlpha),
          ),
      if (focus != null) ...[
        for (final path in focus.paths)
          _casing(
            [for (final p in path) LatLng(p.lat, p.lng)],
            denseStroke + focusExtra,
            palette.casing,
          ),
        for (final path in focus.paths)
          for (final c in _chunks(path, [
            for (final p in path) progressAt(p.recordedAt) * _total,
          ]))
            _line(c.points, denseStroke + focusExtra, palette.at(c.progress)),
      ],
    ];
  }

  Polyline _casing(List<LatLng> points, double stroke, Color color) =>
      _line(points, stroke + casingWidth * 2, color);

  Polyline _line(List<LatLng> points, double stroke, Color color) => Polyline(
    points: points,
    strokeWidth: stroke,
    color: color,
    strokeCap: StrokeCap.round,
    strokeJoin: StrokeJoin.round,
  );

  /// 같은 색 칸끼리 묶은 좌표. 칸 경계를 넘는 긴 변은 경계에서 나눠 이웃 칸과 점을 나눠 갖는다.
  Iterable<({List<LatLng> points, double progress})> _chunks(
    List<LocationPoint> points,
    List<double> reached,
  ) sync* {
    if (points.length < 2) return;
    int stepOf(double meters) =>
        (_progress(meters) * steps).floor().clamp(0, steps - 1);
    var step = stepOf(reached.first);
    var chunk = [LatLng(points.first.lat, points.first.lng)];
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      final last = stepOf(reached[i]);
      while (step < last) {
        // 이 칸이 끝나는 거리에서 변을 나눈다.
        final cut = (step + 1) / steps * _total;
        final span = reached[i] - reached[i - 1];
        final t = span == 0
            ? 1.0
            : ((cut - reached[i - 1]) / span).clamp(0.0, 1.0);
        final at = LatLng(
          a.lat + (b.lat - a.lat) * t,
          a.lng + (b.lng - a.lng) * t,
        );
        chunk.add(at);
        yield (points: chunk, progress: (step + 0.5) / steps);
        chunk = [at];
        step++;
      }
      chunk.add(LatLng(b.lat, b.lng));
    }
    if (chunk.length > 1) yield (points: chunk, progress: (step + 0.5) / steps);
  }
}

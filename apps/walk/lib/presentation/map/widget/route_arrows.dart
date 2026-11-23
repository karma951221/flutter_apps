import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import 'route_palette.dart';

/// 화살표 하나 — 화면 자리 · 방향(라디안) · 경로에서의 자리(점 번호, 소수).
typedef ArrowPlacement = ({Offset at, double angle, double index});

/// [path](화면 좌표)를 따라 [spacing] 간격으로 화살표 자리를 고른다. 첫 화살표는 반 간격 뒤다.
/// 경로가 한 간격보다 짧으면 가운데 하나, [minLength] 보다 짧으면 없다. 방향은 앞뒤 [window] 만큼의
/// 평균이라 잔떨림에 흔들리지 않는다.
List<ArrowPlacement> arrowPlacements(
  List<Offset> path, {
  required double spacing,
  required double minLength,
  double window = 8,
}) {
  if (path.length < 2) return const [];
  final reached = List<double>.filled(path.length, 0);
  for (var i = 1; i < path.length; i++) {
    reached[i] = reached[i - 1] + (path[i] - path[i - 1]).distance;
  }
  final length = reached.last;
  if (length < minLength) return const [];

  ({Offset at, double index}) pointAt(double distance) {
    final d = distance.clamp(0.0, length);
    var lo = 0, hi = path.length - 1;
    while (hi - lo > 1) {
      final mid = (lo + hi) ~/ 2;
      reached[mid] > d ? hi = mid : lo = mid;
    }
    final span = reached[hi] - reached[lo];
    final t = span == 0 ? 0.0 : (d - reached[lo]) / span;
    return (at: Offset.lerp(path[lo], path[hi], t)!, index: lo + t);
  }

  final result = <ArrowPlacement>[];
  final first = length < spacing ? length / 2 : spacing / 2;
  for (var d = first; d < length; d += spacing) {
    final here = pointAt(d);
    final ahead = pointAt(d + window).at - pointAt(d - window).at;
    if (ahead.distanceSquared == 0) continue;
    result.add((at: here.at, angle: ahead.direction, index: here.index));
  }
  return result;
}

/// 그릴 경로 하나. [progress] 는 점마다의 진행(0~1) — 색.
typedef ArrowPath = ({List<LatLng> points, List<double> progress});

/// 이동선 위 진행 방향 화살표. `FlutterMap` 의 자식이어야 한다. 누르기 · 끌기를 받지 않는다.
///
/// 간격은 화면 픽셀이라 줌을 줄이면 화살표도 준다. 화면 밖과 다른 화살표에 바싹 붙는 것(오간 길 · 겹친
/// 길)은 그리지 않는다.
class RouteArrowLayer extends StatefulWidget {
  const RouteArrowLayer({
    required this.paths,
    required this.palette,
    super.key,
  });

  /// 같은 인스턴스면 투영을 다시 하지 않는다.
  final List<ArrowPath> paths;
  final RoutePalette palette;

  @override
  State<RouteArrowLayer> createState() => _RouteArrowLayerState();
}

class _RouteArrowLayerState extends State<RouteArrowLayer> {
  List<ArrowPath>? _memoPaths;

  /// 줌 0 의 세계 픽셀 좌표. 지금 줌으로는 2^줌 을 곱한다 — 카메라가 움직일 때마다 투영하지 않는다.
  List<List<Offset>> _world = const [];

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    if (!identical(_memoPaths, widget.paths)) {
      _memoPaths = widget.paths;
      _world = [
        for (final path in widget.paths)
          [for (final p in path.points) camera.projectAtZoom(p, 0)],
      ];
    }
    return IgnorePointer(
      child: MobileLayerTransformer(
        child: CustomPaint(
          size: camera.size,
          painter: RouteArrowPainter(
            paths: widget.paths,
            world: _world,
            scale: math.pow(2, camera.zoom).toDouble(),
            origin: camera.pixelOrigin,
            palette: widget.palette,
          ),
        ),
      ),
    );
  }
}

@visibleForTesting
class RouteArrowPainter extends CustomPainter {
  RouteArrowPainter({
    required this.paths,
    required this.world,
    required this.scale,
    required this.origin,
    required this.palette,
  });

  final List<ArrowPath> paths;
  final List<List<Offset>> world;
  final double scale;
  final Offset origin;
  final RoutePalette palette;

  /// 화살표 모양 · 간격. 시각 토큰이 아니라 이 지도의 모양이다.
  static const spacing = 84.0;
  static const minLength = 28.0;
  static const _minApart = 22.0;
  static const _size = 7.0;
  static const _outline = 1.5;

  /// 화면([size])에 그릴 화살표와 색.
  List<({ArrowPlacement arrow, Color color})> placements(Size size) {
    final visible = (Offset.zero & size).inflate(_size * 2);
    final taken = <(int, int), List<Offset>>{};
    (int, int) cell(Offset o) =>
        ((o.dx / _minApart).floor(), (o.dy / _minApart).floor());
    bool crowded(Offset o) {
      final (cx, cy) = cell(o);
      for (var x = cx - 1; x <= cx + 1; x++) {
        for (var y = cy - 1; y <= cy + 1; y++) {
          if (taken[(x, y)]?.any((t) => (t - o).distance < _minApart) ??
              false) {
            return true;
          }
        }
      }
      return false;
    }

    final result = <({ArrowPlacement arrow, Color color})>[];
    for (final (i, path) in world.indexed) {
      final screen = [for (final p in path) p * scale - origin];
      final progress = paths[i].progress;
      for (final arrow in arrowPlacements(
        screen,
        spacing: spacing,
        minLength: minLength,
      )) {
        if (!visible.contains(arrow.at) || crowded(arrow.at)) continue;
        taken.putIfAbsent(cell(arrow.at), () => []).add(arrow.at);
        result.add((
          arrow: arrow,
          color: palette.at(progress[arrow.index.round()]),
        ));
      }
    }
    return result;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final head = Path()
      ..moveTo(_size, 0)
      ..lineTo(-_size * 0.8, -_size * 0.85)
      ..lineTo(-_size * 0.3, 0)
      ..lineTo(-_size * 0.8, _size * 0.85)
      ..close();
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _outline * 2
      ..strokeJoin = StrokeJoin.round
      ..color = palette.casing;
    for (final (:arrow, :color) in placements(size)) {
      canvas
        ..save()
        ..translate(arrow.at.dx, arrow.at.dy)
        ..rotate(arrow.angle)
        ..drawPath(head, outline)
        ..drawPath(head, Paint()..color = color)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(RouteArrowPainter old) =>
      !identical(old.paths, paths) ||
      old.scale != scale ||
      old.origin != origin ||
      old.palette != palette;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:walk/domain/location/entity/map_style.dart';
import 'package:walk/presentation/map/widget/route_arrows.dart';
import 'package:walk/presentation/map/widget/route_palette.dart';

List<ArrowPlacement> _place(List<Offset> path) =>
    arrowPlacements(path, spacing: 80, minLength: 28);

RouteArrowPainter _painter(
  List<List<Offset>> world, {
  double scale = 1,
  Offset origin = Offset.zero,
}) => RouteArrowPainter(
  paths: [
    for (final p in world)
      (
        points: List.filled(p.length, const LatLng(0, 0)),
        progress: [for (var i = 0; i < p.length; i++) i / p.length],
      ),
  ],
  world: world,
  scale: scale,
  origin: origin,
  palette: RoutePalette.of(MapStyle.simple),
);

void main() {
  group('arrowPlacements', () {
    test('일정 간격으로, 첫 화살표는 반 간격 뒤', () {
      final arrows = _place(const [Offset.zero, Offset(400, 0)]);

      expect(
        [for (final a in arrows) a.at.dx],
        [
          for (final x in [40, 120, 200, 280, 360]) closeTo(x, 1e-6),
        ],
      );
      expect(arrows.every((a) => a.angle == 0), isTrue);
    });

    test('방향은 진행 방향이다 — 뒤집으면 반대', () {
      const path = [Offset.zero, Offset(0, 200)];
      expect(_place(path).first.angle, closeTo(math.pi / 2, 1e-6));
      expect(
        _place(path.reversed.toList()).first.angle,
        closeTo(-math.pi / 2, 1e-6),
      );
    });

    test('짧은 길은 가운데 하나, 아주 짧으면 없다', () {
      expect(
        _place(const [Offset.zero, Offset(50, 0)]).single.at,
        const Offset(25, 0),
      );
      expect(_place(const [Offset.zero, Offset(20, 0)]), isEmpty);
      expect(_place(const [Offset.zero]), isEmpty);
    });

    test('잔떨림에도 큰 방향을 따른다', () {
      final path = [
        for (var i = 0; i <= 200; i++) Offset(i * 2.0, i.isEven ? 0 : 1),
      ];
      for (final a in _place(path)) {
        expect(a.angle.abs(), lessThan(0.3));
      }
    });
  });

  group('RouteArrowPainter', () {
    const size = Size(400, 800);

    test('줌을 줄이면 화살표도 준다', () {
      final world = [
        [const Offset(0, 100), const Offset(4000, 100)],
      ];
      // 같은 길이 화면에 다 들어오게 작아진다.
      final far = _painter(world, scale: 0.05).placements(size);
      final near = _painter(world).placements(size);

      expect(far.length, lessThan(near.length));
      expect(far.length, lessThanOrEqualTo(3));
    });

    test('화면 밖 화살표는 그리지 않는다', () {
      final arrows = _painter([
        [const Offset(0, 100), const Offset(40000, 100)],
      ]).placements(size);

      expect(arrows.length, lessThanOrEqualTo(6));
      expect(arrows.every((a) => a.arrow.at.dx < size.width + 20), isTrue);
    });

    test('겹친 길에서 바싹 붙는 화살표는 하나만', () {
      const path = [Offset(0, 100), Offset(390, 100)];
      final one = _painter([path]).placements(size);
      final many = _painter(List.filled(10, path)).placements(size);

      expect(many.length, one.length);
    });

    test('점이 많은 날(2만 점)도 한 프레임 안에 자리를 정한다', () {
      final world = [
        for (var s = 0; s < 4; s++)
          [
            for (var i = 0; i < 5000; i++)
              Offset(i * 0.3, 200.0 * s + 20 * math.sin(i / 40)),
          ],
      ];
      final painter = _painter(world)..placements(size); // JIT 예열
      final watch = Stopwatch()..start();
      for (var i = 0; i < 10; i++) {
        painter.placements(size);
      }
      watch.stop();
      debugPrint('arrow placements: ${watch.elapsedMicroseconds / 10} us');

      expect(watch.elapsedMilliseconds / 10, lessThan(200));
    });
  });
}

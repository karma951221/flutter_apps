import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/location/entity/map_style.dart';
import 'package:walk/presentation/map/widget/route_palette.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  // 타일의 대표 바탕색(OSM 땅 · 단순 필터 · 지형 · 어둡게 필터 결과).
  const grounds = {
    MapStyle.simple: Color(0xFFF6F5F3),
    MapStyle.standard: Color(0xFFF2EFE9),
    MapStyle.terrain: Color(0xFFE9E6D5),
    MapStyle.dark: Color(0xFF1B1B1B),
  };

  for (final style in MapStyle.values) {
    test('${style.name}: 처음 · 중간 · 끝 색이 바탕과 테두리에서 구분된다', () {
      final palette = RoutePalette.of(style);
      for (final t in [0.0, 0.5, 1.0]) {
        expect(
          _contrast(palette.at(t), palette.casing),
          greaterThanOrEqualTo(3),
          reason: '테두리 $t',
        );
        if (grounds[style] case final ground?) {
          expect(
            _contrast(palette.at(t), ground),
            greaterThanOrEqualTo(3),
            reason: '바탕 $t',
          );
        }
      }
    });

    test('${style.name}: 처음(파랑)과 끝(빨강)은 색조가 다르다', () {
      final palette = RoutePalette.of(style);
      expect(palette.start.b, greaterThan(palette.start.r));
      expect(palette.end.r, greaterThan(palette.end.b));
    });
  }
}

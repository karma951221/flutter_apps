import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/location/entity/map_style.dart';

/// 동선의 색 — 처음(파랑)에서 끝(빨강)으로. 바탕 타일의 밝기로 정하고 앱 테마와는 무관하다
/// (단순 · 기본 · 지형은 어두운 테마에서도 밝은 지도다). 색만으로 순서를 전하지 않는다 —
/// 화살표 · 번호와 함께 쓴다.
@immutable
class RoutePalette {
  const RoutePalette._({
    required this.start,
    required this.end,
    required this.casing,
  });

  factory RoutePalette.of(MapStyle style) => switch (style) {
    MapStyle.simple ||
    MapStyle.standard ||
    MapStyle.terrain => const RoutePalette._(
      start: AppColors.seed,
      end: AppColors.error,
      casing: _light,
    ),
    MapStyle.satellite || MapStyle.dark => RoutePalette._(
      start: Color.lerp(AppColors.seed, _light, _lift)!,
      end: Color.lerp(AppColors.error, _light, _lift)!,
      casing: _dark,
    ),
  };

  /// 테두리 색. 시각 토큰이 아니라 바탕 타일과 동선을 가르는 이 지도의 모양이다.
  static const _light = Color(0xFFFFFFFF);
  static const _dark = Color(0xFF101418);

  /// 어두운 바탕에서 선을 밝히는 정도.
  static const _lift = 0.4;

  final Color start;
  final Color end;

  /// 선 · 화살표를 바탕과 가르는 테두리.
  final Color casing;

  /// [progress] 0(처음) ~ 1(끝).
  Color at(double progress) => Color.lerp(start, end, progress)!;
}

import 'package:flutter/material.dart';

import '../../domain/settings/entity/app_settings.dart';

/// 프리셋마다 색의 씨앗과 만드는 방식. secondary · container · on 색은 모두 `ColorScheme.fromSeed` 가
/// 씨앗에서 짝을 맞춰 만든다(글자 대비는 `walk_theme_test.dart` 가 지킨다).
extension AppPaletteSeed on AppPalette {
  Color get seed => switch (this) {
    AppPalette.green => const Color(0xFF1D9E75),
    AppPalette.blue => const Color(0xFF1C7ED6),
    AppPalette.indigo => const Color(0xFF4263EB),
    AppPalette.violet => const Color(0xFF7048E8),
    AppPalette.pink => const Color(0xFFD6336C),
    AppPalette.red => const Color(0xFFE03131),
    AppPalette.orange => const Color(0xFFE8590C),
    AppPalette.graphite => const Color(0xFF495057),
  };

  /// 기본 방식(tonalSpot)은 채도를 낮춰 주황 · 빨강이 갈색이 된다 — 고른 색답게 vibrant 로 만든다.
  /// 초록은 처음부터 쓰던 색이라 그대로 둔다.
  DynamicSchemeVariant get variant => switch (this) {
    AppPalette.green => DynamicSchemeVariant.tonalSpot,
    AppPalette.graphite => DynamicSchemeVariant.monochrome,
    _ => DynamicSchemeVariant.vibrant,
  };
}

/// 지금 테마를 만든 앱 색. 늘 어두운 화면(스토리 뷰어)이 같은 색의 다크 테마를 찾는 데 쓴다.
@immutable
class WalkPalette extends ThemeExtension<WalkPalette> {
  const WalkPalette(this.palette);

  final AppPalette palette;

  @override
  WalkPalette copyWith() => this;

  @override
  WalkPalette lerp(ThemeExtension<WalkPalette>? other, double t) =>
      t < 0.5 || other is! WalkPalette ? this : other;
}

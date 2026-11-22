import 'package:flutter/material.dart';

/// 모닥 색 토큰 — [브랜드](../../../docs/brand.md) "색" 절의 표를 그대로 옮겼다.
///
/// 브랜드 불꽃(`#F2762E`)은 흰 글자 대비가 부족해 글자 바탕으로 쓰지 않는다 — 누를 수 있는
/// 것은 한 단계 짙은 [primary]다. 화면은 `Theme.of(context).colorScheme` 으로 읽고
/// `Colors.*` 를 직접 쓰지 않는다.
@immutable
class ModakColors {
  const ModakColors({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.outline,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.accent,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
  });

  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color outline;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;

  /// 불씨 — 강조 장식에만.
  final Color accent;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  /// 브랜드 원색. 로고 · 일러스트 · 배지에만 쓴다.
  static const night = Color(0xFF26324D);
  static const flame = Color(0xFFF2762E);
  static const ember = Color(0xFFFFC15E);
  static const person = Color(0xFFFFD9A8);

  /// 뒤에 앉은 사람 — 원근으로 한 톤 낮춘 사람색(아이콘 `#D9B48A`).
  static const personBack = Color(0xFFD9B48A);
  static const firewood = Color(0xFFA8714D);

  /// 스플래시 바탕 — 라이트 · 다크와 상관없이 항상 밤이다.
  static const splashBackground = Color(0xFF141A2A);

  static const light = ModakColors(
    background: Color(0xFFFFF8F1),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF6EBDD),
    outline: Color(0xFFE6D8C8),
    onSurface: Color(0xFF2A2420),
    onSurfaceVariant: Color(0xFF6B5F55),
    primary: Color(0xFFC2510F),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF26324D),
    onSecondary: Color(0xFFFFFFFF),
    accent: Color(0xFFFFC15E),
    success: Color(0xFF2F8F5B),
    warning: Color(0xFFB7791F),
    error: Color(0xFFC53030),
    info: Color(0xFF2B6CB0),
  );

  static const dark = ModakColors(
    background: Color(0xFF141A2A),
    surface: Color(0xFF1C2438),
    surfaceVariant: Color(0xFF26324D),
    outline: Color(0xFF3A4560),
    onSurface: Color(0xFFF3EADF),
    onSurfaceVariant: Color(0xFFB9B2A8),
    primary: Color(0xFFFF8A47),
    onPrimary: Color(0xFF2A1405),
    secondary: Color(0xFFFFC15E),
    onSecondary: Color(0xFF2A1E05),
    accent: Color(0xFFFFC870),
    success: Color(0xFF6FCF97),
    warning: Color(0xFFF6C35B),
    error: Color(0xFFFF7B7B),
    info: Color(0xFF7FB2F0),
  );

  static ModakColors of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// 이 토큰으로 만든 [ColorScheme]. 표에 없는 역할은 가까운 토큰으로 채운다.
  ColorScheme scheme(Brightness brightness) => ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: surfaceVariant,
    onPrimaryContainer: onSurface,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: surfaceVariant,
    onSecondaryContainer: onSurface,
    tertiary: accent,
    onTertiary: onSecondary,
    error: error,
    onError: onPrimary,
    surface: surface,
    onSurface: onSurface,
    surfaceContainerLowest: background,
    surfaceContainerLow: background,
    surfaceContainer: surface,
    surfaceContainerHigh: surfaceVariant,
    surfaceContainerHighest: surfaceVariant,
    onSurfaceVariant: onSurfaceVariant,
    outline: outline,
    outlineVariant: outline,
    inverseSurface: onSurface,
    onInverseSurface: background,
    inversePrimary: dark == this ? light.primary : dark.primary,
  );
}

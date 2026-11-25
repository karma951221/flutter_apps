import 'package:flutter/material.dart';

/// 일정 분류 색 8개(0~7) — 월 칸 막대 · 행 띠 · 분류 고르기가 쓴다.
///
/// 분류는 색을 번호로만 들고 있고, 실제 색은 테마 밝기에 맞춰 여기서 고른다.
/// 라이트는 짙은 색 + 흰 글자, 다크는 옅은 색 + 어두운 글자라 둘 다
/// 바탕과 3:1 이상, 막대 글자와 4.5:1 이상이다(`schedule_colors_test.dart`).
/// 값은 [AppColors] 가 쓰는 Open Color 계열에서 골랐다.
@immutable
class ScheduleColors extends ThemeExtension<ScheduleColors> {
  /// 분류가 고를 수 있는 색 수.
  static const count = 8;

  final List<Color> _colors;
  final Color _on;

  /// 라이트: 막대 글자는 흰색.
  static const light = ScheduleColors._([
    Color(0xFF1864AB), // 파랑 — 기본 분류
    Color(0xFFC92A2A), // 빨강
    Color(0xFF2B7A2B), // 초록
    Color(0xFFB35A00), // 주황
    Color(0xFF862E9C), // 보라
    Color(0xFF0B7285), // 청록(시안)
    Color(0xFFC2255C), // 분홍
    Color(0xFF76680A), // 올리브
  ], Color(0xFFFFFFFF));

  /// 다크: 막대 글자는 거의 검정.
  static const dark = ScheduleColors._([
    Color(0xFF74C0FC),
    Color(0xFFFF8787),
    Color(0xFF8CE99A),
    Color(0xFFFF922B),
    Color(0xFFE599F7),
    Color(0xFF66D9E8),
    Color(0xFFF06595),
    Color(0xFFFFE066),
  ], Color(0xFF101412));

  const ScheduleColors._(this._colors, this._on);

  static int _safe(int index) => index >= 0 && index < count ? index : 0;

  /// 분류 색. 범위 밖(옛 백업 · 깨진 값)은 0번 색.
  Color of(int index) => _colors[_safe(index)];

  /// [of] 색 위에 놓는 글자 · 아이콘 색.
  Color onColor(int index) => _on;

  @override
  ScheduleColors copyWith() => this;

  @override
  ScheduleColors lerp(ThemeExtension<ScheduleColors>? other, double t) {
    if (other is! ScheduleColors) return this;
    return ScheduleColors._([
      for (var i = 0; i < count; i++)
        Color.lerp(_colors[i], other._colors[i], t)!,
    ], Color.lerp(_on, other._on, t)!);
  }

  @override
  bool operator ==(Object other) =>
      other is ScheduleColors && other._on == _on && _sameColors(other._colors);

  bool _sameColors(List<Color> o) {
    for (var i = 0; i < count; i++) {
      if (o[i] != _colors[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(_on, Object.hashAll(_colors));
}

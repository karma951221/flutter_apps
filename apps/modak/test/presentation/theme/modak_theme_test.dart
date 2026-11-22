import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/presentation/theme/modak_theme.dart';

void main() {
  test('라이트 · 다크가 브랜드 토큰을 쓴다', () {
    final light = ModakTheme.light();
    final dark = ModakTheme.dark();

    expect(light.colorScheme.brightness, Brightness.light);
    expect(light.colorScheme.primary, const Color(0xFFC2510F));
    expect(light.scaffoldBackgroundColor, const Color(0xFFFFF8F1));
    expect(dark.colorScheme.brightness, Brightness.dark);
    expect(dark.colorScheme.primary, const Color(0xFFFF8A47));
    expect(dark.scaffoldBackgroundColor, const Color(0xFF141A2A));
    expect(
      dark.extension<AppStatusColors>()!.error.background,
      const Color(0xFFFF7B7B),
    );
  });
}

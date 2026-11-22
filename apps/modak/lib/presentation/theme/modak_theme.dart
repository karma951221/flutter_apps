import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'modak_colors.dart';

export 'modak_colors.dart';

/// 모닥 테마. 1단계는 색만 브랜드 토큰으로 맞추고, 서체 · 컴포넌트 모양은 2단계에서 다듬는다.
abstract final class ModakTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colors = ModakColors.of(brightness);
    final scheme = colors.scheme(brightness);
    // 상태 색은 브랜드 표 값을 바탕으로, 글자는 primary 위 글자색으로(라이트 흰색 · 다크 짙은 갈색).
    AppStatusColorPair pair(Color background) => AppStatusColorPair(
      background: background,
      foreground: colors.onPrimary,
    );
    final status = AppStatusColors(
      info: pair(colors.info),
      success: pair(colors.success),
      warning: pair(colors.warning),
      error: pair(colors.error),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      extensions: [status],
    );
  }
}

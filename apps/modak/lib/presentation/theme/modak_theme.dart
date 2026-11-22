import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'modak_colors.dart';
import 'modak_size.dart';

export 'modak_colors.dart';
export 'modak_size.dart';

/// 모닥 테마. 컴포넌트 모양(버튼 · 입력칸 · 스낵바 · 목록 행)은 design_system [AppTheme]
/// 을 그대로 물려받고, 색만 브랜드 토큰으로 바꾼다.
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
    final base = brightness == Brightness.dark
        ? AppTheme.dark()
        : AppTheme.light();
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      extensions: [status],
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: colors.background,
        foregroundColor: colors.onSurface,
        surfaceTintColor: colors.background,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.surfaceVariant,
        surfaceTintColor: colors.surface,
      ),
      snackBarTheme: base.snackBarTheme.copyWith(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        closeIconColor: scheme.onInverseSurface,
      ),
      dividerTheme: DividerThemeData(color: colors.outline),
      // 날짜 · 시간 고르기의 취소 · 확인은 테마 TextButton(폭 꽉 채움)을 물려받아
      // 세로로 쌓였다 — AppButton(compact: true) 와 같은 최소 크기로 되돌린다.
      datePickerTheme: DatePickerThemeData(
        cancelButtonStyle: _pickerAction,
        confirmButtonStyle: _pickerAction,
      ),
      timePickerTheme: TimePickerThemeData(
        cancelButtonStyle: _pickerAction,
        confirmButtonStyle: _pickerAction,
      ),
    );
  }

  static final _pickerAction = TextButton.styleFrom(
    minimumSize: const Size(
      ModakSize.dialogActionMinWidth,
      ModakSize.dialogActionHeight,
    ),
  );
}

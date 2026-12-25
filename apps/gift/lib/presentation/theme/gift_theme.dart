import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 선물장부 테마. 모양은 design_system 을 물려받고 색만 바꾼다. 부의금도 적는 앱이라
/// 들뜨지 않은 자두색을 쓴다.
abstract final class GiftTheme {
  static const seed = Color(0xFF7D4E68);

  static ThemeData light() => _withPickers(AppTheme.light(seedColor: seed));
  static ThemeData dark() => _withPickers(AppTheme.dark(seedColor: seed));

  /// 날짜 고르기의 버튼은 테마 TextButton(폭 꽉 채움)을 물려받아 세로로 쌓인다.
  static ThemeData _withPickers(ThemeData base) => base.copyWith(
    datePickerTheme: DatePickerThemeData(
      cancelButtonStyle: _pickerAction,
      confirmButtonStyle: _pickerAction,
    ),
  );

  static final _pickerAction = TextButton.styleFrom(
    minimumSize: const Size(64, 40),
  );
}

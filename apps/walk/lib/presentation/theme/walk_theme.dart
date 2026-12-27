import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/settings/entity/app_settings.dart';
import 'chat_vendor_colors.dart';
import 'schedule_colors.dart';
import 'walk_palette.dart';

/// 걷기 앱 톤 — 사용자가 고른 앱 색([AppPalette], 기본 청록빛 초록). 다른 앱과 공유하지 않으므로 design_system 이 아니라 여기 둔다.
///
/// 시트 · 카드 · 다이얼로그 · 칩 모양도 여기서 얹는다. 공유 `AppTheme` 에 넣으면
/// 트레이더 · pawlog 화면 모양까지 바뀌므로 걷기 앱에서만 `copyWith` 로 덧씌운다
/// (기준: [walk UI 가이드](../../../docs/ui-guide.md)).
abstract final class WalkTheme {
  static ThemeData light([AppPalette palette = AppPalette.green]) =>
      _light[palette] ??= _components(
        AppTheme.light(seedColor: palette.seed, variant: palette.variant),
        palette,
      );

  static ThemeData dark([AppPalette palette = AppPalette.green]) =>
      _dark[palette] ??= _components(
        AppTheme.dark(seedColor: palette.seed, variant: palette.variant),
        palette,
      );

  /// 지금 테마와 같은 앱 색의 다크 — 라이트에서도 늘 어두운 화면 · 사진 위 표시용.
  static ThemeData darkOf(BuildContext context) => dark(
    Theme.of(context).extension<WalkPalette>()?.palette ?? AppPalette.green,
  );

  /// 색 계산이 가벼운 일이 아니라 한 번 만든 테마를 둔다 — 전환하는 동안 매 프레임 다시 부른다.
  static final _light = <AppPalette, ThemeData>{};
  static final _dark = <AppPalette, ThemeData>{};

  static ThemeData _components(ThemeData base, AppPalette palette) {
    final scheme = base.colorScheme;
    return base.copyWith(
      // copyWith 는 확장을 통째로 바꾸므로 공유 테마가 넣은 것(AppStatusColors)을 잇는다.
      extensions: [
        ...base.extensions.values,
        WalkPalette(palette),
        scheme.brightness == Brightness.dark
            ? ScheduleColors.dark
            : ScheduleColors.light,
        scheme.brightness == Brightness.dark
            ? ChatVendorColors.dark
            : ChatVendorColors.light,
      ],
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        shape: appSheetShape,
        clipBehavior: Clip.antiAlias,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
      ),
      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Icon(Icons.check)
              : null,
        ),
      ),
    );
  }
}

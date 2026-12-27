import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/settings/entity/app_settings.dart';
import 'package:walk/presentation/theme/walk_theme.dart';

void main() {
  test('walk 테마는 초록 시드다', () {
    expect(
      WalkTheme.light().colorScheme.primary,
      ColorScheme.fromSeed(seedColor: const Color(0xFF1D9E75)).primary,
    );
  });

  test('시트 · 카드 · 다이얼로그 모양을 걷기 테마에서만 얹는다', () {
    for (final theme in [WalkTheme.light(), WalkTheme.dark()]) {
      final scheme = theme.colorScheme;
      expect(theme.bottomSheetTheme.showDragHandle, isTrue);
      expect(theme.bottomSheetTheme.shape, appSheetShape);
      expect(theme.cardTheme.elevation, 0);
      expect(theme.cardTheme.color, scheme.surfaceContainerLow);
      expect(
        theme.cardTheme.shape,
        const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      );
      expect(
        theme.dialogTheme.shape,
        const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      );
    }
    // 공유 테마는 그대로 — 다른 앱 모양이 바뀌지 않는다.
    expect(AppTheme.light().cardTheme.elevation, isNull);
    expect(AppTheme.light().bottomSheetTheme.showDragHandle, isNull);
  });

  double contrast(Color a, Color b) {
    final (x, y) = (a.computeLuminance(), b.computeLuminance());
    return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
  }

  test('색마다 primary 가 다르고, 짝이 되는 글자색은 라이트 · 다크 모두 4.5:1 이상', () {
    for (final build in [WalkTheme.light, WalkTheme.dark]) {
      final primaries = <Color>{};
      final secondaries = <Color>{};
      for (final palette in AppPalette.values) {
        final c = build(palette).colorScheme;
        primaries.add(c.primary);
        secondaries.add(c.secondaryContainer);
        for (final (name, bg, on) in [
          ('primary', c.primary, c.onPrimary),
          ('primaryContainer', c.primaryContainer, c.onPrimaryContainer),
          ('secondary', c.secondary, c.onSecondary),
          ('secondaryContainer', c.secondaryContainer, c.onSecondaryContainer),
          ('tertiary', c.tertiary, c.onTertiary),
          ('surface', c.surface, c.onSurface),
        ]) {
          expect(
            contrast(bg, on),
            greaterThanOrEqualTo(4.5),
            reason: '${palette.name} ${c.brightness.name} $name',
          );
        }
      }
      expect(primaries, hasLength(AppPalette.values.length));
      expect(secondaries, hasLength(AppPalette.values.length));
    }
  });

  test('한 번 만든 테마는 다시 만들지 않는다(전환 중 매 프레임 부른다)', () {
    expect(
      identical(
        WalkTheme.dark(AppPalette.blue),
        WalkTheme.dark(AppPalette.blue),
      ),
      isTrue,
    );
  });

  testWidgets('darkOf 는 지금 고른 색의 다크 테마', (tester) async {
    late ThemeData dark;
    await tester.pumpWidget(
      Theme(
        data: WalkTheme.light(AppPalette.pink),
        child: Builder(
          builder: (context) {
            dark = WalkTheme.darkOf(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(dark, WalkTheme.dark(AppPalette.pink));
  });
}

import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/settings/entity/app_settings.dart';
import '../../theme/walk_theme.dart';
import '../cubit/app_palette_cubit.dart';

/// 앱 색 고르기 — 프리셋 동그라미. 동그라미 색은 고르면 실제로 쓰일 primary 다(라이트 · 다크 따라).
class PalettePicker extends StatelessWidget {
  const PalettePicker({super.key});

  static String _label(AppLocalizations l10n, AppPalette palette) =>
      switch (palette) {
        AppPalette.green => l10n.walkPaletteGreen,
        AppPalette.blue => l10n.walkPaletteBlue,
        AppPalette.indigo => l10n.walkPaletteIndigo,
        AppPalette.violet => l10n.walkPaletteViolet,
        AppPalette.pink => l10n.walkPalettePink,
        AppPalette.red => l10n.walkPaletteRed,
        AppPalette.orange => l10n.walkPaletteOrange,
        AppPalette.graphite => l10n.walkPaletteGraphite,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.walkSettingsPalette, style: theme.textTheme.bodyLarge),
          BlocBuilder<AppPaletteCubit, AppPalette>(
            builder: (context, selected) => Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final palette in AppPalette.values)
                  _Swatch(
                    key: Key('settings-palette-${palette.name}'),
                    label: _label(l10n, palette),
                    scheme:
                        (dark
                                ? WalkTheme.dark(palette)
                                : WalkTheme.light(palette))
                            .colorScheme,
                    selected: palette == selected,
                    onTap: () => unawaited(
                      context.read<AppPaletteCubit>().select(palette),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.scheme,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final ColorScheme scheme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    child: Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: SizedBox.square(
        dimension: kMinInteractiveDimension,
        child: Material(
          color: scheme.primary,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: selected ? Icon(Icons.check, color: scheme.onPrimary) : null,
          ),
        ),
      ),
    ),
  );
}

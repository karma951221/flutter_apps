import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translation.dart';

/// 메뉴 항목 한 줄 — 원문 · 읽는 법 · 가격 / 번역 / 설명. 고르면(수량 ≥ 1) 수량 조절이 붙는다.
class TranslationItemTile extends StatelessWidget {
  const TranslationItemTile({
    required this.item,
    required this.count,
    required this.onTap,
    required this.onLongPress,
    required this.onLess,
    required this.onMore,
    super.key,
  });

  final TranslationItem item;
  final int count;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onLess;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final picked = count > 0;
    return Material(
      type: picked ? MaterialType.canvas : MaterialType.transparency,
      color: picked ? scheme.secondaryContainer : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(item.tr, style: theme.textTheme.titleMedium),
                  ),
                  if (item.price.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.sm),
                      child: Text(
                        item.price,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: item.orig),
                    if (item.reading.isNotEmpty)
                      TextSpan(
                        text: '  ${item.reading}',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
                style: theme.textTheme.bodyMedium,
              ),
              if (item.desc.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    item.desc,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (picked)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      tooltip: l10n.walkTranslateLess,
                      onPressed: onLess,
                    ),
                    Text('×$count', style: theme.textTheme.titleMedium),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      tooltip: l10n.walkTranslateMore,
                      onPressed: onMore,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 안내문 · 표지 같은 글 한 줄 — 번역 위, 원문 아래.
class TranslationTextTile extends StatelessWidget {
  const TranslationTextTile({
    required this.text,
    required this.onLongPress,
    super.key,
  });

  final TranslationText text;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppListTile(
      title: Text(text.tr),
      subtitle: Text(
        text.orig,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      onLongPress: onLongPress,
    );
  }
}

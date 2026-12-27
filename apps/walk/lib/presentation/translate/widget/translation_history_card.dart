import 'dart:async';
import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translation.dart';
import '../../../domain/translate/translation_search.dart';
import '../../common/row_actions_sheet.dart';
import '../format/translate_format.dart';
import '../page/translation_result_page.dart';
import '../translate_actions.dart';

/// 기록 한 장 — 번역한 자리의 사진 · 첫 항목들 · 언어 · 날짜. 두 칸 격자에 놓는다. 누르면 결과, 길게 누르면 [지우기](UI 가이드 '행 단위 동작').
class TranslationHistoryCard extends StatelessWidget {
  const TranslationHistoryCard({required this.translation, this.match, super.key});

  final Translation translation;

  /// 찾는 말이 든 곳. 있으면 첫 항목들 대신 보인다 — 왜 나왔는지 알 수 있게.
  final String? match;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = translation;
    final firsts = t.lines
        .where((l) => l is! TranslationSection)
        .take(2)
        .map((l) => l.tr)
        .join(' · ');
    final title = switch (t.status) {
      _ when match != null => match!,
      _ when firsts.isNotEmpty => firsts,
      TranslationStatus.streaming => l10n.walkTranslateWorking,
      TranslationStatus.none => l10n.walkTranslateNone,
      TranslationStatus.same => l10n.walkTranslateSame(
        translateLanguageName(t.targetLang),
      ),
      _ => l10n.walkTranslateFailed,
    };
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final pair = languagePairOf(t);
    return Card(
      key: ValueKey('translate-history-${t.id}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => TranslationResultPage.open(context, t.id),
        onLongPress: () => unawaited(_actions(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ColoredBox(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Image.file(
                  File(t.photoPath),
                  fit: BoxFit.cover,
                  // 사진 한가운데가 아니라 번역한 자리가 보이게.
                  alignment: Alignment(
                    t.rect.left + t.rect.right - 1,
                    t.rect.top + t.rect.bottom - 1,
                  ),
                  cacheWidth: 480,
                  errorBuilder: (_, _, _) => const Icon(Icons.image_outlined),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (pair != null)
                    Text(
                      languagePairLabel(pair),
                      style: caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    translateWhen(locale, t.createdAt),
                    style: caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _actions(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final delete = await showRowActions<bool>(
      context,
      title: translateHeadline(l10n, translation),
      actions: [
        RowAction(
          key: const Key('translate-row-delete'),
          value: true,
          label: l10n.walkTranslateDelete,
          icon: Icons.delete_outline,
          isDestructive: true,
        ),
      ],
    );
    if (delete == true && context.mounted) {
      await deleteTranslation(context, translation);
    }
  }
}

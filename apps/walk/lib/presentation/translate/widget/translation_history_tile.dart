import 'dart:async';
import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translation.dart';
import '../../common/row_actions_sheet.dart';
import '../format/translate_format.dart';
import '../page/translation_result_page.dart';
import '../translate_actions.dart';

/// 기록 한 줄 — 썸네일 · 첫 항목들 · 언어 · 시각. 누르면 결과, 길게 누르면 [지우기](UI 가이드 '행 단위 동작').
class TranslationHistoryTile extends StatelessWidget {
  const TranslationHistoryTile({required this.translation, super.key});

  final Translation translation;

  static const _thumb = 56.0;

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
      _ when firsts.isNotEmpty => firsts,
      TranslationStatus.streaming => l10n.walkTranslateWorking,
      TranslationStatus.none => l10n.walkTranslateNone,
      TranslationStatus.same => l10n.walkTranslateSame(
        translateLanguageName(t.targetLang),
      ),
      _ => l10n.walkTranslateFailed,
    };
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppListTile(
      key: ValueKey('translate-history-${t.id}'),
      leading: ClipRRect(
        borderRadius: AppRadius.smAll,
        child: SizedBox.square(
          dimension: _thumb,
          child: Image.file(
            File(t.photoPath),
            fit: BoxFit.cover,
            cacheWidth: 168,
            errorBuilder: (_, _, _) => const Icon(Icons.image_outlined),
          ),
        ),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${translateHeadline(l10n, t)} · ${translateWhen(locale, t.createdAt)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => TranslationResultPage.open(context, t.id),
      onLongPress: () => unawaited(_actions(context)),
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

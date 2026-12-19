import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translation.dart';

/// 고른 항목 — 줄과 수량.
typedef PickedLine = ({TranslationLine line, int count});

/// 직원에게 보여주기(D12) — 고른 항목의 원문을 화면 가득 큰 글씨로, 수량과 함께. 번역은 작게 아래.
class TranslationShowPage extends StatelessWidget {
  const TranslationShowPage({required this.picked, super.key});

  final List<PickedLine> picked;

  static Future<void> open(BuildContext context, List<PickedLine> picked) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => TranslationShowPage(picked: picked),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.walkTranslateShowTitle)),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: picked.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
        itemBuilder: (context, i) {
          final p = picked[i];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      p.line.orig,
                      style: theme.textTheme.displaySmall,
                    ),
                  ),
                  Text(
                    '×${p.count}',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              Text(
                p.line.tr,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

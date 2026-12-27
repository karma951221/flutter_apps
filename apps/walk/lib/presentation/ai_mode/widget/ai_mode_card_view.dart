import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/ai_action/ai_action.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../cubit/ai_mode_state.dart';

/// AI 모드 카드 한 장 — 저장한 일(결과 카드, [되돌리기])이나 확인을 기다리는 일(확인 카드).
class AiModeCardView extends StatelessWidget {
  const AiModeCardView({
    required this.card,
    required this.onUndo,
    required this.onConfirm,
    super.key,
  });

  final AiModeCard card;
  final VoidCallback onUndo;
  final ValueChanged<bool> onConfirm;

  @override
  Widget build(BuildContext context) => switch (card) {
    AiModeCard(:final receipt?) => _ReceiptCard(
      receipt: receipt,
      status: card.status,
      onUndo: onUndo,
    ),
    AiModeCard(:final preview?) => _ConfirmCard(
      preview: preview,
      status: card.status,
      onConfirm: onConfirm,
    ),
    _ => const SizedBox.shrink(),
  };
}

/// 카드 라벨의 키(`<기능>_<동사>`) — l10n select 가 받는다.
String aiActionKey(AiActionArea area, AiActionVerb verb) =>
    '${area.name}_${verb.name}';

IconData _iconOf(AiActionArea area) => switch (area) {
  AiActionArea.event => Icons.event_outlined,
  AiActionArea.todo => Icons.check_box_outlined,
  AiActionArea.alarm => Icons.alarm_outlined,
  AiActionArea.diary => Icons.auto_stories_outlined,
  AiActionArea.walk => Icons.directions_walk_outlined,
  AiActionArea.settings => Icons.palette_outlined,
  AiActionArea.gift => Icons.card_giftcard_outlined,
};

/// 결과 카드에 보일 제목. 설정은 도메인이 값 이름(`dark`)을 주므로 화면 말로 바꾼다.
String _receiptTitle(AppLocalizations l10n, AiActionReceipt r) =>
    switch ((r.area, r.title)) {
      (AiActionArea.settings, 'system') => l10n.walkSettingsThemeSystem,
      (AiActionArea.settings, 'light') => l10n.walkSettingsThemeLight,
      (AiActionArea.settings, 'dark') => l10n.walkSettingsThemeDark,
      _ => r.title,
    };

/// 카드의 시각 줄. 옮겼으면 "12월 19일 (금) 14:00 → 15:00".
String? aiReceiptWhen(String locale, AiActionReceipt r) {
  final when = r.when;
  if (when == null) return null;
  // 주고받은 날은 몇 해 전일 수 있어 연도까지 보인다.
  final date = r.area == AiActionArea.gift
      ? DateFormat.yMMMEd(locale)
      : DateFormat.MMMEd(locale);
  final time = DateFormat.Hm(locale);
  String full(DateTime t) =>
      r.allDay ? date.format(t) : '${date.format(t)} ${time.format(t)}';
  final previous = r.previousWhen;
  if (previous == null) return full(when);
  if (!r.allDay && dayNumber(previous) == dayNumber(when)) {
    return '${date.format(when)} ${time.format(previous)} → ${time.format(when)}';
  }
  return '${full(previous)} → ${full(when)}';
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({
    required this.receipt,
    required this.status,
    required this.onUndo,
  });

  final AiActionReceipt receipt;
  final AiModeCardStatus status;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final undone = status == AiModeCardStatus.undone;
    final when = aiReceiptWhen(l10n.localeName, receipt);
    // 이름 없는 알람처럼 제목이 비면 시각 줄을 제목으로 올린다.
    final named = receipt.title.trim().isNotEmpty;
    final shown = _receiptTitle(l10n, receipt);
    final title = !named
        ? when ?? ''
        : receipt.count > 1
        ? l10n.walkAiModeTitleMore(shown, receipt.count - 1)
        : shown;
    final trailing = switch (status) {
      AiModeCardStatus.saved when receipt.undo != null => AppButton.text(
        label: l10n.walkAiModeUndo,
        onPressed: onUndo,
        compact: true,
      ),
      AiModeCardStatus.undoing => const Padding(
        padding: EdgeInsets.all(AppSpacing.sm),
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      AiModeCardStatus.undone => Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Text(
          l10n.walkAiModeUndone,
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      _ => null,
    };
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(_iconOf(receipt.area), color: scheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Opacity(
                opacity: undone ? 0.5 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.walkAiModeAction(
                        aiActionKey(receipt.area, receipt.verb),
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        decoration: undone ? TextDecoration.lineThrough : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (named && when != null)
                      Text(
                        when,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (status == AiModeCardStatus.undoFailed)
                      Text(
                        l10n.walkAiModeUndoFailed,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _ConfirmCard extends StatelessWidget {
  const _ConfirmCard({
    required this.preview,
    required this.status,
    required this.onConfirm,
  });

  final AiActionPreview preview;
  final AiModeCardStatus status;
  final ValueChanged<bool> onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final deleting = preview.verb == AiActionVerb.deleted;
    final more = preview.count - preview.titles.length;
    final note = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  deleting
                      ? Icons.delete_outline
                      : Icons.edit_calendar_outlined,
                  color: deleting ? scheme.error : scheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.walkAiModeConfirmTitle(
                      aiActionKey(preview.area, preview.verb),
                      preview.count,
                    ),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final title in preview.titles)
              Text(
                '· $title',
                style: theme.textTheme.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            if (more > 0)
              Text('· ${l10n.walkAiModeMoreTitles(more)}', style: note),
            if (preview.series) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.walkAiModeSeries, style: note),
            ],
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: switch (status) {
                AiModeCardStatus.confirming => Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    AppButton.text(
                      label: l10n.walkAiModeCancel,
                      onPressed: () => onConfirm(false),
                      compact: true,
                    ),
                    AppButton.primary(
                      label: deleting
                          ? l10n.walkAiModeDelete
                          : l10n.walkAiModeApply,
                      onPressed: () => onConfirm(true),
                      compact: true,
                      style: deleting
                          ? FilledButton.styleFrom(
                              backgroundColor: scheme.error,
                              foregroundColor: scheme.onError,
                            )
                          : null,
                    ),
                  ],
                ),
                AiModeCardStatus.applying => const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                AiModeCardStatus.declined => Text(
                  l10n.walkAiModeDeclined,
                  style: note,
                ),
                _ => Text(
                  l10n.walkAiModeFailed,
                  style: note?.copyWith(color: scheme.error),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

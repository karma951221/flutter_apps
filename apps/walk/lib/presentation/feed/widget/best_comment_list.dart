import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/feed/feed_post.dart';

/// 카드 아래 베스트 댓글 묶음. 댓글마다 오른쪽에 답글 수.
class BestCommentList extends StatelessWidget {
  const BestCommentList({required this.comments, super.key});

  /// 보여 줄 최대 개수.
  static const maxCount = 5;

  final List<BestComment> comments;

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: theme.textTheme.titleSmall?.fontSize,
              color: scheme.primary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l10n.walkFunFeedBestComments,
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final c in comments.take(maxCount))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(c.text, style: theme.textTheme.bodyMedium),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.walkFunFeedReplies(c.replies),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

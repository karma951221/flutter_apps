import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/persona/answer_feedback.dart';

/// 저장된 답 말풍선 아래 좋아요 · 싫어요(설계 2026-12-19 §3.1). 고른 쪽만 채운 아이콘.
///
/// 공통 위젯에 "아이콘 토글"이 없다 — [AppCountAction] 은 개수가 필수라 맞지 않아 물어보기 전용으로 둔다.
class AnswerFeedbackBar extends StatelessWidget {
  const AnswerFeedbackBar({
    required this.rating,
    required this.onRate,
    super.key,
  });

  /// 지금 평가. null 이면 둘 다 빈 아이콘.
  final AnswerRating? rating;

  /// 누른 쪽. 같은 쪽을 다시 누르면 취소는 부르는 쪽이 정한다.
  final ValueChanged<AnswerRating> onRate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget button(AnswerRating value) {
      final selected = rating == value;
      final up = value == AnswerRating.up;
      return IconButton(
        key: Key('chat-feedback-${value.name}'),
        tooltip: up ? l10n.walkChatFeedbackLike : l10n.walkChatFeedbackDislike,
        isSelected: selected,
        visualDensity: VisualDensity.compact,
        iconSize: AppSpacing.md + AppSpacing.xs,
        color: scheme.onSurfaceVariant,
        selectedIcon: Icon(
          up ? Icons.thumb_up : Icons.thumb_down,
          color: scheme.primary,
        ),
        icon: Icon(up ? Icons.thumb_up_outlined : Icons.thumb_down_outlined),
        onPressed: () => onRate(value),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [button(AnswerRating.up), button(AnswerRating.down)],
    );
  }
}

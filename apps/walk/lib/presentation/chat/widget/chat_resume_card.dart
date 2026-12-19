import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/entity/conversation.dart';

/// 첫 화면 아래(입력칸 바로 위)의 이어가기 카드 한 장 — 제목 · `이어서 대화하기 · n분 전`.
/// 누르면 그 대화를 연다. 추천 질문이 주인공이라 한 줄 행 하나로만 둔다.
class ChatResumeCard extends StatelessWidget {
  const ChatResumeCard({
    required this.conversation,
    required this.now,
    required this.onTap,
    super.key = const Key('chat-resume-card'),
  });

  final Conversation conversation;

  /// 상대 시각의 기준(Clock).
  final DateTime now;
  final VoidCallback onTap;

  /// `방금`(1분 안) · `n분 전`. 카드는 1시간 안의 대화에만 뜬다.
  static String relative(AppLocalizations l10n, DateTime at, DateTime now) {
    final ago = now.difference(at);
    if (ago < const Duration(minutes: 1)) return l10n.walkChatResumeJustNow;
    return l10n.walkChatResumeMinutesAgo(ago.inMinutes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: AppListTile(
          leading: Icon(
            Icons.history,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          title: Text(
            conversation.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            l10n.walkChatResumeSubtitle(
              relative(l10n, conversation.updatedAt, now),
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}

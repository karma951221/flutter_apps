import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/chat/entity/chat_message.dart';
import '../../common/date_label.dart';
import '../../common/labels.dart';
import '../../theme/modak_theme.dart';

/// 채팅 한 줄 — 내 메시지는 오른쪽, 남의 메시지는 왼쪽(아바타 · 닉네임), 시스템 메시지는
/// 가운데 작은 글씨(design.md §3 채팅).
class ChatMessageRow extends StatelessWidget {
  const ChatMessageRow({
    required this.message,
    required this.showSender,
    this.onLongPress,
    this.onOpenSender,
    super.key,
  });

  final ChatMessage message;

  /// 남의 메시지 묶음의 첫 줄 — 아바타 · 닉네임을 그린다.
  final bool showSender;

  /// 사람 메시지를 길게 눌렀다(내 것 지우기 · 남의 것 신고 · 차단).
  final VoidCallback? onLongPress;

  /// 아바타 · 닉네임을 눌렀다.
  final VoidCallback? onOpenSender;

  @override
  Widget build(BuildContext context) => switch (message.kind) {
    MessageKind.system => _SystemLine(body: message.body),
    MessageKind.text when message.isMine => _mine(context),
    MessageKind.text => _others(context),
  };

  Widget _mine(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.xs,
      AppSpacing.md,
      AppSpacing.xs,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _Time(message.createdAt),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: _Bubble(
            body: message.body,
            isMine: true,
            onLongPress: onLongPress,
          ),
        ),
      ],
    ),
  );

  Widget _others(BuildContext context) {
    final theme = Theme.of(context);
    final nickname = message.senderNickname ?? ModakLabels.unknownNickname;
    const avatarSize = ModakSize.avatarList * 2;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        showSender ? AppSpacing.sm : AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showSender)
            GestureDetector(
              key: Key('message-avatar-${message.id}'),
              onTap: onOpenSender,
              child: AppAvatar(
                nickname: nickname,
                imageUrl: message.senderAvatarUrl,
                radius: ModakSize.avatarList,
              ),
            )
          else
            const SizedBox(width: avatarSize),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showSender)
                  GestureDetector(
                    onTap: onOpenSender,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Text(
                        nickname,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: _Bubble(
                        body: message.body,
                        isMine: false,
                        onLongPress: onLongPress,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _Time(message.createdAt),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 날짜가 바뀌는 자리의 가운데 띠.
class ChatDaySeparator extends StatelessWidget {
  const ChatDaySeparator(this.day, {super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) => _SystemLine(body: DateLabel.day(day));
}

class _SystemLine extends StatelessWidget {
  const _SystemLine({required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.sm,
      ),
      child: Center(
        child: Text(
          body,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.body,
    required this.isMine,
    required this.onLongPress,
  });

  final String body;
  final bool isMine;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return GestureDetector(
      onLongPress: onLongPress,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isMine ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: AppRadius.lgAll,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isMine ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _Time extends StatelessWidget {
  const _Time(this.at);

  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      DateLabel.time(at),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

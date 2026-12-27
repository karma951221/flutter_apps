import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/ai_action/speech_input.dart';
import '../../../domain/chat/attachment/chat_attachment.dart';
import '../../common/speech_typing.dart';
import 'attachment_chip.dart';

/// 질문 입력칸 + 전송 버튼. [busy](답하는 중)면 전송 자리에 [■ 멈춤] — 입력은 계속 할 수 있다.
/// [enabled] 가 false 면(저장된 대화를 읽는 중) 입력칸과 전송이 꺼져 보인다.
/// [preparing] 이면(보내기 전 첨부 사본을 넣는 중) 전송 · 첨부 빼기만 꺼진다 — 글은 계속 쓴다.
///
/// [restoredDraft] 가 새로 오면(글 없이 멈춰 되돌린 질문) 비어 있는 입력칸만 채우고
/// [onDraftRestored] 를 부른다. 쓰던 글이 있으면 덮어쓰지 않는다.
///
/// 키보드 동작 키는 줄바꿈이고, 보내기는 화면의 [보내기] 버튼으로만 한다. 입력칸은 5줄까지
/// 커지고 그 뒤로는 안에서 스크롤된다. 양옆 버튼은 커진 입력칸의 아래쪽에 맞춘다.
///
/// [onAttach] 가 있으면 입력칸 바깥 왼쪽에 [＋]. [canAttach] 가 false 면 꺼지고 툴팁이
/// [attachBlockedReason]. 담긴 [attachments] 는 입력칸 위에 칩(✕ 로 빼기)으로 보이고,
/// 첨부가 있으면 글이 비어도 보낸다(빈 글 그대로 [onSend]).
///
/// [speech] 가 있으면 보낼 것이 없을 때 전송 자리에 마이크(말로 하기). 알아들은 말은 칸에만 적는다.
class ChatInput extends StatefulWidget {
  const ChatInput({
    required this.busy,
    required this.onSend,
    required this.onStop,
    this.restoredDraft,
    this.onDraftRestored,
    this.enabled = true,
    this.preparing = false,
    this.attachments = const [],
    this.onRemoveAttachment,
    this.onAttach,
    this.canAttach = true,
    this.attachBlockedReason,
    this.speech,
    super.key,
  });

  final bool busy;

  /// false 면 입력 · 전송을 받지 않는다.
  final bool enabled;

  /// true 면 전송 · 첨부 빼기를 받지 않는다(입력칸 글은 비우지 않는다).
  final bool preparing;
  final ValueChanged<String> onSend;
  final VoidCallback onStop;

  /// 입력칸에 되돌릴 질문.
  final String? restoredDraft;

  /// [restoredDraft] 를 처리했다(채웠거나 덮어쓰지 않기로 했다).
  final VoidCallback? onDraftRestored;

  /// 다음 질문과 함께 보낼 첨부.
  final List<ChatAttachmentRef> attachments;

  /// 칩의 ✕ — 그 첨부의 index.
  final ValueChanged<int>? onRemoveAttachment;

  /// [＋](첨부). null 이면 버튼이 없다.
  final VoidCallback? onAttach;

  final bool canAttach;

  /// [canAttach] 가 false 일 때 [＋] 툴팁.
  final String? attachBlockedReason;

  /// 말로 하기. null 이면 마이크가 없다.
  final SpeechInput? speech;

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();

  late final SpeechTyping? _speech = switch (widget.speech) {
    final speech? => SpeechTyping(speech, _controller),
    null => null,
  };

  /// 입력칸이 늘어나는 최대 줄 수.
  static const _maxLines = 5;

  @override
  void initState() {
    super.initState();
    _restore(widget.restoredDraft);
  }

  @override
  void didUpdateWidget(ChatInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.restoredDraft != oldWidget.restoredDraft) {
      _restore(widget.restoredDraft);
    }
  }

  /// 키보드는 열지 않는다 — 포커스를 요청하지 않는다.
  void _restore(String? draft) {
    if (draft == null) return;
    if (_controller.text.isEmpty) {
      _controller.value = TextEditingValue(
        text: draft,
        selection: TextSelection.collapsed(offset: draft.length),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onDraftRestored?.call();
    });
  }

  @override
  void dispose() {
    _speech?.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.busy || !widget.enabled || widget.preparing) return;
    final text = _controller.text.trim();
    if (text.isEmpty && widget.attachments.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
  }

  Widget _sendOrSpeak(AppLocalizations l10n) {
    final ready = widget.enabled && !widget.preparing;
    final speech = _speech;
    if (speech != null && speech.listening) {
      return IconButton.filledTonal(
        icon: const Icon(Icons.mic),
        tooltip: l10n.walkAiModeStopListening,
        onPressed: () => unawaited(speech.stop()),
      );
    }
    if (speech != null &&
        widget.attachments.isEmpty &&
        _controller.text.trim().isEmpty) {
      return IconButton(
        icon: const Icon(Icons.mic_none_outlined),
        tooltip: l10n.walkAiModeSpeak,
        onPressed: ready ? () => unawaited(speech.toggle()) : null,
      );
    }
    return IconButton(
      icon: const Icon(Icons.send),
      tooltip: l10n.walkChatSend,
      onPressed: ready ? _submit : null,
    );
  }

  /// 듣는 중 · 시작하지 못함을 입력칸 아래 한 줄로.
  Widget _speechNote(AppLocalizations l10n, SpeechTyping speech) {
    if (!speech.listening && !speech.failed) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        0,
      ),
      child: Text(
        speech.listening
            ? l10n.walkAiModeListening
            : l10n.walkAiModeSpeechUnavailable,
        style: theme.textTheme.bodySmall?.copyWith(
          color: speech.listening
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onAttach = widget.onAttach;
    final onRemove = widget.onRemoveAttachment;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (onAttach != null)
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: widget.canAttach
                ? l10n.walkChatAttach
                : widget.attachBlockedReason ?? l10n.walkChatAttach,
            onPressed: widget.enabled && widget.canAttach ? onAttach : null,
          ),
        Expanded(
          child: TextField(
            controller: _controller,
            enabled: widget.enabled,
            minLines: 1,
            maxLines: _maxLines,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(hintText: l10n.walkChatInputHint),
          ),
        ),
        if (widget.busy)
          IconButton(
            icon: const Icon(Icons.stop_rounded),
            tooltip: l10n.walkChatStop,
            onPressed: widget.onStop,
          )
        else
          ListenableBuilder(
            listenable: Listenable.merge([_controller, _speech]),
            builder: (context, _) => _sendOrSpeak(l10n),
          ),
      ],
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        onAttach == null ? AppSpacing.md : AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: widget.attachments.isEmpty && _speech == null
          ? row
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.attachments.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final (i, a) in widget.attachments.indexed)
                          AttachmentChip.of(
                            a,
                            key: ValueKey('pending-attachment-$i'),
                            onRemove:
                                onRemove == null ||
                                    !widget.enabled ||
                                    widget.preparing
                                ? null
                                : () => onRemove(i),
                          ),
                      ],
                    ),
                  ),
                row,
                if (_speech case final speech?)
                  ListenableBuilder(
                    listenable: speech,
                    builder: (context, _) => _speechNote(l10n, speech),
                  ),
              ],
            ),
    );
  }
}

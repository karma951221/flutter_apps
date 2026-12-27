import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import 'speech_typing.dart';

/// AI 에게 쓰는 입력 상자 — 위는 글(칸 전체 폭), 아래 줄은 버튼. 왼쪽 [leading](첨부), 오른쪽에 마이크와
/// 보내기(답하는 중이면 멈추기)가 늘 같은 자리에 있다. 물어보기 · AI 모드가 함께 쓴다.
///
/// 엔터는 줄바꿈이고 보내기는 버튼으로만 한다.
class AiComposer extends StatelessWidget {
  const AiComposer({
    required this.controller,
    required this.hint,
    required this.busy,
    required this.onSend,
    required this.onStop,
    required this.sendTooltip,
    required this.stopTooltip,
    this.speech,
    this.leading,
    this.header,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.canSend = true,
    this.sendsEmpty = false,
    this.maxLines = 5,
    this.maxLength,
    super.key,
  });

  final TextEditingController controller;
  final String hint;

  /// 답하는 중 — 보내기 자리에 멈추기. 글은 계속 쓸 수 있다.
  final bool busy;
  final VoidCallback onSend;
  final VoidCallback onStop;
  final String sendTooltip;
  final String stopTooltip;

  /// 말로 하기. null 이면 마이크가 없다.
  final SpeechTyping? speech;

  /// 아래 줄 왼쪽 버튼.
  final Widget? leading;

  /// 글 위에 놓을 것(첨부 칩).
  final Widget? header;
  final FocusNode? focusNode;
  final bool autofocus;

  /// false 면 글 · 마이크 · 보내기를 받지 않는다.
  final bool enabled;

  /// false 면 보내기만 꺼진다.
  final bool canSend;

  /// 글이 비어도 보낼 것이 있다(첨부).
  final bool sendsEmpty;
  final int maxLines;
  final int? maxLength;

  /// 글자 수는 상한의 90% 부터만 보인다.
  static Widget? _counter(
    BuildContext context, {
    required int currentLength,
    required int? maxLength,
    required bool isFocused,
  }) {
    if (maxLength == null || currentLength < maxLength * 0.9) return null;
    final theme = Theme.of(context);
    return Text(
      '$currentLength/$maxLength',
      style: theme.textTheme.bodySmall?.copyWith(
        color: currentLength >= maxLength
            ? theme.colorScheme.error
            : theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final speech = this.speech;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: AppRadius.lgAll,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?header,
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: autofocus,
                  enabled: enabled,
                  minLines: 1,
                  maxLines: maxLines,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  maxLength: maxLength,
                  buildCounter: _counter,
                  decoration: InputDecoration(
                    hintText: hint,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + AppSpacing.xs,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: Listenable.merge([controller, speech]),
                  builder: _buttons,
                ),
              ],
            ),
          ),
        ),
        if (speech != null)
          ListenableBuilder(
            listenable: speech,
            builder: (context, _) => _SpeechNote(speech),
          ),
      ],
    );
  }

  Widget _buttons(BuildContext context, Widget? _) {
    final l10n = AppLocalizations.of(context);
    final hasContent = sendsEmpty || controller.text.trim().isNotEmpty;
    return Row(
      children: [
        ?leading,
        const Spacer(),
        if (speech case final speech?)
          if (speech.listening)
            IconButton.filledTonal(
              tooltip: l10n.walkAiModeStopListening,
              icon: const Icon(Icons.mic),
              onPressed: () => unawaited(speech.stop()),
            )
          else
            IconButton(
              tooltip: l10n.walkAiModeSpeak,
              icon: const Icon(Icons.mic_none_outlined),
              onPressed: enabled ? () => unawaited(speech.toggle()) : null,
            ),
        const SizedBox(width: AppSpacing.xs),
        if (busy)
          IconButton.filled(
            tooltip: stopTooltip,
            icon: const Icon(Icons.stop),
            onPressed: onStop,
          )
        else
          IconButton.filled(
            tooltip: sendTooltip,
            icon: const Icon(Icons.arrow_upward),
            onPressed: enabled && canSend && hasContent ? onSend : null,
          ),
      ],
    );
  }
}

/// 듣는 중 · 다듬는 중 · 다듬음([원래대로]) · 시작하지 못함.
class _SpeechNote extends StatelessWidget {
  const _SpeechNote(this.speech);

  final SpeechTyping speech;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (text, active) = switch (speech.status) {
      SpeechStatus.idle => (null, false),
      SpeechStatus.listening => (l10n.walkAiModeListening, true),
      SpeechStatus.restoring => (l10n.walkSpeechRestoring, true),
      SpeechStatus.restored => (l10n.walkSpeechRestored, false),
      SpeechStatus.failed => (l10n.walkAiModeSpeechUnavailable, false),
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.sm,
        top: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: active
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (speech.status == SpeechStatus.restored)
            AppButton.text(
              label: l10n.walkSpeechRevert,
              onPressed: speech.revert,
              compact: true,
            ),
        ],
      ),
    );
  }
}

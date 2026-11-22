import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/chat/policy/message_policy.dart';
import '../../common/failure_message.dart';

/// 채팅 입력창 — 비었거나 [MessagePolicy.maxLength] 를 넘으면 보내기를 막는다.
/// [onSend] 가 true(보냈다)를 돌려주면 입력을 비우고, false 면 그대로 둔다.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    required this.isSending,
    required this.onSend,
    super.key,
  });

  final bool isSending;
  final Future<bool> Function(String body) onSend;

  static const hint = '이야기를 건네 보세요';

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  Future<void> _send() async {
    final sent = await widget.onSend(_controller.text);
    if (sent && mounted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final checked = MessagePolicy.normalize(_controller.text);
    final canSend = checked is Ok<String> && !widget.isSending;
    final tooLong = switch (checked) {
      Err(:final failure)
          when failure.failureCode == FailureCode.messageTooLong =>
        failureMessage(context, failure),
      _ => null,
    };
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                key: const Key('chat-input'),
                controller: _controller,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: ChatComposer.hint,
                  errorText: tooLong,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton.primary(
              key: const Key('chat-send'),
              label: '보내기',
              compact: true,
              isLoading: widget.isSending,
              onPressed: canSend ? _send : null,
            ),
          ],
        ),
      ),
    );
  }
}

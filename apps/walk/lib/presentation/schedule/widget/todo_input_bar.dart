import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/keyboard_insets.dart';

/// 할 일 입력 줄 — 짧게 적고 보낸다. 할 일 추가 시트(`showTodoAddSheet`)가 쓴다.
///
/// [onSubmit] 이 true 를 주면 입력을 비운다(넣었다). false 면 글을 남긴다(시트를 닫음 · 실패).
/// [busy] 동안(정리 · 넣는 중) 보내기를 막는다.
class TodoInputBar extends StatefulWidget {
  const TodoInputBar({
    required this.onSubmit,
    required this.busy,
    this.autofocus = false,
    super.key,
  });

  final Future<bool> Function(String text) onSubmit;
  final bool busy;
  final bool autofocus;

  @override
  State<TodoInputBar> createState() => _TodoInputBarState();
}

class _TodoInputBarState extends State<TodoInputBar> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSend => !widget.busy && _controller.text.trim().isNotEmpty;

  Future<void> _send() async {
    if (!_canSend) return;
    final sent = await widget.onSubmit(_controller.text);
    if (!sent || !mounted) return;
    _controller.clear();
    // 한글 조합 중에 비우면 일부 키보드가 inset 을 옛 값으로 남긴다(물어보기 입력창과 같다).
    if (getIt.isRegistered<KeyboardInsets>()) {
      unawaited(getIt<KeyboardInsets>().resync().catchError((Object _) {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('todo-input'),
                controller: _controller,
                autofocus: widget.autofocus,
                enabled: !widget.busy,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                decoration: InputDecoration(
                  hintText: widget.busy
                      ? l10n.walkTodoAiWorking
                      : l10n.walkTodoInputHint,
                ),
                onSubmitted: (_) => unawaited(_send()),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            if (widget.busy)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
                child: SizedBox.square(
                  dimension: AppSpacing.lg,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                key: const Key('todo-send'),
                icon: const Icon(Icons.send_outlined),
                tooltip: l10n.walkTodoSend,
                onPressed: _canSend ? () => unawaited(_send()) : null,
              ),
          ],
        ),
      ),
    );
  }
}

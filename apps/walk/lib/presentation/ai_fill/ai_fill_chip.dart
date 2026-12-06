import 'package:core/core.dart';
import 'package:flutter/material.dart';

import '../chat/cubit/chat_state.dart';
import 'ai_fill_opener.dart';
import 'ai_fill_openers.dart';

/// 답이 채운 초안 하나의 칩: "일정 작성 열기 — …" 처럼 opener 가 라벨 · 아이콘을 정한다. 누르면 작성 화면을
/// 연다. 저장했으면 "저장함 — …" 으로 누를 수 없다(다시 열어 두 번 저장하지 않게).
class AiFillChip extends StatelessWidget {
  const AiFillChip({required this.form, required this.onOpen, super.key});

  final ChatFormFill form;

  /// null 이면 누를 수 없는 칩 — 모양은 그대로다.
  final VoidCallback? onOpen;

  /// 칩 라벨. opener 가 없으면 빈 글.
  static String label(BuildContext context, ChatFormFill form, DateTime now) =>
      switch (aiFillOpenerOf(form.draft)) {
        final opener? => opener.chipLabel(
          context,
          form.draft,
          now,
          saved: form.saved,
        ),
        null => '',
      };

  @override
  Widget build(BuildContext context) {
    final opener = aiFillOpenerOf(form.draft);
    if (opener == null) return const SizedBox.shrink();
    final text = Text(label(context, form, getIt<Clock>().now()));
    final open = onOpen;
    if (form.saved || open == null) {
      return Chip(
        avatar: Icon(form.saved ? opener.savedIcon : opener.idleIcon),
        label: text,
      );
    }
    return ActionChip(avatar: Icon(opener.icon), label: text, onPressed: open);
  }
}

/// 지금 작성 화면(어느 기능이든)을 띄운 Navigator. 칩과 `ChatFormHost` 가 함께 본다.
final _formOpen = Expando<bool>('chatFormFillOpen');

/// [form] 으로 작성 화면을 연다. 저장하면 [onSaved] 에 callId 를 넘긴다(안내는 opener 몫). 닫으면 아무것도
/// 하지 않는다. opener 가 없으면 열지 않는다.
///
/// 이미 이 Navigator 에 작성 화면이 열려 있으면 아무것도 하지 않는다 — 답하는 중 칩으로 연 화면 위에 답이
/// 끝나 또 열리거나, 칩을 거듭 눌러 겹쳐 열려 두 번 저장하지 않게.
Future<void> openChatFormFill(
  BuildContext context,
  ChatFormFill form, {
  required ValueChanged<String> onSaved,
  List<AiFillOpener> openers = aiFillOpeners,
}) async {
  final opener = aiFillOpenerOf(form.draft, openers: openers);
  if (opener == null) return;
  final navigator = Navigator.of(context);
  if (_formOpen[navigator] ?? false) return;
  _formOpen[navigator] = true;
  final bool saved;
  try {
    saved = await opener.open(context, form.draft);
  } finally {
    _formOpen[navigator] = null;
  }
  if (saved) onSaved(form.callId);
}

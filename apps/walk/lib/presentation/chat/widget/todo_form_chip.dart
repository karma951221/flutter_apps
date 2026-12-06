import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/usecase/todo_use_case.dart';
import '../../schedule/widget/todo_confirm_sheet.dart';
import '../cubit/chat_state.dart';

/// 답이 채운 할 일 묶음 하나: "할 일 N개 확인". 누르면 확인 시트를 연다.
/// 넣었으면 "넣음 — 할 일 N개" 로 누를 수 없다(다시 열어 두 번 넣지 않게).
class TodoFormChip extends StatelessWidget {
  const TodoFormChip({required this.form, required this.onOpen, super.key});

  final ChatTodoForm form;

  /// null 이면 누를 수 없는 칩 — 모양은 그대로다.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = form.drafts.length;
    final open = onOpen;
    if (form.saved || open == null) {
      return Chip(
        avatar: Icon(
          form.saved ? Icons.task_alt_outlined : Icons.checklist_outlined,
        ),
        label: Text(
          form.saved
              ? l10n.walkChatTodoFormSaved(count)
              : l10n.walkChatTodoFormOpen(count),
        ),
      );
    }
    return ActionChip(
      avatar: const Icon(Icons.checklist_outlined),
      label: Text(l10n.walkChatTodoFormOpen(count)),
      onPressed: open,
    );
  }
}

/// 지금 할 일 확인 시트를 띄운 Navigator. 칩과 호스트가 함께 본다.
final _sheetOpen = Expando<bool>('chatTodoSheetOpen');

/// [form] 으로 할 일 확인 시트를 연다. 넣으면 [onSaved] 에 callId 를 넘기고 성공 스낵바를 띄운다.
/// 닫으면 아무것도 하지 않는다. 이미 이 Navigator 에 시트가 열려 있으면 열지 않는다(두 번 넣지 않게).
Future<void> openChatTodoForm(
  BuildContext context,
  ChatTodoForm form, {
  required ValueChanged<String> onSaved,
}) async {
  final navigator = Navigator.of(context);
  if (_sheetOpen[navigator] ?? false) return;
  _sheetOpen[navigator] = true;
  final List<TodoDraft>? picked;
  try {
    picked = await showTodoConfirmSheet(context, form.drafts);
  } finally {
    _sheetOpen[navigator] = null;
  }
  if (picked == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final int added;
  try {
    added = await getIt<TodoUseCase>().addDrafts(picked);
  } on Object {
    if (context.mounted) {
      AppSnackBar.error(context, message: l10n.walkTodoSaveFailed);
    }
    return;
  }
  onSaved(form.callId);
  if (!context.mounted) return;
  AppSnackBar.success(context, message: l10n.walkTodoAdded(added));
}

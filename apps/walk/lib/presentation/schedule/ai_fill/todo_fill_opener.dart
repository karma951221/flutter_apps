import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/tool/todo_form_tools.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/usecase/todo_use_case.dart';
import '../../ai_fill/ai_fill_opener.dart';
import '../widget/todo_confirm_sheet.dart';

/// 할 일의 "AI로 채우기" opener — 칩 "할 일 N개 확인", 누르면 확인 시트 → 넣기.
class TodoFillOpener extends AiFillOpener<TodoFillDraft> {
  const TodoFillOpener();

  @override
  String get formName => TodoFormTools.toolName;

  @override
  IconData get icon => Icons.checklist_outlined;

  @override
  IconData get savedIcon => Icons.task_alt_outlined;

  @override
  String chipLabel(
    BuildContext context,
    TodoFillDraft draft,
    DateTime now, {
    required bool saved,
  }) {
    final l10n = AppLocalizations.of(context);
    final count = draft.items.length;
    return saved
        ? l10n.walkChatTodoFormSaved(count)
        : l10n.walkChatTodoFormOpen(count);
  }

  /// 확인 시트에서 넣으면 저장하고 성공 스낵바. 닫으면 false, 저장 실패면 오류 스낵바와 false.
  @override
  Future<bool> open(BuildContext context, TodoFillDraft draft) async {
    final List<TodoDraft>? picked = await showTodoConfirmSheet(
      context,
      draft.items,
    );
    if (picked == null || !context.mounted) return false;
    final l10n = AppLocalizations.of(context);
    final int added;
    try {
      added = await getIt<TodoUseCase>().addDrafts(picked);
    } on Object {
      if (context.mounted) {
        AppSnackBar.error(context, message: l10n.walkTodoSaveFailed);
      }
      return false;
    }
    if (context.mounted) {
      AppSnackBar.success(context, message: l10n.walkTodoAdded(added));
    }
    return true;
  }
}

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import 'todo_due_label.dart';
import 'todo_due_picker.dart';

part 'todo_edit_sheet.freezed.dart';

/// 편집 시트의 결과.
@freezed
sealed class TodoEditResult with _$TodoEditResult {
  /// 고친 것 — 아직 쓰지 않았다.
  const factory TodoEditResult.saved(TodoItem item) = TodoEditSaved;

  /// 지우기를 눌렀다.
  const factory TodoEditResult.deleted() = TodoEditDeleted;
}

/// 할 일 하나를 고치는 시트 — 제목 · 메모 · 마감 · 삭제. 닫으면 null.
Future<TodoEditResult?> showTodoEditSheet(
  BuildContext context,
  TodoItem item,
) => showAppSheet<TodoEditResult>(
  context: context,
  builder: (_) => _TodoEditSheet(item: item),
);

class _TodoEditSheet extends StatefulWidget {
  const _TodoEditSheet({required this.item});

  final TodoItem item;

  @override
  State<_TodoEditSheet> createState() => _TodoEditSheetState();
}

class _TodoEditSheetState extends State<_TodoEditSheet> {
  late final _title = TextEditingController(text: widget.item.title)
    ..addListener(() => setState(() {}));
  late final _note = TextEditingController(text: widget.item.note);
  late DateTime? _due = widget.item.due;
  late final DateTime _today = dayOf(getIt<Clock>().now());

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final picked = await pickTodoDue(context, current: _due, today: _today);
    if (picked == null || !mounted) return;
    setState(() => _due = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final due = _due;
    return AppSheetScaffold(
      title: l10n.walkTodoEditTitle,
      primaryAction: AppButton.primary(
        key: const Key('todo-edit-save'),
        label: l10n.commonSave,
        onPressed: _title.text.trim().isEmpty
            ? null
            : () => Navigator.of(context).pop(
                TodoEditResult.saved(
                  widget.item.copyWith(
                    title: _title.text,
                    note: _note.text,
                    due: _due,
                  ),
                ),
              ),
      ),
      secondaryAction: AppButton.text(
        key: const Key('todo-edit-delete'),
        label: l10n.commonDelete,
        style: TextButton.styleFrom(foregroundColor: scheme.error),
        onPressed: () =>
            Navigator.of(context).pop(const TodoEditResult.deleted()),
      ),
      children: [
        Padding(
          padding: AppSheetScaffold.contentPadding,
          child: TextField(
            key: const Key('todo-edit-title'),
            controller: _title,
            maxLength: kTodoTitleMax,
            decoration: InputDecoration(
              labelText: l10n.walkTodoTitleLabel,
              counterText: '',
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: AppSheetScaffold.contentPadding,
          child: TextField(
            key: const Key('todo-edit-note'),
            controller: _note,
            maxLength: kTodoNoteMax,
            minLines: 1,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: l10n.walkTodoNoteLabel,
              counterText: '',
            ),
          ),
        ),
        AppListTile(
          key: const Key('todo-edit-due'),
          leading: const Icon(Icons.event_outlined),
          title: Text(l10n.walkTodoDueLabel),
          subtitle: Text(
            due == null
                ? l10n.walkTodoDueNone
                : todoDueLabel(l10n, due, _today),
          ),
          trailing: due == null
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.walkTodoDueClear,
                  onPressed: () => setState(() => _due = null),
                ),
          onTap: _pickDue,
        ),
      ],
    );
  }
}

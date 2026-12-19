import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import 'todo_due_label.dart';

/// 할 일 한 줄 — 앞 체크박스 · 제목(끝낸 것은 취소선) · 메모 한 줄 · 오른쪽 마감.
///
/// 누르면 [onOpen](편집 시트), 왼쪽으로 밀면 [onDelete]. [dragIndex] 가 있으면 끌기 손잡이를 단다
/// (오늘 · 날짜 없음 묶음). [showDue] 가 false 면 마감을 쓰지 않는다(그날 묶음 안이라 날짜가 겹칠 때).
class TodoTile extends StatelessWidget {
  const TodoTile({
    required this.item,
    required this.today,
    required this.onToggle,
    required this.onOpen,
    required this.onDelete,
    this.dragIndex,
    this.showDue = true,
    super.key,
  });

  final TodoItem item;
  final DateTime today;
  final ValueChanged<bool> onToggle;
  final VoidCallback onOpen;
  final VoidCallback onDelete;
  final int? dragIndex;
  final bool showDue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final due = showDue ? item.due : null;
    final overdue =
        !item.done && due != null && dayNumber(due) < dayNumber(today);
    final dragIndex = this.dragIndex;
    return Dismissible(
      key: ValueKey('todo-dismiss-${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: ColoredBox(
        color: scheme.errorContainer,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
            child: Icon(
              Icons.delete_outline,
              color: scheme.onErrorContainer,
              semanticLabel: l10n.commonDelete,
            ),
          ),
        ),
      ),
      child: AppListTile(
        key: ValueKey('todo-${item.id}'),
        leading: Checkbox(
          value: item.done,
          semanticLabel: l10n.walkTodoDone,
          onChanged: (v) => onToggle(v ?? false),
        ),
        title: Text(
          item.title,
          style: item.done
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: scheme.onSurfaceVariant,
                )
              : null,
        ),
        subtitle: item.note.isEmpty
            ? null
            : Text(
                item.note.split('\n').first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: due == null && dragIndex == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (due != null)
                    Text(
                      todoDueLabel(l10n, due, today),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: overdue ? scheme.error : scheme.onSurfaceVariant,
                      ),
                    ),
                  if (dragIndex != null)
                    ReorderableDragStartListener(
                      index: dragIndex,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.sm,
                        ),
                        child: Icon(
                          Icons.drag_handle,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
        onTap: onOpen,
      ),
    );
  }
}

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import 'todo_due_label.dart';
import 'todo_due_picker.dart';

/// AI 정리 · 물어보기가 미리 채운 할 일을 확인하는 시트(스펙 §5).
///
/// 항목마다 체크(기본 켬) · 제목 · 마감을 고친다. 넣기를 누르면 체크한 것(제목이 빈 것은 뺀다)을,
/// 닫으면 null 을 준다. 아무것도 쓰지 않는다.
Future<List<TodoDraft>?> showTodoConfirmSheet(
  BuildContext context,
  List<TodoDraft> drafts,
) => showAppSheet<List<TodoDraft>>(
  context: context,
  builder: (_) => _TodoConfirmSheet(drafts: drafts),
);

class _Row {
  _Row(TodoDraft d)
    : title = TextEditingController(text: d.title),
      note = d.note,
      due = d.due;

  final TextEditingController title;
  final String note;
  DateTime? due;
  bool checked = true;
}

class _TodoConfirmSheet extends StatefulWidget {
  const _TodoConfirmSheet({required this.drafts});

  final List<TodoDraft> drafts;

  @override
  State<_TodoConfirmSheet> createState() => _TodoConfirmSheetState();
}

class _TodoConfirmSheetState extends State<_TodoConfirmSheet> {
  late final _rows = [for (final d in widget.drafts) _Row(d)];
  late final DateTime _today = dayOf(getIt<Clock>().now());

  @override
  void initState() {
    super.initState();
    for (final r in _rows) {
      r.title.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.title.dispose();
    }
    super.dispose();
  }

  List<TodoDraft> get _picked => [
    for (final r in _rows)
      if (r.checked && r.title.text.trim().isNotEmpty)
        TodoDraft(title: r.title.text.trim(), note: r.note, due: r.due),
  ];

  Future<void> _pickDue(_Row r) async {
    final picked = await pickTodoDue(context, current: r.due, today: _today);
    if (picked == null || !mounted) return;
    setState(() => r.due = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final picked = _picked;
    return AppSheetScaffold.draggable(
      title: l10n.walkTodoConfirmTitle,
      primaryAction: AppButton.primary(
        key: const Key('todo-confirm-add'),
        label: l10n.walkTodoConfirmAdd(picked.length),
        onPressed: picked.isEmpty
            ? null
            : () => Navigator.of(context).pop(picked),
      ),
      children: [
        for (final (i, r) in _rows.indexed)
          Padding(
            key: ValueKey('todo-confirm-row-$i'),
            padding: AppSheetScaffold.contentPadding.add(
              const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  key: ValueKey('todo-confirm-check-$i'),
                  value: r.checked,
                  onChanged: (v) => setState(() => r.checked = v ?? false),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        key: ValueKey('todo-confirm-title-$i'),
                        controller: r.title,
                        maxLength: kTodoTitleMax,
                        enabled: r.checked,
                        decoration: const InputDecoration(counterText: ''),
                      ),
                      if (r.note.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            r.note,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: InputChip(
                          key: ValueKey('todo-confirm-due-$i'),
                          avatar: const Icon(Icons.event_outlined),
                          label: Text(
                            r.due == null
                                ? l10n.walkTodoDueNone
                                : todoDueLabel(l10n, r.due!, _today),
                          ),
                          isEnabled: r.checked,
                          onPressed: () => _pickDue(r),
                          deleteButtonTooltipMessage: l10n.walkTodoDueClear,
                          onDeleted: r.due == null
                              ? null
                              : () => setState(() => r.due = null),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

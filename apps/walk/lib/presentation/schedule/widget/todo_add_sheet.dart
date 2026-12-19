import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/wall_clock.dart';
import '../cubit/todo_cubit.dart';
import '../cubit/todo_state.dart';
import 'todo_actions.dart';
import 'todo_due_label.dart';
import 'todo_due_picker.dart';
import 'todo_input_bar.dart';

/// 할 일 추가 시트 — 일정 머리의 [할 일 추가] 가 연다(2026-12-19, 할 일 보기 대신).
///
/// [due] 는 달력에서 고른 날(목록 보기는 null). 시트에서 바꾸거나 지울 수 있다. 짧게 적어 보내면
/// AI 로 나눠 확인 시트를 거치고, 넣으면 닫힌다. [context] 는 [TodoCubit] 아래여야 한다.
Future<void> showTodoAddSheet(BuildContext context, {DateTime? due}) {
  final cubit = context.read<TodoCubit>();
  return showAppSheet<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _TodoAddSheet(due: due),
    ),
  );
}

class _TodoAddSheet extends StatefulWidget {
  const _TodoAddSheet({required this.due});

  final DateTime? due;

  @override
  State<_TodoAddSheet> createState() => _TodoAddSheetState();
}

class _TodoAddSheetState extends State<_TodoAddSheet> {
  late DateTime? _due = widget.due;
  late final DateTime _today = dayOf(getIt<Clock>().now());

  Future<void> _pickDue() async {
    final picked = await pickTodoDue(context, current: _due, today: _today);
    if (picked == null || !mounted) return;
    setState(() => _due = picked);
  }

  Future<bool> _submit(String text) async {
    final added = await TodoActions(context).submit(text, due: _due);
    if (added && mounted) Navigator.of(context).pop();
    return added;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final due = _due;
    return AppSheetScaffold(
      title: l10n.walkTodoAddTitle,
      children: [
        AppListTile(
          key: const Key('todo-add-due'),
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
        BlocBuilder<TodoCubit, TodoState>(
          buildWhen: (a, b) => a.submitting != b.submitting,
          builder: (context, state) => TodoInputBar(
            onSubmit: _submit,
            busy: state.submitting,
            autofocus: true,
          ),
        ),
      ],
    );
  }
}

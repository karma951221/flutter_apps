import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../cubit/todo_state.dart';
import 'todo_actions.dart';

/// 일 보기의 시간 눈금 위 할 일 띠(2026-12-19) — 고른 날의 할 일([TodoState.ofDay]). 없으면 그리지 않는다.
///
/// 눈금이 남게 [maxHeight] 를 넘으면 띠 안에서 스크롤된다.
class DayTodoStrip extends StatelessWidget {
  const DayTodoStrip({
    required this.todos,
    required this.day,
    required this.maxHeight,
    super.key,
  });

  final TodoState todos;
  final DateTime day;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final items = todos.ofDay(day);
    if (items.isEmpty) return const SizedBox.shrink();
    final actions = TodoActions(context);
    return ConstrainedBox(
      key: const Key('day-todo-strip'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: CustomScrollView(
        shrinkWrap: true,
        slivers: [
          SliverToBoxAdapter(
            child: AppSectionHeader(
              AppLocalizations.of(context).walkScheduleViewTodo,
            ),
          ),
          SliverList.list(
            children: [
              for (final t in items)
                actions.tile(todos, t, showDue: t.due != day),
            ],
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/usecase/occurrences.dart';
import '../../../domain/schedule/usecase/todo_use_case.dart';
import '../cubit/schedule_cubit.dart';
import '../cubit/schedule_state.dart';
import '../cubit/todo_cubit.dart';
import '../cubit/todo_state.dart';
import '../format/schedule_format.dart';
import 'agenda_list.dart';
import 'schedule_new_event_button.dart';
import 'todo_actions.dart';

/// 목록 보기 — 오늘부터 1년. 위로 올리면 지난 일정을 한 달씩 더 읽는다.
///
/// 스크롤의 0 이 오늘이고 지난 일정은 그 위로 자란다 — 더 읽어도 보던 자리가 밀리지 않는다.
///
/// 할 일(2026-12-19): 오늘 위치 맨 위에 지난 마감 · 날짜 없음 · 완료(접힘) 묶음, 그 아래 날짜마다
/// 그날 마감인 남은 할 일이 일정 앞에 온다. 지난 날짜에는 할 일을 그리지 않는다(남은 것은 지난 마감에).
class ScheduleListView extends StatelessWidget {
  const ScheduleListView({
    required this.state,
    required this.todos,
    required this.controller,
    required this.holidayOf,
    required this.onLoadEarlier,
    required this.onOpen,
    required this.onLongPress,
    super.key,
  });

  final ScheduleState state;
  final TodoState todos;
  final ScrollController controller;
  final String? Function(DateTime day) holidayOf;
  final VoidCallback onLoadEarlier;
  final void Function(Occurrence) onOpen;
  final void Function(Occurrence) onLongPress;

  static const _todayKey = ValueKey('schedule-list-today');

  /// 손을 놓았을 때 맨 위(지난 일정 버튼까지)면 한 달 더 읽는다.
  bool _onScrollEnd(ScrollEndNotification n) {
    final m = n.metrics;
    if (m.minScrollExtent < 0 && m.pixels <= m.minScrollExtent) {
      onLoadEarlier();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = TodoActions(context);
    final groups = todos.groups;
    if (!state.hasEvents && todos.items.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: AppPlaceholder(
            icon: Icons.event_outlined,
            message: l10n.walkScheduleEmptyFirst,
            description: l10n.walkScheduleEmptyFirstHint,
          ),
        ),
      );
    }
    final today = state.today;
    final upcoming = occurrencesByDay(
      state.occurrences,
      from: today,
      to: state.listTo,
    );
    final upcomingTodos = <DateTime, List<TodoItem>>{};
    for (final t in [
      ...groups[TodoGroup.today]!,
      ...groups[TodoGroup.upcoming]!,
    ]) {
      if (t.due!.isBefore(state.listTo)) {
        (upcomingTodos[t.due!] ??= []).add(t);
      }
    }
    return NotificationListener<ScrollEndNotification>(
      onNotification: _onScrollEnd,
      child: CustomScrollView(
        controller: controller,
        center: _todayKey,
        slivers: [
          SliverToBoxAdapter(
            child: AppButton.text(
              label: l10n.walkScheduleShowEarlier(
                ScheduleFormat.monthTitle(
                  l10n,
                  ScheduleCubit.earlierMonth(state.listFrom),
                ),
              ),
              onPressed: onLoadEarlier,
            ),
          ),
          _agenda(
            l10n,
            occurrencesByDay(
              state.occurrences,
              from: state.listFrom,
              to: today,
            ),
            reversed: true,
          ),
          // 스크롤 0(오늘) 아래는 한 묶음 — center 는 슬리버 하나여야 한다.
          SliverMainAxisGroup(
            key: _todayKey,
            slivers: [
              ..._todoGroups(context, l10n, actions, groups),
              if (upcoming.isEmpty && upcomingTodos.isEmpty)
                SliverToBoxAdapter(
                  child: AppPlaceholder(
                    icon: Icons.event_outlined,
                    message: l10n.walkScheduleEmptyUpcoming,
                  ),
                )
              else
                _agenda(
                  l10n,
                  upcoming,
                  todosByDay: upcomingTodos,
                  todoRow: (t) => actions.tile(todos, t, showDue: false),
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: AppFootnote(
              l10n.walkScheduleListRange,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                0,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AppFootnote(l10n.walkScheduleLongPressHint),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: ScheduleNewEventButton.clearance),
          ),
        ],
      ),
    );
  }

  Widget _agenda(
    AppLocalizations l10n,
    Map<DateTime, List<Occurrence>> byDay, {
    bool reversed = false,
    Map<DateTime, List<TodoItem>> todosByDay = const {},
    Widget Function(TodoItem)? todoRow,
  }) => AgendaList(
    byDay: byDay,
    todosByDay: todosByDay,
    todoRow: todoRow,
    categories: state.categories,
    reversed: reversed,
    headerOf: (day) {
      final label = ScheduleFormat.dayLabel(l10n, day, state.today);
      final holiday = holidayOf(day);
      return holiday == null ? label : '$label · $holiday';
    },
    onOpen: onOpen,
    onLongPress: onLongPress,
  );

  /// 맨 위 할 일 묶음 — 지난 마감 · 날짜 없음(끌어 순서 바꾸기) · 완료(접힘). 빈 묶음은 그리지 않는다.
  List<Widget> _todoGroups(
    BuildContext context,
    AppLocalizations l10n,
    TodoActions actions,
    Map<TodoGroup, List<TodoItem>> groups,
  ) {
    final overdue = groups[TodoGroup.overdue]!;
    final someday = groups[TodoGroup.someday]!;
    final done = groups[TodoGroup.done]!;
    final cubit = context.read<TodoCubit>();
    return [
      if (overdue.isNotEmpty) ...[
        SliverToBoxAdapter(child: AppSectionHeader(l10n.walkTodoGroupOverdue)),
        SliverList.list(
          children: [for (final t in overdue) actions.tile(todos, t)],
        ),
      ],
      if (someday.isNotEmpty) ...[
        SliverToBoxAdapter(child: AppSectionHeader(l10n.walkTodoGroupSomeday)),
        SliverReorderableList(
          itemCount: someday.length,
          itemBuilder: (_, i) => actions.tile(todos, someday[i], dragIndex: i),
          // onReorder 는 뺀 뒤 기준이 아니라서 아래로 옮기면 한 칸 당긴다.
          onReorder: (from, to) {
            final ids = [for (final t in someday) t.id];
            ids.insert(to > from ? to - 1 : to, ids.removeAt(from));
            unawaited(cubit.reorder(ids));
          },
        ),
      ],
      if (done.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: InkWell(
            key: const Key('todo-done-header'),
            onTap: () => cubit.setDoneExpanded(!todos.doneExpanded),
            child: AppSectionHeader(
              l10n.walkTodoGroupDone(done.length),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (todos.doneExpanded)
                    AppButton.text(
                      key: const Key('todo-clear-done'),
                      label: l10n.walkTodoClearDone,
                      compact: true,
                      onPressed: () =>
                          unawaited(actions.clearDone(done.length)),
                    ),
                  Icon(
                    todos.doneExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (todos.doneExpanded)
          SliverList.list(
            children: [for (final t in done) actions.tile(todos, t)],
          ),
      ],
    ];
  }
}

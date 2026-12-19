import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/usecase/occurrences.dart';
import '../../diary/format/diary_format.dart';
import '../cubit/schedule_state.dart';
import '../cubit/todo_state.dart';
import 'agenda_list.dart';
import 'month_grid.dart';
import 'schedule_new_event_button.dart';
import 'todo_actions.dart';

/// 월 보기 — 달력 아래에 고른 날의 할 일과 일정. 칸에는 그날 마감인 남은 할 일 수가 작게 붙는다.
class ScheduleMonthView extends StatelessWidget {
  const ScheduleMonthView({
    required this.state,
    required this.todos,
    required this.holidayOf,
    required this.onSelectDay,
    required this.onMonthChanged,
    required this.onOpen,
    required this.onLongPress,
    super.key,
  });

  final ScheduleState state;
  final TodoState todos;
  final String? Function(DateTime day) holidayOf;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<DateTime> onMonthChanged;
  final void Function(Occurrence) onOpen;
  final void Function(Occurrence) onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = state.selectedDay;
    final month = state.anchor;
    // 읽은 범위(앞뒤 한 달)까지만 — 몇 년짜리 일정이 날마다 펼쳐지지 않게.
    final byDay = occurrencesByDay(
      state.occurrences,
      from: DateTime(month.year, month.month - 1),
      to: DateTime(month.year, month.month + 2),
    );
    final ofDay = byDay[day];
    final todosOfDay = todos.ofDay(day);
    final actions = TodoActions(context);
    final date = DiaryFormat.dateWithWeekday(l10n, day, state.today);
    final holiday = holidayOf(day);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: MonthGrid(
            month: month,
            today: state.today,
            selectedDay: day,
            weekStart: state.weekStart,
            byDay: byDay,
            categories: state.categories,
            todoCounts: todos.openCountsByDay,
            holidayOf: holidayOf,
            onSelectDay: onSelectDay,
            onMonthChanged: onMonthChanged,
          ),
        ),
        SliverToBoxAdapter(
          child: AppSectionHeader(holiday == null ? date : '$date · $holiday'),
        ),
        if (ofDay == null && todosOfDay.isEmpty)
          SliverToBoxAdapter(
            child: AppPlaceholder(
              icon: Icons.event_outlined,
              message: state.hasEvents
                  ? l10n.walkScheduleEmptyDay
                  : l10n.walkScheduleEmptyFirst,
              description: state.hasEvents
                  ? null
                  : l10n.walkScheduleEmptyFirstHint,
            ),
          )
        else ...[
          AgendaList(
            byDay: {day: ?ofDay},
            todosByDay: {if (todosOfDay.isNotEmpty) day: todosOfDay},
            todoRow: (t) => actions.tile(todos, t, showDue: t.due != day),
            categories: state.categories,
            onOpen: onOpen,
            onLongPress: onLongPress,
          ),
          if (ofDay != null)
            SliverToBoxAdapter(
              child: AppFootnote(l10n.walkScheduleLongPressHint),
            ),
        ],
        const SliverToBoxAdapter(
          child: SizedBox(height: ScheduleNewEventButton.clearance),
        ),
      ],
    );
  }
}

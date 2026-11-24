import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/usecase/occurrences.dart';
import '../../diary/format/diary_format.dart';
import '../cubit/schedule_state.dart';
import 'agenda_list.dart';
import 'month_grid.dart';

/// 월 보기 — 달력 아래에 고른 날의 일정.
class ScheduleMonthView extends StatelessWidget {
  const ScheduleMonthView({
    required this.state,
    required this.holidayOf,
    required this.onSelectDay,
    required this.onMonthChanged,
    required this.onOpen,
    required this.onLongPress,
    super.key,
  });

  final ScheduleState state;
  final String? Function(DateTime day) holidayOf;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<DateTime> onMonthChanged;
  final void Function(Occurrence)? onOpen;
  final void Function(Occurrence)? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = state.selectedDay;
    final byDay = occurrencesByDay(state.occurrences);
    final ofDay = byDay[day];
    final date = DiaryFormat.dateWithWeekday(l10n, day, state.today);
    final holiday = holidayOf(day);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: MonthGrid(
            month: state.anchor,
            today: state.today,
            selectedDay: day,
            weekStart: state.weekStart,
            byDay: byDay,
            categories: state.categories,
            holidayOf: holidayOf,
            onSelectDay: onSelectDay,
            onMonthChanged: onMonthChanged,
          ),
        ),
        SliverToBoxAdapter(
          child: AppSectionHeader(holiday == null ? date : '$date · $holiday'),
        ),
        if (ofDay == null)
          SliverToBoxAdapter(
            child: AppPlaceholder(
              icon: Icons.event_outlined,
              message: state.hasEvents
                  ? l10n.walkScheduleEmptyDay
                  : l10n.walkScheduleEmptyFirst,
            ),
          )
        else
          AgendaList(
            byDay: {day: ofDay},
            categories: state.categories,
            onOpen: onOpen,
            onLongPress: onLongPress,
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
    );
  }
}

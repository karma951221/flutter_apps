import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/usecase/occurrences.dart';
import '../cubit/schedule_cubit.dart';
import '../cubit/schedule_state.dart';
import '../format/schedule_format.dart';
import 'agenda_list.dart';
import 'schedule_new_event_button.dart';

/// 목록 보기 — 오늘부터 1년. 위로 올리면 지난 일정을 한 달씩 더 읽는다.
///
/// 스크롤의 0 이 오늘이고 지난 일정은 그 위로 자란다 — 더 읽어도 보던 자리가 밀리지 않는다.
class ScheduleListView extends StatelessWidget {
  const ScheduleListView({
    required this.state,
    required this.controller,
    required this.holidayOf,
    required this.onLoadEarlier,
    required this.onOpen,
    required this.onLongPress,
    super.key,
  });

  final ScheduleState state;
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
    if (!state.hasEvents) {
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
          if (upcoming.isEmpty)
            SliverToBoxAdapter(
              key: _todayKey,
              child: AppPlaceholder(
                icon: Icons.event_outlined,
                message: l10n.walkScheduleEmptyUpcoming,
              ),
            )
          else
            _agenda(l10n, upcoming, key: _todayKey),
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
    Key? key,
  }) => AgendaList(
    key: key,
    byDay: byDay,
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
}

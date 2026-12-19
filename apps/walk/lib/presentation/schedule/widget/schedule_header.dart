import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../cubit/schedule_state.dart';
import '../format/schedule_format.dart';

/// 일정 화면의 머리 — ‹ 달 › · [오늘] · [할 일 추가], 그 아래 보기 전환(월 · 주 · 일 · 목록).
///
/// 목록은 넘길 기간이 없어 ‹ › 가 없다. 할 일은 따로 보기가 없고 보기마다 함께 보인다(2026-12-19).
class ScheduleHeader extends StatelessWidget {
  const ScheduleHeader({
    required this.state,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onViewChanged,
    required this.onAddTodo,
    super.key,
  });

  final ScheduleState state;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final ValueChanged<ScheduleView> onViewChanged;
  final VoidCallback onAddTodo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: state.view == ScheduleView.list
                  // ‹ › 가 없어도 머리 높이가 같게.
                  ? const SizedBox(height: kMinInteractiveDimension)
                  : _period(context, l10n),
            ),
            AppButton.text(
              label: l10n.walkScheduleToday,
              compact: true,
              onPressed: onToday,
            ),
            IconButton(
              key: const Key('schedule-add-todo'),
              icon: const Icon(Icons.add_task),
              tooltip: l10n.walkTodoAddTitle,
              onPressed: onAddTodo,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<ScheduleView>(
              segments: [
                for (final view in ScheduleView.values)
                  ButtonSegment(
                    value: view,
                    // 좁은 화면 · 큰 글씨에서 잘리지 않게, 넘칠 때만 줄인다.
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(_viewLabel(l10n, view), maxLines: 1),
                    ),
                  ),
              ],
              selected: {state.view},
              showSelectedIcon: false,
              onSelectionChanged: (selected) => onViewChanged(selected.first),
            ),
          ),
        ),
      ],
    );
  }

  Widget _period(BuildContext context, AppLocalizations l10n) => Row(
    children: [
      IconButton(
        icon: const Icon(Icons.chevron_left),
        tooltip: l10n.walkSchedulePrevious,
        onPressed: onPrevious,
      ),
      Flexible(
        child: Text(
          // 두 달에 걸친 주는 고른 날의 달.
          ScheduleFormat.monthTitle(l10n, state.selectedDay),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      IconButton(
        icon: const Icon(Icons.chevron_right),
        tooltip: l10n.walkScheduleNext,
        onPressed: onNext,
      ),
    ],
  );

  static String _viewLabel(AppLocalizations l10n, ScheduleView view) =>
      switch (view) {
        ScheduleView.month => l10n.walkScheduleViewMonth,
        ScheduleView.week => l10n.walkScheduleViewWeek,
        ScheduleView.day => l10n.walkScheduleViewDay,
        ScheduleView.list => l10n.walkScheduleViewList,
      };
}

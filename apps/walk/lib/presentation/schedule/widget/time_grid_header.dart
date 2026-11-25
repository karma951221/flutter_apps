import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:l10n/l10n.dart';

import '../../diary/format/diary_format.dart';
import '../format/schedule_format.dart';
import 'day_number.dart';
import 'time_grid_metrics.dart';

/// 시간 눈금 위의 날짜 한 칸 — 요일 · 날짜 · 공휴일 이름. 누르면 그 날을 고른다.
///
/// 빈 곳 길게 누르기는 낭독에서 쓸 수 없어, 새 일정은 이 칸의 동작으로도 만든다.
class TimeGridHeaderCell extends StatelessWidget {
  const TimeGridHeaderCell({
    required this.day,
    required this.today,
    required this.selected,
    required this.holiday,
    required this.count,
    required this.metrics,
    required this.onTap,
    required this.onCreate,
    required this.onCreateAllDay,
    super.key,
  });

  final DateTime day;
  final DateTime today;
  final bool selected;

  /// 공휴일 이름. 아니면 null.
  final String? holiday;

  /// 그날의 일정 수(낭독).
  final int count;
  final TimeGridMetrics metrics;

  /// 고를 날이 하나뿐(일 보기)이면 null.
  final VoidCallback? onTap;
  final VoidCallback onCreate;
  final VoidCallback onCreateAllDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final name = holiday;
    final date = DiaryFormat.dateWithWeekday(l10n, day, today);
    final small = metrics.cell.smallStyle;
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: onTap != null,
      selected: onTap == null ? null : selected,
      label: l10n.walkScheduleDayCell(
        name == null ? date : '$date $name',
        count,
      ),
      onTap: onTap,
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.walkScheduleNewEvent): onCreate,
        CustomSemanticsAction(label: l10n.walkScheduleNewAllDayEvent):
            onCreateAllDay,
      },
      child: Material(
        color: selected && onTap != null
            ? scheme.secondaryContainer
            : scheme.surface,
        borderRadius: AppRadius.smAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                _line(
                  ScheduleFormat.weekday(l10n, day.weekday),
                  small.copyWith(color: scheme.onSurfaceVariant),
                ),
                DayNumber(
                  day: day,
                  isToday: day == today,
                  isHoliday: name != null,
                  metrics: metrics.cell,
                ),
                if (name != null)
                  _line(name, small.copyWith(color: scheme.error)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(String text, TextStyle style) => SizedBox(
    height: metrics.cell.lineHeight,
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: style,
    ),
  );
}

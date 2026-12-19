import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../diary/format/diary_format.dart';
import 'category_dot.dart';
import 'day_number.dart';

/// 월 달력 칸의 글자 · 줄 높이. 글자 배율을 따라 커져 칸마다 같은 높이가 된다.
class MonthCellMetrics {
  factory MonthCellMetrics.of(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final date = theme.labelMedium!.copyWith(height: _leading);
    final small = theme.labelSmall!.copyWith(
      height: _leading,
      letterSpacing: 0,
    );
    return MonthCellMetrics._(
      date,
      small,
      scaler.scale(date.fontSize!) * _leading + AppSpacing.xs,
      scaler.scale(small.fontSize!) * _leading,
    );
  }

  const MonthCellMetrics._(
    this.dateStyle,
    this.smallStyle,
    this.dateHeight,
    this.lineHeight,
  );

  static const _leading = 1.2;

  /// 줄 사이 · 칸 안쪽 여백.
  static const gap = AppSpacing.xs / 2;

  /// 한 칸에 보이는 막대 수. 넘치면 `+n`.
  static const maxBars = 2;

  final TextStyle dateStyle;

  /// 공휴일 이름 · 막대 제목 · `+n`.
  final TextStyle smallStyle;
  final double dateHeight;
  final double lineHeight;

  /// 날짜 줄 + 공휴일 이름 한 줄 + 막대 두 줄.
  double get cellHeight =>
      gap + dateHeight + (1 + maxBars) * (lineHeight + gap) + gap;
}

/// 월 달력의 한 칸 — 날짜(오른쪽에 남은 할 일 수 · `+n`) · 공휴일 이름 · 막대 두 줄까지.
class MonthCell extends StatelessWidget {
  const MonthCell({
    required this.day,
    required this.inMonth,
    required this.today,
    required this.selected,
    required this.holiday,
    required this.occurrences,
    required this.categories,
    required this.metrics,
    required this.onTap,
    this.todos = 0,
    super.key,
  });

  final DateTime day;

  /// 보이는 달의 날인지. 앞뒤 달의 날은 날짜를 흐리게.
  final bool inMonth;

  /// 앱이 아는 오늘(날짜만).
  final DateTime today;
  final bool selected;

  /// 공휴일 이름. 아니면 null.
  final String? holiday;
  final List<Occurrence> occurrences;

  /// 그날 마감인 남은 할 일 수.
  final int todos;
  final Map<String, EventCategory> categories;
  final MonthCellMetrics metrics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final name = holiday;
    final date = DiaryFormat.dateWithWeekday(l10n, day, today);
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      selected: selected,
      label: [
        l10n.walkScheduleDayCell(
          name == null ? date : '$date $name',
          occurrences.length,
        ),
        if (todos > 0) l10n.walkScheduleDayTodos(todos),
      ].join(', '),
      onTap: onTap,
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surface,
        borderRadius: AppRadius.smAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(MonthCellMetrics.gap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _dateLine(l10n, scheme),
                if (name != null)
                  _line(
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: metrics.smallStyle.copyWith(color: scheme.error),
                    ),
                  ),
                for (final o in occurrences.take(MonthCellMetrics.maxBars))
                  _line(
                    MonthEventBar(
                      title: o.content.title,
                      category: categories.of(o.content.categoryId),
                      style: metrics.smallStyle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateLine(AppLocalizations l10n, ColorScheme scheme) {
    final hidden = occurrences.length - MonthCellMetrics.maxBars;
    return SizedBox(
      height: metrics.dateHeight,
      child: Row(
        children: [
          DayNumber(
            day: day,
            isToday: day == today,
            isHoliday: holiday != null,
            inMonth: inMonth,
            metrics: metrics,
          ),
          Expanded(
            child: hidden > 0 || todos > 0
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (todos > 0) ...[
                          Icon(
                            Icons.check_box_outline_blank,
                            key: const Key('month-cell-todos'),
                            size: metrics.lineHeight,
                            color: scheme.primary,
                          ),
                          Text(
                            '$todos',
                            maxLines: 1,
                            style: metrics.smallStyle.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ],
                        if (hidden > 0 && todos > 0)
                          const SizedBox(width: MonthCellMetrics.gap),
                        if (hidden > 0)
                          Text(
                            l10n.walkScheduleMore(hidden),
                            maxLines: 1,
                            style: metrics.smallStyle.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _line(Widget child) => Padding(
    padding: const EdgeInsets.only(top: MonthCellMetrics.gap),
    child: SizedBox(height: metrics.lineHeight, child: child),
  );
}

/// 칸 안의 일정 한 줄 — 분류 색 막대 위에 제목.
class MonthEventBar extends StatelessWidget {
  const MonthEventBar({
    required this.title,
    required this.category,
    required this.style,
    super.key,
  });

  final String title;
  final EventCategory category;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = scheduleColorsOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.of(category.color),
        borderRadius: const BorderRadius.all(
          Radius.circular(MonthCellMetrics.gap),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MonthCellMetrics.gap),
        child: Text(
          title,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.clip,
          style: style.copyWith(color: colors.onColor(category.color)),
        ),
      ),
    );
  }
}

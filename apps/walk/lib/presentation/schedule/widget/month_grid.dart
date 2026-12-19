import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import 'month_cell.dart';
import 'period_pager.dart';

/// 월 달력 — 요일 줄과 달마다 한 쪽인 [PeriodPager]. 좌우로 밀면 달을 넘긴다.
///
/// 보이는 달은 밖에서 쥔다([month]). 밀어서 바뀌면 [onMonthChanged] 로 알리고, 밖에서 바뀌면
/// 그 쪽으로 넘어간다(이때는 알리지 않는다).
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    required this.month,
    required this.today,
    required this.selectedDay,
    required this.weekStart,
    required this.byDay,
    required this.categories,
    this.todoCounts = const {},
    required this.holidayOf,
    required this.onSelectDay,
    required this.onMonthChanged,
    super.key,
  });

  /// 보이는 달의 1일.
  final DateTime month;
  final DateTime today;
  final DateTime selectedDay;
  final int weekStart;
  final Map<DateTime, List<Occurrence>> byDay;
  final Map<String, EventCategory> categories;

  /// 날짜(자정) → 그날 마감인 남은 할 일 수. 칸의 날짜 줄에 작게 보인다.
  final Map<DateTime, int> todoCounts;
  final String? Function(DateTime day) holidayOf;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<DateTime> onMonthChanged;

  static int _pageOf(DateTime month) => month.year * 12 + month.month - 1;

  static DateTime _monthOf(int page) => DateTime(page ~/ 12, page % 12 + 1);

  @override
  Widget build(BuildContext context) {
    final metrics = MonthCellMetrics.of(context);
    final height = _MonthLayout(month, weekStart).heightOf(metrics);
    return Column(
      children: [
        _WeekdayRow(weekStart: weekStart),
        AnimatedContainer(
          duration: AppMotion.enabled(context)
              ? AppMotion.short
              : Duration.zero,
          curve: AppMotion.standard,
          height: height,
          child: PeriodPager(
            page: _pageOf(month),
            onPageChanged: (page) => onMonthChanged(_monthOf(page)),
            itemBuilder: (context, page) =>
                _page(_MonthLayout(_monthOf(page), weekStart), metrics),
          ),
        ),
      ],
    );
  }

  /// 달마다 줄 수가 달라 넘기는 동안 높이가 안 맞을 수 있다 — 위를 맞추고 넘치는 아래는 자른다.
  Widget _page(_MonthLayout layout, MonthCellMetrics metrics) => OverflowBox(
    alignment: Alignment.topCenter,
    minHeight: 0,
    maxHeight: layout.heightOf(metrics),
    child: Column(
      children: [
        for (var week = 0; week < layout.weeks; week++)
          SizedBox(
            height: metrics.cellHeight,
            child: Row(
              children: [
                for (var i = 0; i < DateTime.daysPerWeek; i++)
                  Expanded(child: _cell(layout, week, i, metrics)),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _cell(
    _MonthLayout layout,
    int week,
    int column,
    MonthCellMetrics metrics,
  ) {
    final day = layout.dayAt(week, column);
    return MonthCell(
      day: day,
      inMonth: day.month == layout.month.month,
      today: today,
      selected: day == selectedDay,
      holiday: holidayOf(day),
      occurrences: byDay[day] ?? const [],
      todos: todoCounts[day] ?? 0,
      categories: categories,
      metrics: metrics,
      onTap: () => onSelectDay(day),
    );
  }
}

/// 한 달의 칸 배치 — 1일이 든 주부터 말일이 든 주까지.
class _MonthLayout {
  _MonthLayout(this.month, int weekStart)
    : _lead =
          (DateTime(month.year, month.month).weekday - weekStart) %
          DateTime.daysPerWeek;

  final DateTime month;

  /// 1일 앞에 채우는 앞 달의 칸 수.
  final int _lead;

  int get weeks {
    final days = DateTime(month.year, month.month + 1, 0).day;
    return ((_lead + days) / DateTime.daysPerWeek).ceil();
  }

  DateTime dayAt(int week, int column) => DateTime(
    month.year,
    month.month,
    1 - _lead + week * DateTime.daysPerWeek + column,
  );

  double heightOf(MonthCellMetrics metrics) => weeks * metrics.cellHeight;
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow({required this.weekStart});

  final int weekStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final format = DateFormat.E(AppLocalizations.of(context).localeName);
    // 칸의 낭독에 요일이 들어 있다.
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < DateTime.daysPerWeek; i++)
            Expanded(
              child: Text(
                // 2024-01-01 이 월요일이라 요일 번호를 그대로 날로 쓴다.
                format.format(DateTime(2024, 1, weekStart + i)),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'month_cell.dart';

/// 달력의 날짜 숫자 — 오늘은 동그라미, 공휴일은 error 색.
class DayNumber extends StatelessWidget {
  const DayNumber({
    required this.day,
    required this.isToday,
    required this.isHoliday,
    required this.metrics,
    this.inMonth = true,
    super.key,
  });

  final DateTime day;
  final bool isToday;
  final bool isHoliday;

  /// 보이는 달의 날인지. 아니면 흐리게.
  final bool inMonth;
  final MonthCellMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (null) {
      _ when isToday => isHoliday ? scheme.onError : scheme.onPrimary,
      _ when isHoliday => scheme.error,
      _ when !inMonth => scheme.outline,
      _ => scheme.onSurface,
    };
    return Container(
      height: metrics.dateHeight,
      constraints: BoxConstraints(minWidth: metrics.dateHeight),
      alignment: Alignment.center,
      decoration: isToday
          ? BoxDecoration(
              color: isHoliday ? scheme.error : scheme.primary,
              shape: BoxShape.circle,
            )
          : null,
      child: Text(
        '${day.day}',
        maxLines: 1,
        style: metrics.dateStyle.copyWith(color: color),
      ),
    );
  }
}

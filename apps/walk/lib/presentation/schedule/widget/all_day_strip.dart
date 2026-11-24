import 'dart:math';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import 'day_layout.dart';
import 'schedule_block.dart';
import 'time_grid_metrics.dart';

/// 시간 눈금 위의 종일 칸 — 며칠짜리는 이어진 막대. 넘치면 안에서 스크롤한다.
/// 빈 곳을 길게 누르면 그날 종일 일정을 쓴다.
class AllDayStrip extends StatelessWidget {
  const AllDayStrip({
    required this.days,
    required this.today,
    required this.bars,
    required this.categories,
    required this.metrics,
    required this.height,
    required this.onOpen,
    required this.onLongPress,
    required this.onCreate,
    super.key,
  });

  final List<DateTime> days;
  final DateTime today;
  final List<AllDayBar> bars;
  final Map<String, EventCategory> categories;
  final TimeGridMetrics metrics;
  final double height;
  final void Function(Occurrence) onOpen;
  final void Function(Occurrence) onLongPress;
  final ValueChanged<DateTime> onCreate;

  /// 막대들의 줄 수.
  static int rowsOf(List<AllDayBar> bars) =>
      bars.fold(0, (rows, b) => max(rows, b.row + 1));

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    foregroundDecoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: metrics.gutterWidth,
          height: metrics.barHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                AppLocalizations.of(context).walkScheduleAllDay,
                style: metrics.cell.smallStyle.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              primary: false,
              child: SizedBox(
                height: max(height, metrics.barsHeight(rowsOf(bars))),
                child: _bars(context, constraints.maxWidth / days.length),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _bars(BuildContext context, double dayWidth) => Stack(
    children: [
      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // 낭독에서는 날짜 머리의 동작으로 만든다.
          excludeFromSemantics: true,
          onLongPressStart: (d) {
            Feedback.forLongPress(context);
            final column = d.localPosition.dx ~/ dayWidth;
            onCreate(days[column.clamp(0, days.length - 1)]);
          },
        ),
      ),
      for (final b in bars)
        Positioned(
          left: dayWidth * b.column,
          width: dayWidth * b.span,
          top: metrics.barHeight * b.row,
          height: metrics.barHeight,
          child: ScheduleBlock(
            occurrence: b.occurrence,
            day: days[b.column],
            today: today,
            category: categories.of(b.occurrence.content.categoryId),
            height: metrics.barHeight,
            metrics: metrics.cell,
            onTap: () => onOpen(b.occurrence),
            onLongPress: () => onLongPress(b.occurrence),
          ),
        ),
    ],
  );
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/usecase/new_event_start.dart';
import 'day_layout.dart';
import 'schedule_block.dart';
import 'time_grid_metrics.dart';

/// 하루의 24시간 열 — 일정 블록과 지금 선. 빈 시간을 길게 누르면 그 시각으로 새 일정.
class TimeGridColumn extends StatelessWidget {
  const TimeGridColumn({
    required this.day,
    required this.today,
    required this.nowMinute,
    required this.slots,
    required this.categories,
    required this.metrics,
    required this.showDetail,
    required this.onOpen,
    required this.onLongPress,
    required this.onCreate,
    super.key,
  });

  final DateTime day;
  final DateTime today;

  /// 지금 선의 자리(분). 오늘이 아니면 null.
  final int? nowMinute;
  final List<DaySlot> slots;
  final Map<String, EventCategory> categories;
  final TimeGridMetrics metrics;
  final bool showDetail;
  final void Function(Occurrence) onOpen;
  final void Function(Occurrence) onLongPress;
  final ValueChanged<DateTime> onCreate;

  @override
  Widget build(BuildContext context) {
    final now = nowMinute;
    // 낭독이 시각이 같은 옆 날로 넘어가지 않고 하루씩 읽게 묶는다.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // 낭독에서는 날짜 머리의 동작으로 만든다.
                excludeFromSemantics: true,
                onLongPressStart: (d) {
                  Feedback.forLongPress(context);
                  onCreate(
                    newEventSlot(day, metrics.minuteAt(d.localPosition.dy)),
                  );
                },
              ),
            ),
            for (final slot in slots) _block(slot, constraints.maxWidth),
            if (now != null)
              Positioned(
                top: metrics.offsetOf(now) - NowLine.height / 2,
                left: 0,
                right: 0,
                height: NowLine.height,
                child: const NowLine(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _block(DaySlot slot, double columnWidth) {
    final width = columnWidth / slot.columns;
    final height = metrics.offsetOf(slot.end - slot.start);
    return Positioned(
      left: width * slot.column,
      width: width,
      top: metrics.offsetOf(slot.start),
      height: height,
      child: ScheduleBlock(
        occurrence: slot.occurrence,
        day: day,
        today: today,
        category: categories.of(slot.occurrence.content.categoryId),
        height: height,
        metrics: metrics.cell,
        showDetail: showDetail,
        onTap: () => onOpen(slot.occurrence),
        onLongPress: () => onLongPress(slot.occurrence),
      ),
    );
  }
}

/// 지금 시각을 가리키는 선. 누르기를 가로채지 않는다.
class NowLine extends StatelessWidget {
  const NowLine({super.key});

  static const height = AppSpacing.sm;
  static const _thickness = AppSpacing.xs / 2;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return IgnorePointer(
      child: Row(
        children: [
          Container(
            width: height,
            height: height,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Expanded(
            child: SizedBox(
              height: _thickness,
              child: ColoredBox(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

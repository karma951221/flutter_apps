import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../diary/format/diary_format.dart';
import '../format/schedule_format.dart';
import 'category_dot.dart';
import 'month_cell.dart';

/// 주 · 일 보기의 일정 한 칸(눈금의 블록 · 종일 막대) — 분류 색 위에 제목.
///
/// 낮거나 좁으면 들어가는 만큼만 적는다. 가장 낮은 칸에도 한 줄은 들어간다.
class ScheduleBlock extends StatelessWidget {
  const ScheduleBlock({
    required this.occurrence,
    required this.day,
    required this.today,
    required this.category,
    required this.height,
    required this.metrics,
    required this.onTap,
    required this.onLongPress,
    this.showDetail = false,
    super.key,
  });

  final Occurrence occurrence;

  /// 이 칸이 놓인 날.
  final DateTime day;
  final DateTime today;
  final EventCategory category;
  final double height;
  final MonthCellMetrics metrics;

  /// 자리가 있으면 시각 · 장소 줄도 적는다.
  final bool showDetail;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = scheduleColorsOf(context);
    final content = occurrence.content;
    final time = ScheduleFormat.timeRange(context, occurrence, day);
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      label: [
        content.title,
        DiaryFormat.dateWithWeekday(l10n, day, today),
        time,
        if (occurrence.repeats) l10n.walkScheduleRepeats,
        categoryLabel(l10n, category),
      ].join(', '),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Material(
        color: colors.of(category.color),
        shape: RoundedRectangleBorder(
          // 나란한 칸 사이가 구분되게.
          side: BorderSide(color: Theme.of(context).colorScheme.surface),
          borderRadius: const BorderRadius.all(
            Radius.circular(MonthCellMetrics.gap),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: _text(
            metrics.smallStyle.copyWith(color: colors.onColor(category.color)),
            content.place.isEmpty ? time : '$time · ${content.place}',
          ),
        ),
      ),
    );
  }

  Widget _text(TextStyle style, String detail) {
    final lines = (height / metrics.lineHeight + precisionErrorTolerance)
        .floor();
    final withDetail = showDetail && lines > 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MonthCellMetrics.gap),
      child: Column(
        mainAxisAlignment: lines == 1
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: Text(
              occurrence.content.title,
              maxLines: withDetail ? lines - 1 : lines,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (withDetail)
            SizedBox(
              height: metrics.lineHeight,
              child: Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
        ],
      ),
    );
  }
}

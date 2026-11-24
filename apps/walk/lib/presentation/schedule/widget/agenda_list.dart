import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../format/schedule_format.dart';
import 'category_dot.dart';

/// 날짜별 일정 행 목록(슬리버) — 월 보기의 고른 날과 목록 보기가 함께 쓴다.
class AgendaList extends StatelessWidget {
  AgendaList({
    required this.byDay,
    required this.categories,
    required this.onOpen,
    required this.onLongPress,
    this.headerOf,
    this.reversed = false,
    super.key,
  }) : _items = [
         for (final MapEntry(key: day, value: list) in byDay.entries) ...[
           if (headerOf != null) (day, null),
           for (final o in list) (day, o),
         ],
       ];

  /// 날짜 순. 하루 안은 시작 순.
  final Map<DateTime, List<Occurrence>> byDay;
  final Map<String, EventCategory> categories;

  /// 날짜 머리 글. null 이면 머리 없이 행만.
  final String Function(DateTime day)? headerOf;

  /// 스크롤 뷰의 `center` 앞에 놓여 위로 자라는 슬리버면 true — 첫 항목이 맨 아래에 온다.
  final bool reversed;

  /// 행을 눌렀을 때. null 이면 누르지 못한다.
  final void Function(Occurrence)? onOpen;

  /// 행을 길게 눌렀을 때. null 이면 누르지 못한다.
  final void Function(Occurrence)? onLongPress;

  /// 한 줄씩 — 회차가 null 이면 그날의 머리.
  final List<(DateTime, Occurrence?)> _items;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: _items.length,
    itemBuilder: (context, index) {
      final (day, o) = _items[reversed ? _items.length - 1 - index : index];
      return o == null
          ? AppSectionHeader(headerOf!(day))
          : _row(context, day, o);
    },
  );

  Widget _row(BuildContext context, DateTime day, Occurrence o) {
    final open = onOpen;
    final longPress = onLongPress;
    final time = ScheduleFormat.timeRange(context, o, day);
    final place = o.content.place;
    // 띠는 아이콘보다 좁다 — 글자를 띠 옆으로 당긴다.
    return ListTileTheme.merge(
      minLeadingWidth: AppSpacing.xs,
      child: AppListTile(
        leading: CategoryDot(categories.of(o.content.categoryId)),
        title: Text(o.content.title),
        subtitle: Text(place.isEmpty ? time : '$time · $place'),
        trailing: o.repeats
            ? Icon(
                Icons.repeat,
                semanticLabel: AppLocalizations.of(context).walkScheduleRepeats,
              )
            : null,
        onTap: open == null ? null : () => open(o),
        onLongPress: longPress == null ? null : () => longPress(o),
      ),
    );
  }
}

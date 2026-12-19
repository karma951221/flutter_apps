import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../format/schedule_format.dart';
import 'category_dot.dart';

/// 날짜별 일정 행 목록(슬리버) — 월 보기의 고른 날과 목록 보기가 함께 쓴다.
///
/// [todosByDay] 가 있으면 그날 마감인 할 일을 일정 앞에 [todoRow] 로 그린다(2026-12-19, 할 일을 달력에
/// 합침). 할 일만 있는 날도 머리가 붙는다.
class AgendaList extends StatelessWidget {
  AgendaList({
    required this.byDay,
    required this.categories,
    required this.onOpen,
    required this.onLongPress,
    this.todosByDay = const {},
    this.todoRow,
    this.headerOf,
    this.reversed = false,
    super.key,
  }) : _items = [
         for (final day in _days(byDay, todosByDay)) ...[
           if (headerOf != null) (day, null),
           for (final t in todosByDay[day] ?? const <TodoItem>[]) (day, t),
           for (final o in byDay[day] ?? const <Occurrence>[]) (day, o),
         ],
       ],
       assert(todosByDay.isEmpty || todoRow != null);

  /// 두 맵의 날짜를 합쳐 날짜 순으로.
  static List<DateTime> _days(
    Map<DateTime, List<Occurrence>> events,
    Map<DateTime, List<TodoItem>> todos,
  ) => {...events.keys, ...todos.keys}.toList()..sort();

  /// 날짜 순. 하루 안은 시작 순.
  final Map<DateTime, List<Occurrence>> byDay;

  /// 날짜(자정) → 그날 마감인 할 일.
  final Map<DateTime, List<TodoItem>> todosByDay;
  final Widget Function(TodoItem)? todoRow;
  final Map<String, EventCategory> categories;

  /// 날짜 머리 글. null 이면 머리 없이 행만.
  final String Function(DateTime day)? headerOf;

  /// 스크롤 뷰의 `center` 앞에 놓여 위로 자라는 슬리버면 true — 첫 항목이 맨 아래에 온다.
  final bool reversed;

  final void Function(Occurrence) onOpen;
  final void Function(Occurrence) onLongPress;

  /// 한 줄씩 — 회차([Occurrence]) · 할 일([TodoItem]), null 이면 그날의 머리.
  final List<(DateTime, Object?)> _items;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: _items.length,
    itemBuilder: (context, index) {
      final (day, item) = _items[reversed ? _items.length - 1 - index : index];
      return switch (item) {
        Occurrence o => _row(context, day, o),
        TodoItem t => todoRow!(t),
        _ => AppSectionHeader(headerOf!(day)),
      };
    },
  );

  Widget _row(BuildContext context, DateTime day, Occurrence o) {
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
        onTap: () => onOpen(o),
        onLongPress: () => onLongPress(o),
      ),
    );
  }
}

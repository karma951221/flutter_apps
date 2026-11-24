import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import 'month_cell.dart';

/// 월 달력 — 요일 줄과 달마다 한 쪽인 [PageView]. 좌우로 밀면 달을 넘긴다.
///
/// 보이는 달은 밖에서 쥔다([month]). 밀어서 바뀌면 [onMonthChanged] 로 알리고, 밖에서 바뀌면
/// 그 쪽으로 넘어간다(이때는 알리지 않는다).
class MonthGrid extends StatefulWidget {
  const MonthGrid({
    required this.month,
    required this.today,
    required this.selectedDay,
    required this.weekStart,
    required this.byDay,
    required this.categories,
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
  final String? Function(DateTime day) holidayOf;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<DateTime> onMonthChanged;

  @override
  State<MonthGrid> createState() => _MonthGridState();
}

class _MonthGridState extends State<MonthGrid> {
  // 쪽은 [MonthGrid.month] 가 정한다 — 스크롤 저장소가 지난 쪽을 되살리지 않게 한다.
  late final _controller = PageController(
    initialPage: _pageOf(widget.month),
    keepPage: false,
  );

  /// 밖에서 바뀐 달로 넘어가는 중이면 그 이동의 번호. 이동 중에 지나치는 쪽은 알리지 않는다.
  int? _moving;
  int _moveCount = 0;

  static int _pageOf(DateTime month) => month.year * 12 + month.month - 1;

  static DateTime _monthOf(int page) => DateTime(page ~/ 12, page % 12 + 1);

  @override
  void didUpdateWidget(MonthGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// [MonthGrid.month] 의 쪽으로 간다. 밀어서 바뀐 것이면 이미 그 쪽이다.
  Future<void> _follow() async {
    if (!mounted || !_controller.hasClients) return;
    final target = _pageOf(widget.month);
    final page = _controller.page ?? target.toDouble();
    if (_moving == null && page.round() == target) return;
    final move = ++_moveCount;
    _moving = move;
    if ((page - target).abs() <= 1 && AppMotion.enabled(context)) {
      await _controller.animateToPage(
        target,
        duration: AppMotion.medium,
        curve: AppMotion.standard,
      );
    } else {
      _controller.jumpToPage(target);
    }
    // 더 새로운 이동이 이어받았으면 그 이동이 끝낸다.
    if (_moving == move) _moving = null;
  }

  void _report(int page) {
    if (_moving != null) return;
    final month = _monthOf(page);
    if (month != widget.month) widget.onMonthChanged(month);
  }

  /// 이동 중에 손으로 되돌려 놓으면 쪽이 바뀌었다는 알림이 없다 — 멈춘 자리로 맞춘다.
  bool _onScrollEnd(ScrollEndNotification n) {
    final page = _controller.page;
    if (page != null && page == page.roundToDouble()) _report(page.round());
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final metrics = MonthCellMetrics.of(context);
    final height = _MonthLayout(
      widget.month,
      widget.weekStart,
    ).heightOf(metrics);
    return Column(
      children: [
        _WeekdayRow(weekStart: widget.weekStart),
        AnimatedContainer(
          duration: AppMotion.enabled(context)
              ? AppMotion.short
              : Duration.zero,
          curve: AppMotion.standard,
          height: height,
          child: NotificationListener<ScrollEndNotification>(
            onNotification: _onScrollEnd,
            child: PageView.builder(
              controller: _controller,
              onPageChanged: _report,
              itemBuilder: (context, page) => _page(
                _MonthLayout(_monthOf(page), widget.weekStart),
                metrics,
              ),
            ),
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
      today: widget.today,
      selected: day == widget.selectedDay,
      holiday: widget.holidayOf(day),
      occurrences: widget.byDay[day] ?? const [],
      categories: widget.categories,
      metrics: metrics,
      onTap: () => widget.onSelectDay(day),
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

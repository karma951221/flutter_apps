import 'dart:async';
import 'dart:math';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../../../domain/schedule/usecase/new_event_start.dart';
import '../../../domain/schedule/usecase/occurrences.dart';
import '../cubit/schedule_state.dart';
import 'all_day_strip.dart';
import 'day_layout.dart';
import 'period_pager.dart';
import 'schedule_new_event_button.dart';
import 'time_grid_column.dart';
import 'time_grid_header.dart';
import 'time_grid_metrics.dart';

/// 주 · 일 보기 — 날짜 머리 · 종일 칸 아래에 24시간 눈금. 좌우로 밀면 주 · 하루를 넘긴다.
///
/// 열면 지금 시각(오늘이 보이지 않으면 8시)이 보이게 한 번 스크롤하고, 그 뒤로는 다시 그리거나 넘겨도
/// 보던 자리를 지킨다. 보기마다 새로 열리게 key 를 다르게 준다.
class TimeGrid extends StatefulWidget {
  const TimeGrid({
    required this.state,
    required this.clock,
    required this.active,
    required this.holidayOf,
    required this.onSelectDay,
    required this.onOpen,
    required this.onLongPress,
    required this.onCreate,
    required this.onCreateAllDay,
    required this.onDayChanged,
    this.noticeHeight = 0,
    this.todoCounts = const {},
    super.key,
  });

  /// 세로 스크롤.
  static const scrollKey = ValueKey('time-grid-scroll');

  final ScheduleState state;
  final Clock clock;

  /// 화면이 보이는지. 보이는 동안만 지금 선을 옮긴다.
  final bool active;
  final String? Function(DateTime day) holidayOf;

  /// 날짜 머리를 누르거나 밀어서 넘겼다.
  final ValueChanged<DateTime> onSelectDay;
  final void Function(Occurrence) onOpen;
  final void Function(Occurrence) onLongPress;

  /// 빈 시간에 새 일정 — 시작 시각을 준다.
  final ValueChanged<DateTime> onCreate;
  final ValueChanged<DateTime> onCreateAllDay;

  /// 보는 동안 자정을 넘겼다.
  final VoidCallback onDayChanged;

  /// 이 위의 한 줄 안내(`HiddenCategoriesLine`)가 차지한 높이 — 머리 고정은 그것이 없는 것처럼 정한다.
  final double noticeHeight;

  /// 날짜(자정) → 그날 마감인 남은 할 일 수. 날짜 머리에 작게 보인다(주 보기, 2026-12-19).
  final Map<DateTime, int> todoCounts;

  @override
  State<TimeGrid> createState() => TimeGridState();
}

class TimeGridState extends State<TimeGrid> {
  /// 오늘이 보이지 않을 때 처음 보일 시각.
  static const _dayStartMinute = 8 * Duration.minutesPerHour;

  /// 처음 보일 시각 위의 여유.
  static const _contextMinutes = Duration.minutesPerHour;

  late final AppLifecycleListener _lifecycle;
  late DateTime _now = widget.clock.now();
  late TimeGridMetrics _metrics;
  _GridScrollController? _scroll;
  Timer? _ticker;

  /// 앱이 앞에 있는지.
  bool _foreground = true;

  int get _days =>
      widget.state.view == ScheduleView.week ? DateTime.daysPerWeek : 1;

  /// 0쪽의 첫날([dayNumber]). 1900-01-01 이 월요일이라 주는 설정한 요일에서 시작한다.
  int get _firstDay =>
      dayNumber(DateTime(1900)) +
      (_days == 1 ? 0 : widget.state.weekStart - DateTime.monday);

  int get _page => (dayNumber(widget.state.anchor) - _firstDay) ~/ _days;

  List<DateTime> _daysOf(int page) => [
    for (var i = 0; i < _days; i++) dayFromNumber(_firstDay + page * _days + i),
  ];

  bool get _showsToday => _daysOf(_page).contains(dayOf(_now));

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _setForeground(false),
      onShow: () => _setForeground(true),
    );
    _syncTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _metrics = TimeGridMetrics.of(context);
    _scroll ??= _GridScrollController(
      _offsetShowing(_showsToday ? _nowMinute : _dayStartMinute),
    );
  }

  @override
  void didUpdateWidget(TimeGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _syncTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _lifecycle.dispose();
    _scroll?.dispose();
    super.dispose();
  }

  void _setForeground(bool foreground) {
    _foreground = foreground;
    setState(_syncTicker);
  }

  /// 보이는 동안만 분이 바뀔 때마다 지금을 다시 본다.
  void _syncTicker() {
    _ticker?.cancel();
    _ticker = null;
    if (!widget.active || !_foreground) return;
    _now = widget.clock.now();
    _scheduleTick();
  }

  void _scheduleTick() => _ticker = Timer(
    Duration(
      seconds: Duration.secondsPerMinute - _now.second,
      milliseconds: -_now.millisecond,
    ),
    _tick,
  );

  void _tick() {
    setState(() => _now = widget.clock.now());
    _scheduleTick();
    if (dayOf(_now) != widget.state.today) widget.onDayChanged();
  }

  int get _nowMinute => _now.hour * Duration.minutesPerHour + _now.minute;

  /// [minute] 이 위에 조금 여유를 두고 보이는 자리.
  double _offsetShowing(int minute) =>
      _metrics.offsetOf(max(0, minute - _contextMinutes));

  /// 지금 시각이 보이게 스크롤한다. 오늘로 넘기는 것은 밖의 몫이다.
  void scrollToNow() {
    setState(() => _now = widget.clock.now());
    _scroll?.moveTo(
      _offsetShowing(_nowMinute),
      // 쪽을 넘기는 동안 움직이면 새로 그려지는 쪽이 도중의 자리에서 시작한다.
      animate: _showsToday && AppMotion.enabled(context),
    );
  }

  void _onPageChanged(int page) => widget.onSelectDay(
    addDays(widget.state.selectedDay, (page - _page) * _days),
  );

  @override
  Widget build(BuildContext context) => PeriodPager(
    page: _page,
    onPageChanged: _onPageChanged,
    itemBuilder: (context, page) => _TimeGridPage(
      days: _daysOf(page),
      now: _now,
      metrics: _metrics,
      scroll: _scroll!,
      grid: widget,
    ),
  );
}

/// 넘기는 쪽들이 보던 자리를 함께 쓰는 세로 스크롤. 새 쪽은 마지막에 멈춘 자리에서 시작한다.
class _GridScrollController extends TrackingScrollController {
  _GridScrollController(double initial)
    : super(initialScrollOffset: initial, keepScrollOffset: false);

  void moveTo(double offset, {required bool animate}) {
    for (final p in positions) {
      final target = min(offset, p.maxScrollExtent);
      if (animate) {
        unawaited(
          p.animateTo(
            target,
            duration: AppMotion.medium,
            curve: AppMotion.standard,
          ),
        );
      } else {
        p.jumpTo(target);
      }
    }
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _ClampedStartPosition(
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    oldPosition: oldPosition,
  );
}

/// 처음 자리가 범위를 넘으면(밤 11시) 튕기지 않고 끝에서 시작한다.
class _ClampedStartPosition extends ScrollPositionWithSingleContext {
  _ClampedStartPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.oldPosition,
  }) : super(keepScrollOffset: false);

  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    final start = pixels.clamp(minScrollExtent, maxScrollExtent);
    if (hasContentDimensions || start == pixels) {
      return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
    }
    correctPixels(start);
    super.applyContentDimensions(minScrollExtent, maxScrollExtent);
    return false; // 옮긴 자리로 다시 배치한다.
  }
}

/// 한 주 · 하루.
class _TimeGridPage extends StatelessWidget {
  const _TimeGridPage({
    required this.days,
    required this.now,
    required this.metrics,
    required this.scroll,
    required this.grid,
  });

  static const _gridKey = ValueKey('time-grid-hours');

  /// 첫 사용 안내가 눈금을 이만큼(시간) 밑으로 줄이지 않는다(눈금은 스크롤된다).
  static const _hintGridHours = 2;

  /// 눈금이 이만큼(시간)도 안 남게 낮으면 머리와 종일 칸도 함께 스크롤한다(가로 화면 · 띠 · 큰 글씨).
  static const _minGridHours = 2;

  final List<DateTime> days;
  final DateTime now;
  final TimeGridMetrics metrics;
  final ScrollController scroll;
  final TimeGrid grid;

  ScheduleState get _state => grid.state;

  @override
  Widget build(BuildContext context) {
    final holidays = [for (final d in days) grid.holidayOf(d)];
    final bars = layoutAllDay(_state.occurrences, days);
    final rows = AllDayStrip.rowsOf(bars);
    final headerHeight = metrics.headerHeight(
      holiday: holidays.any((h) => h != null),
      todos: days.any((d) => (grid.todoCounts[d] ?? 0) > 0),
    );
    final stripHeight = metrics.stripHeight(rows);
    final firstUse = !_state.hasEvents;
    return LayoutBuilder(
      builder: (context, constraints) {
        // 머리 고정은 안내와 상관없이 정한다 — 안내가 머리를 밀어내면 안 된다.
        final pinned =
            constraints.maxHeight + grid.noticeHeight >=
            headerHeight + stripHeight + metrics.hourHeight * _minGridHours;
        // 첫 사용 안내는 눈금이 2시간(_hintGridHours)은 남을 때만 길게, 아니면 한 줄로, 그래도
        // 안 들어가면 뺀다. 고정이 풀린 낮은 화면은 머리와 함께 스크롤하니 길게.
        final hint = !firstUse
            ? null
            : !pinned
            ? _HintSize.full
            : _HintSize.fitting(
                context,
                constraints.maxWidth,
                constraints.maxHeight -
                    headerHeight -
                    stripHeight -
                    metrics.hourHeight * _hintGridHours,
              );
        final top = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: headerHeight, child: _header(holidays)),
            AllDayStrip(
              days: days,
              today: _state.today,
              bars: bars,
              categories: _state.categories,
              metrics: metrics,
              height: pinned ? stripHeight : metrics.barsHeight(rows),
              onOpen: grid.onOpen,
              onLongPress: grid.onLongPress,
              onCreate: grid.onCreateAllDay,
            ),
            // 첫 사용 안내는 눈금 아래가 아니라 스크롤 없이 보이는 머리 쪽에 둔다.
            if (hint != null) _FirstUseHint(size: hint),
          ],
        );
        return Column(
          children: [
            if (pinned) top,
            Expanded(
              child: CustomScrollView(
                key: TimeGrid.scrollKey,
                controller: scroll,
                // 0 은 늘 눈금의 0시다 — 함께 스크롤하는 머리는 그 위에 있다.
                center: _gridKey,
                slivers: [
                  if (!pinned) SliverToBoxAdapter(child: top),
                  SliverToBoxAdapter(key: _gridKey, child: _hours(context)),
                  // 위 안내가 길게 누르기까지 말하면(길게) 여기엔 두지 않는다.
                  if (hint != _HintSize.full)
                    SliverToBoxAdapter(
                      child: AppFootnote(
                        AppLocalizations.of(context).walkScheduleGridHint,
                      ),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: ScheduleNewEventButton.clearance),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _header(List<String?> holidays) {
    final byDay = occurrencesByDay(
      _state.occurrences,
      from: days.first,
      to: addDays(days.last, 1),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: metrics.gutterWidth),
        for (final (i, day) in days.indexed)
          Expanded(
            child: TimeGridHeaderCell(
              day: day,
              today: _state.today,
              selected: day == _state.selectedDay,
              holiday: holidays[i],
              count: byDay[day]?.length ?? 0,
              todos: grid.todoCounts[day] ?? 0,
              metrics: metrics,
              onTap: days.length > 1 ? () => grid.onSelectDay(day) : null,
              onCreate: () =>
                  grid.onCreate(newEventStart(day, grid.clock.now())),
              onCreateAllDay: () => grid.onCreateAllDay(day),
            ),
          ),
      ],
    );
  }

  Widget _hours(BuildContext context) => SizedBox(
    height: metrics.dayHeight,
    child: CustomPaint(
      painter: _GridLines(
        metrics: metrics,
        days: days.length,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: metrics.gutterWidth,
            child: _HourLabels(metrics: metrics),
          ),
          for (final day in days)
            Expanded(
              child: TimeGridColumn(
                day: day,
                today: _state.today,
                nowMinute: day == dayOf(now)
                    ? now.hour * Duration.minutesPerHour + now.minute
                    : null,
                slots: layoutDay(_state.occurrences, day),
                categories: _state.categories,
                metrics: metrics,
                showDetail: days.length == 1,
                onOpen: grid.onOpen,
                onLongPress: grid.onLongPress,
                onCreate: grid.onCreate,
              ),
            ),
        ],
      ),
    ),
  );
}

/// 왼쪽의 시각(0시는 맨 위라 적지 않는다).
class _HourLabels extends StatelessWidget {
  const _HourLabels({required this.metrics});

  final TimeGridMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final style = metrics.cell.smallStyle.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    // 블록의 낭독에 시각이 들어 있다.
    return ExcludeSemantics(
      child: Stack(
        children: [
          for (var h = 1; h < Duration.hoursPerDay; h++)
            Positioned(
              top: metrics.hourHeight * h - metrics.cell.lineHeight / 2,
              left: AppSpacing.xs,
              right: AppSpacing.xs,
              height: metrics.cell.lineHeight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(metrics.hourLabels[h], style: style),
              ),
            ),
        ],
      ),
    );
  }
}

/// 시간마다의 가로줄과 날 사이의 세로줄.
class _GridLines extends CustomPainter {
  const _GridLines({
    required this.metrics,
    required this.days,
    required this.color,
  });

  final TimeGridMetrics metrics;
  final int days;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final left = metrics.gutterWidth;
    for (var h = 0; h <= Duration.hoursPerDay; h++) {
      final y = metrics.hourHeight * h;
      canvas.drawLine(Offset(left, y), Offset(size.width, y), paint);
    }
    final dayWidth = (size.width - left) / days;
    for (var i = 0; i < days; i++) {
      final x = left + dayWidth * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_GridLines old) =>
      old.metrics.gutterWidth != metrics.gutterWidth ||
      old.metrics.hourHeight != metrics.hourHeight ||
      old.days != days ||
      old.color != color;
}

/// 첫 사용 안내의 크기 — 길게(첫 안내 두 줄 + 길게 누르기) 또는 짧게(＋ 안내만).
enum _HintSize {
  full,
  short;

  /// 안내 문단 하나의 여백. 높이를 가늠할 때도 같은 값을 쓴다.
  static const padding = EdgeInsets.fromLTRB(
    AppSpacing.md,
    AppSpacing.xs,
    AppSpacing.md,
    AppSpacing.sm,
  );

  /// [room] 높이 안에 드는 가장 긴 안내, 하나도 안 들어가면 null.
  static _HintSize? fitting(BuildContext context, double width, double room) {
    for (final size in values) {
      if (_FirstUseHint.heightOf(context, width, size) <= room) return size;
    }
    return null;
  }
}

/// 일정이 하나도 없을 때(첫 사용) 눈금 위에 두는 안내 — 월 · 목록 보기와 같은 말에 길게 누르기를
/// 더한다. 일정이 생기면 그리지 않고 길게 누르기 안내는 눈금 아래로 간다.
class _FirstUseHint extends StatelessWidget {
  const _FirstUseHint({required this.size});

  final _HintSize size;

  /// 안내 글(문단마다).
  static List<String> _texts(AppLocalizations l10n, _HintSize size) =>
      switch (size) {
        _HintSize.full => [
          '${l10n.walkScheduleEmptyFirst}\n${l10n.walkScheduleEmptyFirstHint}',
          l10n.walkScheduleGridHint,
        ],
        _HintSize.short => [l10n.walkScheduleEmptyFirstHint],
      };

  /// 그릴 때의 높이 — 머리를 고정한 채 들어가는지 가늠하는 데 쓴다.
  static double heightOf(BuildContext context, double width, _HintSize size) {
    final style = DefaultTextStyle.of(context).style
        .merge(Theme.of(context).textTheme.bodySmall)
        .copyWith(
          fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
        );
    final textWidth = width - _HintSize.padding.horizontal;
    var total = 0.0;
    for (final text in _texts(AppLocalizations.of(context), size)) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: textWidth);
      total += painter.height + _HintSize.padding.vertical;
      painter.dispose();
    }
    return total;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final text in _texts(AppLocalizations.of(context), size))
        AppFootnote(text, padding: _HintSize.padding),
    ],
  );
}

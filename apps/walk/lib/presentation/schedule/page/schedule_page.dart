import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/alarm/holiday/holiday_calendar.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../../../domain/schedule/usecase/new_event_start.dart';
import '../cubit/schedule_cubit.dart';
import '../cubit/schedule_state.dart';
import '../cubit/todo_cubit.dart';
import '../cubit/todo_state.dart';
import '../widget/day_todo_strip.dart';
import '../widget/hidden_categories_line.dart';
import '../widget/schedule_header.dart';
import '../widget/schedule_list_view.dart';
import '../widget/schedule_month_view.dart';
import '../widget/schedule_reminder_banners.dart';
import '../widget/time_grid.dart';
import '../widget/todo_add_sheet.dart';
import 'categories_page.dart';
import 'event_actions.dart';
import 'event_detail_page.dart';
import 'event_editor_page.dart';

/// 도구 › 일정 — 보기 넷(월 · 주 · 일 · 목록)으로 일정과 할 일을 본다. 앱바는 도구 탭이 그린다.
///
/// 할 일은 따로 보기가 없다(2026-12-19 합침) — 월 칸 · 주 날짜 머리의 수, 월 보기의 고른 날 · 일 보기 위 띠 ·
/// 목록 보기에 보이고, 머리의 [할 일 추가] 로 넣는다(월 · 주 · 일은 고른 날이 마감).
///
/// [ScheduleCubit] 은 셸 위에 있어(앱이 떠 있는 동안 하나) 여기서는 읽기만 한다. [TodoCubit] 은 여기서 만든다.
class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key, required this.active});

  /// 셸에서 이 화면이 보이는지 — 도구 탭 › 일정이 골라져 있고 셸 위에 다른 라우트가 얹혀 있지
  /// 않을 때. 보이게 될 때와 보이는 동안 앱이 돌아올 때 오늘을 다시 보고 읽는다.
  final bool active;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final _holidays = getIt<HolidayCalendar>();
  late final AppLifecycleListener _lifecycle;

  /// 띠가 차지하는 최대 높이(화면에 대한 비율).
  static const _bannerFraction = 0.35;

  /// 일 보기 위 할 일 띠의 최대 높이(화면에 대한 비율).
  static const _todoStripFraction = 0.3;

  /// 목록 보기의 스크롤. 0 이 오늘이다.
  final _listScroll = ScrollController(keepScrollOffset: false);

  /// 주 · 일 보기의 눈금 — 보기를 바꾸면 새로 열린다.
  final _gridKeys = {
    for (final view in [ScheduleView.week, ScheduleView.day])
      view: GlobalKey<TimeGridState>(),
  };

  late final TodoCubit _todos = getIt<TodoCubit>();

  ScheduleCubit get _cubit => context.read<ScheduleCubit>();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    if (widget.active) _shown();
  }

  @override
  void didUpdateWidget(SchedulePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) _shown();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _listScroll.dispose();
    unawaited(_todos.close());
    super.dispose();
  }

  void _onResume() {
    if (widget.active) _shown();
  }

  /// 보이게 됐다 — 오늘을 다시 보고 일정과 할 일을 읽는다.
  void _shown() {
    unawaited(_cubit.shown());
    unawaited(_todos.shown());
  }

  void _addTodo(BuildContext context) {
    final state = _cubit.state;
    unawaited(
      showTodoAddSheet(
        context,
        due: state.view == ScheduleView.list ? null : state.selectedDay,
      ),
    );
  }

  void _goToday() {
    _gridKeys[_cubit.state.view]?.currentState?.scrollToNow();
    unawaited(_cubit.today());
    if (!_listScroll.hasClients) return;
    if (AppMotion.enabled(context)) {
      unawaited(
        _listScroll.animateTo(
          0,
          duration: AppMotion.medium,
          curve: AppMotion.standard,
        ),
      );
    } else {
      _listScroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _todos,
    child: BlocBuilder<TodoCubit, TodoState>(
      builder: (context, todos) => BlocBuilder<ScheduleCubit, ScheduleState>(
        builder: (context, state) => LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              // 큰 글씨 · 작은 화면에서도 달력이 남게 — 넘치면 띠끼리 스크롤된다.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * _bannerFraction,
                ),
                child: SingleChildScrollView(
                  child: ScheduleReminderBanners(state: state),
                ),
              ),
              ScheduleHeader(
                state: state,
                onPrevious: () => unawaited(_cubit.previous()),
                onNext: () => unawaited(_cubit.next()),
                onToday: _goToday,
                onViewChanged: (view) => unawaited(_cubit.setView(view)),
                onAddTodo: () => _addTodo(context),
              ),
              if (state.hiddenCategories > 0)
                HiddenCategoriesLine(
                  count: state.hiddenCategories,
                  onShow: () => unawaited(CategoriesPage.open(context)),
                ),
              if (state.view == ScheduleView.day && state.loaded)
                DayTodoStrip(
                  todos: todos,
                  day: state.selectedDay,
                  maxHeight: constraints.maxHeight * _todoStripFraction,
                ),
              Expanded(
                child: _body(AppLocalizations.of(context), state, todos),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _body(AppLocalizations l10n, ScheduleState state, TodoState todos) {
    if (state.failure != null) {
      return _notice(
        AppPlaceholder(
          icon: Icons.error_outline,
          message: l10n.walkScheduleLoadFailed,
          actionLabel: l10n.commonRetry,
          onAction: () => unawaited(_cubit.load()),
        ),
      );
    }
    if (!state.loaded) return const AppLoading(delayed: true);
    return switch (state.view) {
      ScheduleView.month => ScheduleMonthView(
        state: state,
        todos: todos,
        holidayOf: _holidays.nameOf,
        onSelectDay: (day) => unawaited(_cubit.selectDay(day)),
        onMonthChanged: (month) => unawaited(_cubit.showMonth(month)),
        onOpen: _open,
        onLongPress: _showActions,
      ),
      ScheduleView.list => ScheduleListView(
        state: state,
        todos: todos,
        controller: _listScroll,
        holidayOf: _holidays.nameOf,
        onLoadEarlier: () => unawaited(_cubit.loadEarlier()),
        onOpen: _open,
        onLongPress: _showActions,
      ),
      ScheduleView.week || ScheduleView.day => TimeGrid(
        key: _gridKeys[state.view],
        state: state,
        clock: getIt<Clock>(),
        active: widget.active,
        holidayOf: _holidays.nameOf,
        onSelectDay: (day) => unawaited(_cubit.selectDay(day)),
        onOpen: _open,
        onLongPress: _showActions,
        onCreate: _create,
        onCreateAllDay: _createAllDay,
        onDayChanged: () => unawaited(_cubit.shown()),
        noticeHeight: state.hiddenCategories > 0
            ? HiddenCategoriesLine.heightOf(context)
            : 0,
        // 일 보기는 눈금 위 할 일 띠가 있어 수를 겹쳐 쓰지 않는다.
        todoCounts: state.view == ScheduleView.week
            ? todos.openCountsByDay
            : const {},
      ),
    };
  }

  void _open(Occurrence o) => unawaited(
    EventDetailPage.open(
      context,
      eventId: o.eventId,
      occurrenceDay: o.occurrenceDay,
    ),
  );

  void _create(DateTime start) => unawaited(
    EventEditorPage.open(
      context,
      initial: newEventContent(
        start,
        reminder: getIt<SchedulePreferences>().defaultTimedReminder,
      ),
    ),
  );

  void _createAllDay(DateTime day) => unawaited(
    EventEditorPage.open(
      context,
      initial: newAllDayContent(
        day,
        reminder: getIt<SchedulePreferences>().defaultAllDayReminder,
      ),
    ),
  );

  void _showActions(Occurrence o) => unawaited(showEventActions(context, o));

  Widget _notice(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/alarm/holiday/holiday_calendar.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../cubit/schedule_cubit.dart';
import '../cubit/schedule_state.dart';
import '../widget/schedule_header.dart';
import '../widget/schedule_list_view.dart';
import '../widget/schedule_month_view.dart';
import '../widget/schedule_reminder_banners.dart';
import 'event_actions.dart';
import 'event_detail_page.dart';

/// 도구 › 일정 — 보기 넷(월 · 주 · 일 · 목록)으로 일정을 본다. 앱바는 도구 탭이 그린다.
///
/// cubit 은 셸 위에 있어(앱이 떠 있는 동안 하나) 여기서는 읽기만 한다.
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

  /// 목록 보기의 스크롤. 0 이 오늘이다.
  final _listScroll = ScrollController(keepScrollOffset: false);

  ScheduleCubit get _cubit => context.read<ScheduleCubit>();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    if (widget.active) unawaited(_cubit.shown());
  }

  @override
  void didUpdateWidget(SchedulePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) unawaited(_cubit.shown());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _listScroll.dispose();
    super.dispose();
  }

  void _onResume() {
    if (widget.active) unawaited(_cubit.shown());
  }

  void _goToday() {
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
  Widget build(BuildContext context) =>
      BlocBuilder<ScheduleCubit, ScheduleState>(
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
              ),
              Expanded(child: _body(AppLocalizations.of(context), state)),
            ],
          ),
        ),
      );

  Widget _body(AppLocalizations l10n, ScheduleState state) {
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
        holidayOf: _holidays.nameOf,
        onSelectDay: (day) => unawaited(_cubit.selectDay(day)),
        onMonthChanged: (month) => unawaited(_cubit.showMonth(month)),
        onOpen: _open,
        onLongPress: _showActions,
      ),
      ScheduleView.list => ScheduleListView(
        state: state,
        controller: _listScroll,
        holidayOf: _holidays.nameOf,
        onLoadEarlier: () => unawaited(_cubit.loadEarlier()),
        onOpen: _open,
        onLongPress: _showActions,
      ),
      // 주 · 일 시간표가 들어오기 전 임시.
      ScheduleView.week || ScheduleView.day => _notice(
        AppPlaceholder(
          icon: Icons.calendar_view_week_outlined,
          message: l10n.walkScheduleViewPending,
        ),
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

  void _showActions(Occurrence o) => unawaited(showEventActions(context, o));

  Widget _notice(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

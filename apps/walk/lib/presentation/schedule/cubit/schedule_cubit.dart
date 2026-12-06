import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../../../domain/schedule/usecase/occurrences.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import 'schedule_state.dart';

/// 일정 화면(도구 › 일정)의 보기 · 고른 날 · 펼친 회차.
///
/// 만들 때는 읽지 않는다 — 화면이 보일 때 [shown] 이 읽는다. 다른 화면이 저장하면
/// ([ScheduleUseCase.changes]) 스스로 다시 읽는다.
@injectable
class ScheduleCubit extends Cubit<ScheduleState> {
  ScheduleCubit(this._useCase, this._prefs, this._clock)
    : super(
        _initial(
          _prefs,
          dayOf(_clock.now()),
        ).copyWith(remindersFailed: _useCase.remindersFailed),
      ) {
    _changes = _useCase.changes.listen((_) => unawaited(load()));
    _failures = _useCase.remindersFailedChanges.listen(
      (failed) => emit(state.copyWith(remindersFailed: failed)),
    );
  }

  final ScheduleUseCase _useCase;
  final SchedulePreferences _prefs;
  final Clock _clock;
  late final StreamSubscription<void> _changes;
  late final StreamSubscription<bool> _failures;

  /// 마지막으로 시작한 읽기의 번호. 그보다 앞선 읽기의 답은 버린다(달을 빠르게 넘길 때).
  int _sequence = 0;

  static ScheduleState _initial(SchedulePreferences prefs, DateTime today) =>
      ScheduleState(
        view: prefs.lastView,
        anchor: _anchorFor(prefs.lastView, today, prefs.weekStart),
        selectedDay: today,
        today: today,
        weekStart: prefs.weekStart,
        listFrom: today,
      );

  static DateTime _anchorFor(ScheduleView view, DateTime day, int weekStart) =>
      switch (view) {
        ScheduleView.month => _firstOfMonth(day),
        ScheduleView.week => startOfWeek(day, weekStart),
        ScheduleView.day || ScheduleView.list || ScheduleView.todo => day,
      };

  static DateTime _firstOfMonth(DateTime d) => DateTime(d.year, d.month);

  static bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// 지금 보기의 범위를 다시 읽는다.
  Future<void> load() async {
    final sequence = ++_sequence;
    emit(state.copyWith(loading: true));
    final (from, to) = _range();
    try {
      final occurrences = await _expand(from, to);
      final categories = await _useCase.categories();
      final hasEvents = await _useCase.hasAnyEvent();
      final hasReminders = await _useCase.hasUpcomingReminders();
      final hiddenCategories = await _useCase.hiddenCategoriesInUse();
      if (isClosed || sequence != _sequence) return;
      emit(
        state.copyWith(
          occurrences: occurrences,
          categories: {for (final c in categories) c.id: c},
          hasEvents: hasEvents,
          hasReminders: hasReminders,
          hiddenCategories: hiddenCategories,
          loading: false,
          loaded: true,
          failure: null,
        ),
      );
    } on Object catch (e, s) {
      log('load failed', name: 'schedule', error: e, stackTrace: s);
      if (isClosed || sequence != _sequence) return;
      emit(state.copyWith(loading: false, failure: const Failure.unknown()));
    }
  }

  /// 화면이 보이게 되거나 앱이 돌아왔다 — 오늘 · 주 시작을 다시 보고 읽는다.
  ///
  /// 백업 복원처럼 변경 알림 없이 바뀐 것도 여기서 따라잡으므로 늘 다시 읽는다.
  Future<void> shown() {
    _refreshToday();
    return load();
  }

  void _refreshToday() {
    final old = state.today;
    final today = dayOf(_clock.now());
    final selected = state.selectedDay == old ? today : state.selectedDay;
    emit(
      state.copyWith(
        today: today,
        weekStart: _prefs.weekStart,
        selectedDay: selected,
        anchor: _anchorFor(state.view, selected, _prefs.weekStart),
        listFrom: state.listFrom == old ? today : state.listFrom,
      ),
    );
  }

  /// 보기를 바꾸고 기억한다.
  Future<void> setView(ScheduleView view) {
    if (view == state.view) return Future.value();
    // 기억하지 못해도 화면은 바뀐다.
    unawaited(_prefs.setLastView(view).catchError((Object _) {}));
    emit(
      state.copyWith(
        view: view,
        anchor: _anchorFor(view, state.selectedDay, state.weekStart),
      ),
    );
    return load();
  }

  Future<void> next() => _step(1);

  Future<void> previous() => _step(-1);

  Future<void> _step(int direction) {
    final a = state.anchor;
    return switch (state.view) {
      ScheduleView.month => showMonth(DateTime(a.year, a.month + direction)),
      ScheduleView.week => _goTo(
        addDays(state.selectedDay, DateTime.daysPerWeek * direction),
      ),
      ScheduleView.day => _goTo(addDays(state.selectedDay, direction)),
      ScheduleView.list || ScheduleView.todo => Future.value(),
    };
  }

  /// [month] 의 달을 보인다. 고른 날은 이번 달이면 오늘, 아니면 1일.
  Future<void> showMonth(DateTime month) {
    if (_sameMonth(month, state.anchor)) return Future.value();
    return _goTo(
      _sameMonth(month, state.today) ? state.today : _firstOfMonth(month),
    );
  }

  /// 오늘로 돌아온다.
  Future<void> today() {
    _refreshToday();
    emit(
      state.copyWith(
        selectedDay: state.today,
        anchor: _anchorFor(state.view, state.today, state.weekStart),
      ),
    );
    return load();
  }

  /// 날짜를 고른다. 월 달력에서 칸에 걸친 다른 달의 날이면 그 달로 넘어간다.
  Future<void> selectDay(DateTime day) => _goTo(dayOf(day));

  /// [day] 를 고르고, 보이는 기간이 바뀌면 다시 읽는다.
  Future<void> _goTo(DateTime day) {
    final anchor = _anchorFor(state.view, day, state.weekStart);
    final moved = anchor != state.anchor;
    emit(state.copyWith(selectedDay: day, anchor: anchor));
    return moved ? load() : Future.value();
  }

  /// 목록 보기에서 지난 일정을 한 달 더 읽는다.
  Future<void> loadEarlier() {
    if (state.loading) return Future.value();
    emit(state.copyWith(listFrom: earlierMonth(state.listFrom)));
    return load();
  }

  /// [loadEarlier] 가 더 보일 달의 1일 — 달 가운데면 그 달, 1일이면 앞 달.
  static DateTime earlierMonth(DateTime listFrom) => DateTime(
    listFrom.year,
    listFrom.day > 1 ? listFrom.month : listFrom.month - 1,
  );

  /// 보이는 기간과 그 앞뒤 하나씩(넘기는 동안 보이게). 목록은 보이는 만큼.
  (DateTime, DateTime) _range() {
    final a = state.anchor;
    return switch (state.view) {
      ScheduleView.month => (
        DateTime(a.year, a.month - 1),
        DateTime(a.year, a.month + 2),
      ),
      ScheduleView.week => (
        addDays(a, -DateTime.daysPerWeek),
        addDays(a, 2 * DateTime.daysPerWeek),
      ),
      ScheduleView.day => (addDays(a, -1), addDays(a, 2)),
      // 할 일 보기는 일정을 그리지 않지만 띠(알림)가 쓰는 값은 목록과 같게 읽는다.
      ScheduleView.list || ScheduleView.todo => (state.listFrom, state.listTo),
    };
  }

  /// [maxExpandDays] 보다 긴 범위는 나눠 펼친다. 나눈 자리에 걸친 회차는 한 번만 담는다.
  Future<List<Occurrence>> _expand(DateTime from, DateTime to) async {
    final result = <Occurrence>[];
    final seen = <(String, DateTime)>{};
    for (var start = from; start.isBefore(to);) {
      final limit = DateTime(
        start.year,
        start.month,
        start.day + maxExpandDays,
      );
      final end = limit.isBefore(to) ? limit : to;
      for (final o in await _useCase.occurrences(start, end)) {
        if (seen.add((o.eventId, o.occurrenceDay))) result.add(o);
      }
      start = end;
    }
    return result;
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    await _failures.cancel();
    return super.close();
  }
}

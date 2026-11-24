import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/alarm/permission/alarm_permissions.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../../../domain/schedule/usecase/new_event_start.dart';
import '../../../domain/schedule/usecase/occurrences.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import 'event_editor_state.dart';

/// 일정 작성 · 고치기. [startNew] 나 [startEdit] 로 시작한다.
@injectable
class EventEditorCubit extends Cubit<EventEditorState> {
  EventEditorCubit(
    this._useCase,
    this._prefs,
    this._clock,
    this._ids,
    this._permissions,
  ) : super(_initial(_prefs, _clock));

  final ScheduleUseCase _useCase;
  final SchedulePreferences _prefs;
  final Clock _clock;
  final IdGenerator _ids;
  final AlarmPermissions _permissions;

  /// 고치는 일정. 새 일정이면 null.
  String? _editingId;

  /// 새 일정의 id. 저장에 실패해 다시 저장해도 같은 일정이다.
  late final _newId = _ids.newId();

  /// 종일을 켜기 전의 시각과 그때의 날짜 — 다시 끄면 시각을 되살린다.
  _TimedSpan? _timed;

  /// 종일 스위치가 마지막으로 바꾼 알림 — 되돌리면 그대로 돌아온다.
  ({List<int> before, List<int> after})? _swappedReminders;

  /// 마지막으로 시작한 겹침 읽기의 번호. 그보다 앞선 답은 버린다.
  int _overlapSequence = 0;

  static EventEditorState _initial(SchedulePreferences prefs, Clock clock) {
    final now = clock.now();
    final content = newEventContent(
      newEventStart(dayOf(now), now),
      reminder: prefs.defaultTimedReminder,
    );
    return EventEditorState(
      status: EventEditorStatus.loading,
      isNew: true,
      opened: content,
      draft: content,
    );
  }

  /// [initial] 로 새 일정을 시작한다(복제 포함). 없으면 다음 정각부터 1시간.
  Future<void> startNew([EventContent? initial]) {
    final content = initial ?? state.draft;
    emit(
      state.copyWith(
        status: EventEditorStatus.ready,
        opened: content,
        draft: content,
      ),
    );
    unawaited(_readOverlaps());
    return _readCategories();
  }

  /// [id] 일정을 읽어 채운다. 반복 일정이면 시리즈의 내용이다.
  Future<void> startEdit(String id) async {
    _editingId = id;
    emit(state.copyWith(status: EventEditorStatus.loading, isNew: false));
    final ScheduleEvent? event;
    try {
      event = await _useCase.event(id);
    } on Object catch (e, s) {
      log('event failed', name: 'schedule', error: e, stackTrace: s);
      if (!isClosed) emit(state.copyWith(status: EventEditorStatus.failed));
      return;
    }
    if (isClosed) return;
    if (event == null || event.deletedAt != null) {
      emit(state.copyWith(status: EventEditorStatus.gone));
      return;
    }
    emit(
      state.copyWith(
        status: EventEditorStatus.ready,
        opened: event.content,
        draft: event.content,
        openedRule: event.rule,
        draftRule: event.rule,
        timeLocked: _repeats(event),
      ),
    );
    unawaited(_readOverlaps());
    await _readCategories();
  }

  void setTitle(String title) => _edit(state.draft.copyWith(title: title));

  void setNote(String note) => _edit(state.draft.copyWith(note: note));

  void setCategory(String id) => _edit(state.draft.copyWith(categoryId: id));

  /// 글자를 고치면 고른 곳의 좌표는 버린다.
  void setPlace(String place) {
    if (place == state.draft.place) return;
    _edit(state.draft.copyWith(place: place, lat: null, lng: null));
  }

  /// 장소 찾기에서 고른 곳.
  void pickPlace(String place, {required double lat, required double lng}) =>
      _edit(state.draft.copyWith(place: place, lat: lat, lng: lng));

  /// 알림을 더한다. 이미 있거나 [kMaxReminders]개가 찼으면 그대로.
  void addReminder(int minutes) {
    final now = state.draft.reminders;
    if (now.length >= kMaxReminders) return;
    _edit(
      state.draft.copyWith(reminders: normalizeReminders([...now, minutes])),
    );
  }

  void removeReminder(int minutes) => _edit(
    state.draft.copyWith(
      reminders: [
        for (final m in state.draft.reminders)
          if (m != minutes) m,
      ],
    ),
  );

  /// 길이를 지키며 끝도 옮긴다. 끝이 이미 시작보다 앞이면 끝은 그대로 둔다.
  void setStart(DateTime start) {
    if (state.timeLocked) return;
    final d = state.draft;
    final end = state.endBeforeStart
        ? d.end
        : addWall(start, wallDifference(d.end, d.start));
    _edit(d.copyWith(start: start, end: end), timeChanged: true);
  }

  void setEnd(DateTime end) {
    if (state.timeLocked) return;
    _edit(state.draft.copyWith(end: end), timeChanged: true);
  }

  /// 종일이면 날짜만 남긴다. 끄면 켜기 전의 시각을, 처음부터 종일이었으면 새 일정의 기본 시각을 쓴다.
  void setAllDay(bool allDay) {
    final d = state.draft;
    if (state.timeLocked || allDay == d.allDay) return;
    final DateTime start;
    final DateTime end;
    if (allDay) {
      start = dayOf(d.start);
      end = state.endBeforeStart ? dayOf(d.end) : daysCovered(d).last;
      _timed = _TimedSpan(d.start, d.end, start, end);
    } else if (_timed case final t?) {
      start = addWall(t.start, wallDifference(d.start, t.startDay));
      end = addWall(t.end, wallDifference(d.end, t.endDay));
    } else {
      final suggested = newEventStart(d.start, _clock.now());
      // 밤 11시가 지난 오늘은 기본 시작이 내일이다 — 고른 날짜를 지킨다.
      start = dayOf(suggested) == d.start
          ? suggested
          : addWall(d.start, _lastHour);
      final sameDayEnd = newEventContent(start, reminder: null).end;
      end = addWall(sameDayEnd, wallDifference(d.end, d.start));
    }
    _edit(
      d.copyWith(
        allDay: allDay,
        start: start,
        end: end,
        reminders: _remindersFor(allDay),
      ),
      timeChanged: true,
    );
  }

  List<int> _remindersFor(bool allDay) {
    final now = state.draft.reminders;
    final swapped = _swappedReminders;
    if (swapped != null && _same(swapped.after, now)) {
      _swappedReminders = null;
      return swapped.before;
    }
    final List<int> next;
    if (state.isNew && _same(now, _defaultReminders(!allDay))) {
      next = _defaultReminders(allDay);
    } else if (allDay) {
      // 종일 일정의 알림은 날 단위다.
      next = normalizeReminders(now.map((m) => m - m % _dayMinutes));
    } else {
      next = now;
    }
    _swappedReminders = (before: now, after: next);
    return next;
  }

  static const _dayMinutes = 24 * 60;
  static const _lastHour = Duration(hours: 23);

  List<int> _defaultReminders(bool allDay) => [
    ?(allDay ? _prefs.defaultAllDayReminder : _prefs.defaultTimedReminder),
  ];

  static bool _same(List<int> a, List<int> b) =>
      a.length == b.length && a.indexed.every((e) => b[e.$1] == e.$2);

  void _edit(EventContent draft, {bool timeChanged = false}) {
    emit(state.copyWith(draft: draft));
    if (timeChanged) unawaited(_readOverlaps());
  }

  Future<void> _readCategories() async {
    try {
      final categories = await _useCase.categories();
      if (isClosed) return;
      emit(state.copyWith(categories: {for (final c in categories) c.id: c}));
    } on Object catch (e, s) {
      // 분류를 못 읽어도 기본 분류로 쓸 수 있다.
      log('categories failed', name: 'schedule', error: e, stackTrace: s);
    }
  }

  Future<void> _readOverlaps() async {
    final sequence = ++_overlapSequence;
    var overlaps = state.overlaps;
    try {
      overlaps = state.endBeforeStart
          ? const []
          : await _useCase.overlapping(state.draft, exceptId: _editingId);
    } on Object catch (e, s) {
      // 겹침은 안내일 뿐이다.
      log('overlapping failed', name: 'schedule', error: e, stackTrace: s);
      overlaps = const [];
    }
    if (isClosed || sequence != _overlapSequence) return;
    emit(state.copyWith(overlaps: overlaps));
  }

  /// 저장했으면 true. 막혔거나(끝 < 시작 · 이미 저장) 실패하면 false — 실패는 [EventEditorState.failure].
  ///
  /// 빈 제목은 [untitled] 로 저장한다. 반복 규칙은 저장된 것을 그대로 둔다. 알림이 있으면 저장한 뒤
  /// 알림 권한을 묻는다.
  Future<bool> save({required String untitled}) async {
    if (state.saving ||
        state.status != EventEditorStatus.ready ||
        state.endBeforeStart) {
      return false;
    }
    emit(state.copyWith(saving: true, failure: null));
    final draft = state.draft;
    final title = draft.title.trim();
    final content = draft.copyWith(
      title: title.isEmpty ? untitled : title,
      place: draft.place.trim(),
    );
    try {
      final event = await _eventToSave(content);
      if (event == null) return _fail(const Failure.notFound());
      await _useCase.saveEvent(event);
      if (content.reminders.isNotEmpty) await _ensureNotification();
      // saving 을 풀지 않는다 — 화면이 닫히는 동안 또 눌러도 저장하지 않게.
      return true;
    } on Object catch (e, s) {
      log('save failed', name: 'schedule', error: e, stackTrace: s);
      return _fail(const Failure.unknown());
    }
  }

  /// 알림 권한을 묻는다(세션에 한 번). 거부 · 실패해도 저장은 끝난 것이다 — 일정 화면의 띠가 알린다.
  Future<void> _ensureNotification() async {
    try {
      await _permissions.notification.ensure();
    } on Object catch (e, s) {
      log('permission failed', name: 'schedule', error: e, stackTrace: s);
    }
  }

  bool _fail(Failure failure) {
    if (!isClosed) emit(state.copyWith(saving: false, failure: failure));
    return false;
  }

  /// 저장할 일정. 고치는 사이 지워졌으면 null — 저장하면 되살아나므로.
  Future<ScheduleEvent?> _eventToSave(EventContent content) async {
    final now = _clock.now();
    final id = _editingId;
    if (id == null) {
      return ScheduleEvent(
        id: _newId,
        content: content,
        createdAt: now,
        updatedAt: now,
      );
    }
    final current = await _useCase.event(id);
    if (current == null || current.deletedAt != null) return null;
    // 반복 일정의 날짜 · 시각은 저장된 것을 지킨다([EventEditorState.timeLocked]).
    final kept = _repeats(current)
        ? content.copyWith(
            allDay: current.content.allDay,
            start: current.content.start,
            end: current.content.end,
          )
        : content;
    return current.copyWith(content: kept, updatedAt: now);
  }

  static bool _repeats(ScheduleEvent e) => e.rule != null || e.rawRule != null;
}

/// 종일을 켜기 전의 시작 · 끝과, 종일로 바뀐 날짜.
class _TimedSpan {
  const _TimedSpan(this.start, this.end, this.startDay, this.endDay);

  final DateTime start;
  final DateTime end;
  final DateTime startDay;
  final DateTime endDay;
}

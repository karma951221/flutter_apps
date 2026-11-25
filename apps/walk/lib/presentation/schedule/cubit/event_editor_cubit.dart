import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/alarm/permission/alarm_permissions.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/recurrence.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../../../domain/schedule/usecase/new_event_start.dart';
import '../../../domain/schedule/usecase/occurrences.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../../domain/schedule/usecase/series_edit.dart';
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

  /// 새 일정 · 나눈 시리즈의 id. 저장에 실패해 다시 저장해도 같은 일정이다.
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
      weekStart: prefs.weekStart,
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

  /// [id] 일정의 [day] 회차(원래 시작 날짜)를 읽어 채운다. 따로 고친 회차면 그 회차의 내용이다.
  /// [day] 가 없으면 첫 회차.
  Future<void> startEdit(String id, [DateTime? day]) async {
    emit(state.copyWith(status: EventEditorStatus.loading, isNew: false));
    final ScheduleEvent? event;
    Occurrence? occurrence;
    try {
      event = await _useCase.event(id);
      if (event != null) {
        occurrence = await _useCase.occurrence(id, day ?? event.content.start);
      }
    } on Object catch (e, s) {
      log('event failed', name: 'schedule', error: e, stackTrace: s);
      if (!isClosed) emit(state.copyWith(status: EventEditorStatus.failed));
      return;
    }
    if (isClosed) return;
    if (event == null || occurrence == null) {
      emit(state.copyWith(status: EventEditorStatus.gone));
      return;
    }
    final content = occurrence.repeats ? occurrence.content : event.content;
    emit(
      state.copyWith(
        status: EventEditorStatus.ready,
        opened: content,
        draft: content,
        openedRule: event.rule,
        series: event,
        occurrenceDay: occurrence.occurrenceDay,
        overridden: occurrence.repeats && occurrence.overridden,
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

  /// 반복을 고른다. null 은 안 함. 보이던 것을 다시 고르면 바꾼 것이 아니다.
  void setRule(Recurrence? rule) {
    if (state.ruleLocked || rule == state.rule) return;
    emit(state.copyWith(draftRule: rule, ruleEdited: rule != state.movedRule));
    unawaited(_readOverlaps());
  }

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
    if (state.ruleUnreadable) return;
    final d = state.draft;
    final end = state.endBeforeStart
        ? d.end
        : addWall(start, wallDifference(d.end, d.start));
    _edit(d.copyWith(start: start, end: end), timeChanged: true);
  }

  void setEnd(DateTime end) {
    if (state.ruleUnreadable) return;
    _edit(state.draft.copyWith(end: end), timeChanged: true);
  }

  /// 종일이면 날짜만 남긴다. 끄면 켜기 전의 시각을, 처음부터 종일이었으면 새 일정의 기본 시각을 쓴다.
  void setAllDay(bool allDay) {
    final d = state.draft;
    if (state.ruleUnreadable || allDay == d.allDay) return;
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
      overlaps = state.endBeforeStart || state.laterRuleChange
          ? const []
          : await _useCase.overlapping(
              state.normalizedDraft,
              exceptId: state.series?.id,
            );
    } on Object catch (e, s) {
      // 겹침은 안내일 뿐이다.
      log('overlapping failed', name: 'schedule', error: e, stackTrace: s);
      overlaps = const [];
    }
    if (isClosed || sequence != _overlapSequence) return;
    emit(state.copyWith(overlaps: overlaps));
  }

  /// 빈 제목은 [untitled] 로 저장한다. 반복 일정은 바꾼 칸만 [scope]([EventEditorState.scopes] 가운데
  /// 하나)에 쓰고, 확인받은 것([confirmed])과 다른 일이 벌어지면 쓰지 않는다. 알림이 있으면 저장한 뒤
  /// 알림 권한을 묻는다.
  Future<EventSaveOutcome> save({
    required String untitled,
    EditScope? scope,
    SaveConsequence? confirmed,
  }) async {
    if (state.saving ||
        state.status != EventEditorStatus.ready ||
        !state.canSave) {
      return const EventSaveOutcome.blocked();
    }
    emit(state.copyWith(saving: true));
    final content = state.content(untitled: untitled);
    EventSaveOutcome outcome;
    try {
      outcome = state.repeats
          ? await _saveOccurrence(content, scope, confirmed)
          : await _saveSingle(content);
      if (outcome is EventSaveChanged) await _refresh();
    } on Object catch (e, s) {
      log('save failed', name: 'schedule', error: e, stackTrace: s);
      outcome = const EventSaveOutcome.failed();
    }
    if (outcome is EventSaved) {
      // saving 을 풀지 않는다 — 화면이 닫히는 동안 또 눌러도 저장하지 않게.
      if (content.reminders.isNotEmpty) await _ensureNotification();
    } else if (!isClosed) {
      emit(state.copyWith(saving: false));
    }
    return outcome;
  }

  /// 알림 권한을 묻는다(세션에 한 번). 거부 · 실패해도 저장은 끝난 것이다 — 일정 화면의 띠가 알린다.
  Future<void> _ensureNotification() async {
    try {
      await _permissions.notification.ensure();
    } on Object catch (e, s) {
      log('permission failed', name: 'schedule', error: e, stackTrace: s);
    }
  }

  /// 새 일정 · 홑 일정. 고치는 사이 지워졌으면 저장하지 않는다 — 저장하면 되살아나므로.
  Future<EventSaveOutcome> _saveSingle(EventContent content) async {
    final now = _clock.now();
    final opened = state.series;
    final event = ScheduleEvent(
      id: opened?.id ?? _newId,
      content: content,
      rule: state.rule,
      createdAt: now,
      updatedAt: now,
    );
    final saved = EventSaveOutcome.saved((
      eventId: event.id,
      day: dayOf(state.normalizedDraft.start),
    ));
    if (opened == null) {
      await _useCase.saveEvent(event);
      return saved;
    }
    final current = await _useCase.event(opened.id);
    if (current == null || current.deletedAt != null) {
      return const EventSaveOutcome.gone();
    }
    // 그사이 반복이 되었다 — 홑 일정으로 덮지 않는다.
    if (current.rule != null || current.rawRule != null) {
      return const EventSaveOutcome.changed();
    }
    if (changedFields(state.opened, content).isNotEmpty || state.ruleChanged) {
      await _useCase.saveEvent(event.copyWith(createdAt: current.createdAt));
    }
    return saved;
  }

  Future<EventSaveOutcome> _saveOccurrence(
    EventContent content,
    EditScope? scope,
    SaveConsequence? confirmed,
  ) async {
    final id = state.series!.id;
    final day = state.occurrenceDay!;
    final changed = changedFields(state.opened, content);
    if (changed.isEmpty && !state.ruleChanged) {
      return EventSaveOutcome.saved((eventId: id, day: day));
    }
    if (scope == null) return const EventSaveOutcome.changed();
    final edit = OccurrenceEdit(
      eventId: id,
      occurrenceDay: day,
      opened: state.opened,
      edited: content,
      // 바꾸지 않았으면 같은 값 — 날짜에 맞춰 규칙을 옮기는 것은 시리즈 편집이 한다.
      openedRule: state.movedRule,
      editedRule: state.rule,
      scope: scope,
      newId: _newId,
    );
    final preview = await _useCase.previewEdit(edit);
    if (preview == null) return const EventSaveOutcome.gone();
    if (preview.scopeUnavailable) return const EventSaveOutcome.changed();
    // 시리즈의 시작부터 새 규칙을 세면 보이던 날짜와 다르다 — 실제 결과를 말하고 확인받는다.
    final rewrites = scope == EditScope.all && state.laterRuleChange;
    final outlook = rewrites ? await _useCase.previewSeries(edit) : null;
    if (rewrites && outlook == null) return const EventSaveOutcome.changed();
    final accepted = confirmed?.dropped ?? (overrides: 0, cancelled: 0);
    if (outlook != confirmed?.outlook ||
        !droppedWithin(preview.dropped, accepted)) {
      return EventSaveOutcome.needsConfirm((
        dropped: preview.dropped,
        outlook: outlook,
      ));
    }
    final r = await _useCase.editOccurrence(edit, confirmed: accepted);
    if (r == null) return const EventSaveOutcome.gone();
    final applied = r.applied;
    if (applied.scopeUnavailable) return const EventSaveOutcome.changed();
    if (applied.unconfirmed) {
      return EventSaveOutcome.needsConfirm((
        dropped: applied.dropped,
        outlook: outlook,
      ));
    }
    return EventSaveOutcome.saved(
      await _occurrenceAfter(edit, applied),
      undo: scope == EditScope.all && !rewrites || applied.isEmpty ? null : r,
    );
  }

  /// [edit] 를 쓴 뒤의 그 회차. 새 규칙에 그날이 없으면 가까운 회차.
  Future<SavedEvent> _occurrenceAfter(
    OccurrenceEdit edit,
    SeriesEditResult applied,
  ) async {
    final id = edit.scope == EditScope.following ? edit.newId : edit.eventId;
    if (edit.scope == EditScope.thisOne || applied.isEmpty) {
      return (eventId: id, day: edit.occurrenceDay);
    }
    final moved = dayNumber(edit.edited.start) - dayNumber(edit.opened.start);
    final day = dayFromNumber(dayNumber(edit.occurrenceDay) + moved);
    try {
      final near = await _useCase.nearestOccurrenceDay(id, day);
      return (eventId: id, day: near ?? day);
    } on Object catch (e, s) {
      // 저장은 됐다.
      log('saved day failed', name: 'schedule', error: e, stackTrace: s);
      return (eventId: id, day: day);
    }
  }

  /// 작성 화면에서 바꾼 칸만 홑 일정 [event] 의 지금 내용에 쓴 것.
  EventContent _rebase(ScheduleEvent event) {
    final r = planSeriesEdit(
      series: event,
      exceptions: const [],
      occurrenceDay: event.content.start,
      opened: state.opened,
      edited: state.draft,
      scope: EditScope.all,
      newId: _newId,
      now: _clock.now(),
    );
    return r.upsertEvents.firstOrNull?.content ?? event.content;
  }

  /// 그사이 달라진 일정을 다시 읽는다 — 다시 저장할 때의 범위가 지금 것에 맞게. 쓴 것은 남기되 이제
  /// 바꿀 수 없는 칸은 되돌린다.
  Future<void> _refresh() async {
    final id = state.series!.id;
    final event = await _useCase.event(id);
    final occurrence = await _useCase.occurrence(id, state.occurrenceDay!);
    if (isClosed || event == null || occurrence == null) return;
    final next = state.copyWith(
      series: event,
      occurrenceDay: occurrence.occurrenceDay,
      overridden: occurrence.repeats && occurrence.overridden,
      openedRule: event.rule,
    );
    if (!next.repeats) {
      // 홑 일정이 되었다 — 바꾼 칸만 지금 내용 위에 옮긴다.
      final content = _rebase(event);
      emit(next.copyWith(opened: event.content, draft: content));
      return;
    }
    emit(
      next.copyWith(
        ruleEdited: next.ruleEdited && !next.ruleLocked,
        draft: next.ruleUnreadable
            ? next.draft.copyWith(
                allDay: next.opened.allDay,
                start: next.opened.start,
                end: next.opened.end,
              )
            : next.draft,
      ),
    );
  }
}

/// 종일을 켜기 전의 시작 · 끝과, 종일로 바뀐 날짜.
class _TimedSpan {
  const _TimedSpan(this.start, this.end, this.startDay, this.endDay);

  final DateTime start;
  final DateTime end;
  final DateTime startDay;
  final DateTime endDay;
}

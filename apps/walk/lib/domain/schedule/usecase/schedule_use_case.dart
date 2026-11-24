import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/event_category.dart';
import '../entity/event_exception.dart';
import '../entity/occurrence.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';
import '../reminder/event_reminder_scheduler.dart';
import '../repository/schedule_preferences.dart';
import '../repository/schedule_repository.dart';
import 'occurrences.dart';
import 'reminder_plan.dart';
import 'schedule_search.dart';
import 'series_edit.dart';

/// 일정 화면 · 작성 화면이 쓰는 일. 저장소의 예외는 그대로 올린다.
///
/// 일정 · 분류를 쓰고 나면 [syncReminders] 를 시작하고 기다리지 않는다 — 맞추지 못해도 쓰기는 된 것이고
/// [remindersFailed] 가 알린다.
abstract interface class ScheduleUseCase {
  /// 일정 · 분류가 바뀔 때마다 알린다.
  Stream<void> get changes;

  /// [from, to) 날짜 범위와 겹치는 회차, 시작 순. 숨긴 분류는 뺀다. 최대 [maxExpandDays]일.
  Future<List<Occurrence>> occurrences(DateTime from, DateTime to);

  /// 휴지통 밖의 일정이 하나라도 있는지(숨긴 분류 포함). 첫 사용 안내가 쓴다.
  Future<bool> hasAnyEvent();

  /// 제목 · 메모 · 장소에 [query] 가 있는 일정, 일정마다 한 회차([searchOccurrences]). 숨긴 분류도
  /// 찾고 휴지통은 뺀다. 빈 검색어는 빈 결과.
  Future<List<Occurrence>> search(String query);

  Future<List<EventCategory>> categories();

  /// 휴지통 밖의 일정이 든 숨긴 분류의 수 — 저장했지만 [occurrences] 에 나오지 않는 일정이 있다는 표시다.
  Future<int> hiddenCategoriesInUse();
  Future<ScheduleEvent?> event(String id);

  /// [day] 를 원래 시작 날짜로 갖는 회차([occurrenceOn]). 숨긴 분류도 본다.
  /// 일정이 없거나 휴지통에 있거나 지운 회차면 null.
  Future<Occurrence?> occurrence(String eventId, DateTime day);

  /// 새 일정 · 홑 일정을 저장한다(있으면 덮어쓴다). 알림은 [normalizeReminders] 로 맞추고,
  /// 반복 일정의 시작이 규칙에 안 맞으면 맞는 첫 날로 옮긴다(끝도 같은 날수만큼). 저장된 규칙 ·
  /// 시작 날이 그대로면 옮기지 않는다.
  Future<void> saveEvent(ScheduleEvent e);

  /// [editOccurrence] 가 쓸 것 — 쓰지 않는다. 버릴 회차가 있으면 먼저 확인받는 데 쓴다.
  /// 일정이 없거나 휴지통에 있거나 그날 회차가 없으면 null. 회차는 있지만 그사이 바뀌어 고른 범위를
  /// 쓸 수 없으면 [SeriesEditResult.scopeUnavailable].
  Future<SeriesEditResult?> previewEdit(OccurrenceEdit edit);

  /// [previewEdit] 이 쓰고 난 시리즈("이후 모두"면 새 시리즈)의 모습 — 보던 날은 고친 값의 날. 쓸 것이
  /// 없거나 쓸 수 없으면 null.
  Future<SeriesOutlook?> previewSeries(OccurrenceEdit edit);

  /// [day] 에서 가까운 보이는 회차의 날([nearestSeriesDay]). 일정이 없거나 휴지통에 있으면 null.
  Future<DateTime?> nearestOccurrenceDay(String eventId, DateTime day);

  /// 반복 일정의 회차를 범위만큼 고친다([planSeriesEdit]). 바꾼 것이 없으면 쓰지 않는다.
  /// null 과 `applied.scopeUnavailable` 은 [previewEdit] 과 같다 — 쓰는 트랜잭션 안에서 본다.
  /// [confirmed] 보다 많이 버리면 쓰지 않는다([SeriesEditResult.unconfirmed]).
  Future<AppliedSeriesEdit?> editOccurrence(
    OccurrenceEdit edit, {
    DroppedCounts confirmed,
  });

  /// 일정의 회차를 범위만큼 지운다([planSeriesDelete]). 모두는 휴지통으로. null 과
  /// `applied.scopeUnavailable` 은 [previewEdit] 과 같다 — 쓰는 트랜잭션 안에서 본다.
  Future<AppliedSeriesEdit?> deleteOccurrence(
    String eventId,
    DateTime day,
    EditScope scope,
  );

  /// [editOccurrence] · [deleteOccurrence] 를 되돌리고 true. 그 행들이 그사이 바뀌었으면 되돌리지 않고
  /// false — 새 것을 덮지 않는다.
  Future<bool> undo(AppliedSeriesEdit edit);
  Future<void> trashEvent(String id);
  Future<void> restoreEvent(String id);

  /// 휴지통의 일정, 최근에 지운 것부터. 반복 일정은 시리즈 하나.
  Future<List<ScheduleEvent>> trashed();

  /// 휴지통의 일정을 완전히 지운다.
  Future<void> deletePermanently(String id);

  /// 휴지통에 든 지 30일이 지난 일정을 완전히 지운다. 지운 수. 앱 화면(메인 엔진)에서만 부른다.
  Future<int> purgeTrash();

  /// 분류를 만들거나 고친다.
  Future<void> saveCategory(EventCategory c);

  /// 분류를 지우고 그 일정은 기본 분류로 옮긴다. 기본 분류면 [StateError].
  Future<void> deleteCategory(String id);

  /// [c] 와 시간이 겹치는 회차 — 저장 전 안내(막지 않는다). 종일 일정은 겹침으로 치지 않는다.
  /// 숨긴 분류도 본다(보이지 않아도 그 시간은 차 있다). [exceptId] 일정은 뺀다.
  Future<List<Occurrence>> overlapping(EventContent c, {String? exceptId});

  /// 알림이 붙은 안 끝난 일정이 있는지. 알림 권한 안내가 쓴다.
  Future<bool> hasUpcomingReminders();

  /// 미리 알림 예약을 지금 일정 · 설정에 맞춘다. 맞추지 못하면 던진다([remindersFailed]).
  ///
  /// 읽기만 한다 — 헤드리스 엔진에서도 부른다. 도는 동안 부른 것들은 끝난 뒤 한 번만 더 돌고,
  /// 그 한 번은 일정을 새로 읽는다. 돌려준 것은 부른 때의 일정이 담긴 실행이 끝나면 끝난다.
  Future<void> syncReminders();

  /// 마지막 [syncReminders] 가 실패했는지.
  bool get remindersFailed;

  /// [remindersFailed] 가 바뀔 때마다 그 값.
  Stream<bool> get remindersFailedChanges;
}

/// getIt.reset 때 `remindersFailedChanges` 를 닫는다.
void disposeScheduleUseCase(ScheduleUseCase u) =>
    (u as DefaultScheduleUseCase).dispose();

@LazySingleton(as: ScheduleUseCase, dispose: disposeScheduleUseCase)
class DefaultScheduleUseCase implements ScheduleUseCase {
  DefaultScheduleUseCase(
    this._repository,
    this._clock,
    this._prefs,
    this._reminders,
  );

  final ScheduleRepository _repository;
  final Clock _clock;
  final SchedulePreferences _prefs;
  final EventReminderScheduler _reminders;

  void dispose() => unawaited(_failedChanges.close());

  @override
  Stream<void> get changes => _repository.changes;

  @override
  Future<List<Occurrence>> occurrences(DateTime from, DateTime to) async {
    final all = await _expand(from, to);
    final categories = {
      for (final c in await _repository.categories()) c.id: c,
    };
    return [
      for (final o in all)
        if (categories.of(o.content.categoryId).visible) o,
    ];
  }

  @override
  Future<List<Occurrence>> search(String query) async {
    if (query.trim().isEmpty) return const [];
    return searchOccurrences(
      await _repository.events(),
      await _repository.exceptions(),
      query,
      _clock.now(),
    );
  }

  @override
  Future<bool> hasAnyEvent() async => (await _repository.events()).isNotEmpty;

  @override
  Future<List<EventCategory>> categories() => _repository.categories();

  @override
  Future<int> hiddenCategoriesInUse() async {
    final categories = {
      for (final c in await _repository.categories()) c.id: c,
    };
    if (categories.values.every((c) => c.visible)) return 0;
    final exceptions = await _repository.exceptions();
    final used = {
      for (final e in await _repository.events()) ...[
        e.content.categoryId,
        for (final x in exceptions[e.id] ?? const <EventException>[])
          if (!x.cancelled) ?x.overrideContent?.categoryId,
      ],
    };
    return {
      for (final id in used)
        if (categories.of(id) case final c when !c.visible) c.id,
    }.length;
  }

  @override
  Future<ScheduleEvent?> event(String id) => _repository.event(id);

  @override
  Future<Occurrence?> occurrence(String eventId, DateTime day) async {
    final e = await _repository.event(eventId);
    if (e == null) return null;
    final exceptions = await _repository.exceptions();
    return occurrenceOn(e, exceptions[eventId] ?? const [], day);
  }

  @override
  Future<void> saveEvent(ScheduleEvent e) async {
    final start = e.content.start;
    final days = switch (e.rule) {
      final rule? when await _datesChanged(e) =>
        dayNumber(rule.normalizeStart(start)) - dayNumber(start),
      _ => 0,
    };
    await _repository.save(
      e.copyWith(
        content: shiftDays(
          e.content,
          days,
        ).copyWith(reminders: normalizeReminders(e.content.reminders)),
      ),
    );
    _resync();
  }

  /// 새 일정이거나 저장된 것과 규칙 · 시작 날이 다른지.
  Future<bool> _datesChanged(ScheduleEvent e) async {
    final stored = await _repository.event(e.id);
    return stored == null ||
        stored.rule != e.rule ||
        dayNumber(stored.content.start) != dayNumber(e.content.start);
  }

  @override
  Future<SeriesEditResult?> previewEdit(OccurrenceEdit edit) async {
    final series = await _repository.event(edit.eventId);
    if (series == null) return null;
    final exceptions = (await _repository.exceptions())[edit.eventId];
    return _planEdit(edit, series, exceptions ?? const []);
  }

  @override
  Future<SeriesOutlook?> previewSeries(OccurrenceEdit edit) async {
    final series = await _repository.event(edit.eventId);
    if (series == null) return null;
    final exceptions =
        (await _repository.exceptions())[edit.eventId] ?? const [];
    final r = _planEdit(edit, series, exceptions);
    final id = edit.scope == EditScope.following ? edit.newId : series.id;
    final event = r?.upsertEvents.where((e) => e.id == id).firstOrNull;
    if (r == null || event == null) return null;
    return seriesOutlook(
      r,
      event: event,
      exceptions: exceptions,
      viewedDay: edit.edited.start,
    );
  }

  @override
  Future<DateTime?> nearestOccurrenceDay(String eventId, DateTime day) async {
    final e = await _repository.event(eventId);
    if (e == null || e.deletedAt != null) return null;
    return nearestSeriesDay(
      e,
      (await _repository.exceptions())[eventId] ?? const [],
      day,
    );
  }

  @override
  Future<AppliedSeriesEdit?> editOccurrence(
    OccurrenceEdit edit, {
    DroppedCounts confirmed = (overrides: 0, cancelled: 0),
  }) => _editSeries(edit.eventId, (series, exceptions) {
    final r = _planEdit(edit, series, exceptions);
    if (r == null || droppedWithin(r.dropped, confirmed)) return r;
    return SeriesEditResult(
      droppedOverrides: r.droppedOverrides,
      droppedCancelled: r.droppedCancelled,
      unconfirmed: true,
    );
  });

  @override
  Future<AppliedSeriesEdit?> deleteOccurrence(
    String eventId,
    DateTime day,
    EditScope scope,
  ) => _editSeries(
    eventId,
    (series, exceptions) => _planOn(series, exceptions, day, scope, () {
      final now = _clock.now();
      if (scope == EditScope.all) {
        return SeriesEditResult(
          upsertEvents: [series.copyWith(deletedAt: now)],
        );
      }
      return planSeriesDelete(
        series: series,
        exceptions: exceptions,
        occurrenceDay: day,
        scope: scope,
        now: now,
      );
    }),
  );

  SeriesEditResult? _planEdit(
    OccurrenceEdit edit,
    ScheduleEvent series,
    List<EventException> exceptions,
  ) => _planOn(
    series,
    exceptions,
    edit.occurrenceDay,
    edit.scope,
    changed: changedFields(edit.opened, edit.edited),
    ruleChanged: edit.openedRule != edit.editedRule,
    () => planSeriesEdit(
      series: series,
      exceptions: exceptions,
      occurrenceDay: edit.occurrenceDay,
      opened: edit.opened,
      edited: edit.edited,
      openedRule: edit.openedRule,
      editedRule: edit.editedRule,
      scope: edit.scope,
      newId: edit.newId,
      now: _clock.now(),
    ),
  );

  /// 휴지통 밖의 [series] 에 원래 날짜가 [day] 인 회차가 있고(홑 일정도 날짜를 본다) [scope] 를 고를 수
  /// 있으면 [plan]. 회차가 없으면 null, 고를 수 없으면 [SeriesEditResult.scopeUnavailable].
  SeriesEditResult? _planOn(
    ScheduleEvent series,
    List<EventException> exceptions,
    DateTime day,
    EditScope scope,
    SeriesEditResult Function() plan, {
    Set<EventField> changed = const {},
    bool ruleChanged = false,
  }) {
    final o = occurrenceOn(series, exceptions, day);
    if (o == null || dayNumber(o.occurrenceDay) != dayNumber(day)) return null;
    final allowed = allowedScopes(
      series: series,
      occurrenceDay: day,
      isOverridden: o.overridden,
      changed: changed,
      ruleChanged: ruleChanged,
    );
    return allowed.contains(scope)
        ? plan()
        : const SeriesEditResult(scopeUnavailable: true);
  }

  Future<AppliedSeriesEdit?> _editSeries(
    String eventId,
    SeriesEditResult? Function(ScheduleEvent, List<EventException>) plan,
  ) async {
    AppliedSeriesEdit? edit;
    await _repository.editSeries(eventId, (series, exceptions) {
      final r = plan(series, exceptions);
      if (r != null) {
        edit = (
          applied: r,
          undo: undoSeriesEdit(r, series: series, exceptions: exceptions),
          before: series,
        );
      }
      return r;
    });
    if (edit case final e? when !e.applied.isEmpty) _resync();
    return edit;
  }

  @override
  Future<bool> undo(AppliedSeriesEdit edit) async {
    final undone = await _repository.undo(edit);
    if (undone) _resync();
    return undone;
  }

  @override
  Future<void> trashEvent(String id) async {
    await _repository.trash(id);
    _resync();
  }

  @override
  Future<void> restoreEvent(String id) async {
    await _repository.restore(id);
    _resync();
  }

  @override
  Future<List<ScheduleEvent>> trashed() async =>
      (await _repository.events(deleted: true))
        ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));

  @override
  Future<void> deletePermanently(String id) async {
    await _repository.deletePermanently(id);
    _resync();
  }

  @override
  Future<int> purgeTrash() => _repository.purgeTrash(_clock.now());

  @override
  Future<void> saveCategory(EventCategory c) async {
    await _repository.saveCategory(c);
    _resync();
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
    _resync();
  }

  /// 저장은 됐으니 맞추지 못해도 던지지 않는다 — 다음 [syncReminders] 가 다시 맞춘다.
  /// 쓰기는 이것을 기다리지 않는다.
  void _resync() => unawaited(
    syncReminders().onError<Object>(
      (e, s) => log(
        'sync reminders failed',
        name: 'schedule',
        error: e,
        stackTrace: s,
      ),
    ),
  );

  @override
  Future<List<Occurrence>> overlapping(
    EventContent c, {
    String? exceptId,
  }) async {
    if (c.allDay) return const [];
    final from = dayOf(c.start);
    final last = dayOf(c.end);
    final limit = DateTime(from.year, from.month, from.day + maxExpandDays);
    final to = DateTime(last.year, last.month, last.day + 1);
    return [
      for (final o in await _expand(from, to.isAfter(limit) ? limit : to))
        if (o.eventId != exceptId && _sameTime(c, o.content)) o,
    ];
  }

  @override
  Future<bool> hasUpcomingReminders() async => anyUpcomingReminder(
    events: await _repository.events(),
    exceptions: await _repository.exceptions(),
    now: _clock.now(),
  );

  bool _syncing = false;

  /// 도는 것이 끝난 뒤 한 번 더 돌 실행. 그사이 부른 것들이 함께 기다린다.
  Completer<void>? _nextSync;

  @override
  Future<void> syncReminders() {
    if (_syncing) return (_nextSync ??= Completer<void>()).future;
    final run = Completer<void>();
    unawaited(_syncInTurn(run));
    return run.future;
  }

  Future<void> _syncInTurn(Completer<void> first) async {
    _syncing = true;
    for (Completer<void>? run = first; run != null;) {
      try {
        await _syncOnce();
        _setRemindersFailed(false);
        run.complete();
      } on Object catch (e, s) {
        _setRemindersFailed(true);
        run.completeError(e, s);
      }
      run = _nextSync;
      _nextSync = null;
    }
    _syncing = false;
  }

  Future<void> _syncOnce() async {
    final events = await _repository.events();
    final exceptions = await _repository.exceptions();
    await _reminders.replaceAll(
      planReminders(
        events: events,
        exceptions: exceptions,
        now: _clock.now(),
        allDayMinuteOfDay: _prefs.allDayReminderMinuteOfDay,
      ),
    );
  }

  bool _remindersFailed = false;
  final _failedChanges = StreamController<bool>.broadcast();

  @override
  bool get remindersFailed => _remindersFailed;

  @override
  Stream<bool> get remindersFailedChanges => _failedChanges.stream;

  void _setRemindersFailed(bool failed) {
    if (failed == _remindersFailed) return;
    _remindersFailed = failed;
    if (!_failedChanges.isClosed) _failedChanges.add(failed);
  }

  Future<List<Occurrence>> _expand(DateTime from, DateTime to) async =>
      occurrencesIn(
        await _repository.events(),
        await _repository.exceptions(),
        from,
        to,
      );
}

/// 시각 있는 두 일정이 같은 시간을 쓰는지. 맞닿기만 한 것은 아니고, 시작 = 끝인 일정은 그 시각
/// 하나를 쓰는 것으로 본다.
bool _sameTime(EventContent a, EventContent b) {
  if (a.allDay || b.allDay) return false;
  if (a.start == b.start) return true;
  return a.start.isBefore(b.end) && b.start.isBefore(a.end);
}

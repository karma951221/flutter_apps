import 'package:freezed_annotation/freezed_annotation.dart';

import '../entity/event_exception.dart';
import '../entity/recurrence.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';
import 'occurrences.dart';

part 'series_edit.freezed.dart';

/// 반복 일정을 고치고 지우는 범위(스펙 §5.3).
enum EditScope { thisOne, following, all }

/// 회차 하나를 고치겠다는 말. [opened] 는 작성 화면이 연 값, [edited] 는 고친 값.
///
/// 날짜만 옮기면 규칙은 [planSeriesEdit] 이 다시 쓴다 — 작성 화면이 날짜에 맞춰 [editedRule] 을
/// 바꾸면 "반복을 바꾼 것"이 된다.
@freezed
class OccurrenceEdit with _$OccurrenceEdit {
  @override
  final String eventId;
  @override
  final DateTime occurrenceDay;
  @override
  final EventContent opened;
  @override
  final EventContent edited;
  @override
  final Recurrence? openedRule;
  @override
  final Recurrence? editedRule;
  @override
  final EditScope scope;

  /// "이후 모두"가 만드는 새 시리즈의 id.
  @override
  final String newId;

  const OccurrenceEdit({
    required this.eventId,
    required this.occurrenceDay,
    required this.opened,
    required this.edited,
    this.openedRule,
    this.editedRule,
    required this.scope,
    required this.newId,
  });
}

/// 쓴 것([applied])과 그것을 되돌리는 쓰기([undo]), 쓰기 전의 시리즈([before]).
typedef AppliedSeriesEdit = ({
  SeriesEditResult applied,
  SeriesEditResult undo,
  ScheduleEvent before,
});

/// 사라지는 따로 고친 회차 · 지운 회차의 수.
typedef DroppedCounts = ({int overrides, int cancelled});

/// 시리즈를 고친 결과 — 저장소가 한 번에 쓴다. 빼는 것이 먼저고 넣는 것이 나중이다.
///
/// [droppedOverrides] · [droppedCancelled]: 사라지는 따로 고친 회차 · 지운 회차의 수. 0 보다 크면
/// 쓰기 전에 확인받는다.
@freezed
class SeriesEditResult with _$SeriesEditResult {
  @override
  final List<ScheduleEvent> upsertEvents;
  @override
  final List<EventException> upsertExceptions;
  @override
  final List<(String, DateTime)> removeExceptions;

  /// 예외까지 치울 일정(휴지통에 남기지 않는다) — 나눈 것을 되돌릴 때의 새 시리즈, 나누고 나면 보이는
  /// 회차가 없는 원래 시리즈.
  @override
  final List<String> removeEvents;
  @override
  final int droppedOverrides;
  @override
  final int droppedCancelled;

  /// 고른 범위를 이제 쓸 수 없다([allowedScopes]) — 그사이 회차가 따로 고쳐졌거나 첫 회차가 됐거나
  /// 규칙을 읽을 수 없게 됐다. 빈 결과이고 쓴 것이 없다. 다시 열어 범위를 고르게 한다.
  @override
  final bool scopeUnavailable;

  /// 확인받은 것보다 많이 버린다 — [droppedOverrides] · [droppedCancelled] 만 있는 빈 결과이고 쓴 것이
  /// 없다. 다시 확인받는다.
  @override
  final bool unconfirmed;

  const SeriesEditResult({
    this.upsertEvents = const [],
    this.upsertExceptions = const [],
    this.removeExceptions = const [],
    this.removeEvents = const [],
    this.droppedOverrides = 0,
    this.droppedCancelled = 0,
    this.scopeUnavailable = false,
    this.unconfirmed = false,
  });

  DroppedCounts get dropped =>
      (overrides: droppedOverrides, cancelled: droppedCancelled);

  bool get isEmpty =>
      upsertEvents.isEmpty &&
      upsertExceptions.isEmpty &&
      removeExceptions.isEmpty &&
      removeEvents.isEmpty;
}

/// 고치고 난 시리즈의 모습 — 보이는 첫 날, 규칙(과 그 시작), 보던 날의 회차가 남는지.
typedef SeriesOutlook = ({
  DateTime firstDay,
  Recurrence? rule,
  DateTime ruleStart,
  DateTime viewedDay,
  bool viewedStays,
});

/// [r] 을 쓰고 난 [event]([r] 이 넣는 것)의 모습. [exceptions] 는 쓰기 전의 것.
SeriesOutlook seriesOutlook(
  SeriesEditResult r, {
  required ScheduleEvent event,
  required List<EventException> exceptions,
  required DateTime viewedDay,
}) {
  final removed = {
    for (final (id, day) in r.removeExceptions) (id, dayNumber(day)),
  };
  final after = [
    for (final x in exceptions)
      if (!removed.contains((x.eventId, dayNumber(x.occurrenceDay)))) x,
    ...r.upsertExceptions,
  ];
  final day = dayOf(viewedDay);
  return (
    firstDay: nearestSeriesDay(event, after, event.content.start),
    rule: event.rule,
    ruleStart: event.content.start,
    viewedDay: day,
    viewedStays: nearestSeriesDay(event, after, day) == day,
  );
}

/// [dropped] 가 [confirmed] 안에 드는지.
bool droppedWithin(DroppedCounts dropped, DroppedCounts confirmed) =>
    dropped.overrides <= confirmed.overrides &&
    dropped.cancelled <= confirmed.cancelled;

const _timeFields = {EventField.allDay, EventField.start, EventField.end};

/// 고르게 할 범위. 지울 때는 [changed] 를 비우고 부른다.
///
/// 따로 고친 회차에서 반복만 바꾼 것도 [EditScope.thisOne] 이지만 그 범위는 규칙을 쓰지 않는다 —
/// 작성 화면은 따로 고친 회차에서 반복 칸을 잠근다.
Set<EditScope> allowedScopes({
  required ScheduleEvent series,
  required DateTime occurrenceDay,
  required bool isOverridden,
  required Set<EventField> changed,
  required bool ruleChanged,
}) {
  final timing = ruleChanged || changed.any(_timeFields.contains);
  if (series.rule == null) {
    // 읽을 수 없는 규칙은 날짜 · 시각 · 반복을 고칠 수 없다.
    final unreadable = series.rawRule != null;
    return unreadable && timing ? const {} : const {EditScope.all};
  }
  if (isOverridden && timing) return const {EditScope.thisOne};
  return {
    if (!ruleChanged) EditScope.thisOne,
    if (dayNumber(occurrenceDay) != dayNumber(series.content.start))
      EditScope.following,
    EditScope.all,
  };
}

/// [series] 의 [occurrenceDay] 회차를 [opened] 에서 [edited] 로(규칙은 [openedRule] 에서
/// [editedRule] 로) 고친다. 바꾼 칸만 쓴다. 바꾼 것이 없으면 빈 결과.
///
/// 고를 수 없는 범위([allowedScopes])이거나 그날 회차가 없으면 [ArgumentError].
SeriesEditResult planSeriesEdit({
  required ScheduleEvent series,
  required List<EventException> exceptions,
  required DateTime occurrenceDay,
  required EventContent opened,
  required EventContent edited,
  Recurrence? openedRule,
  Recurrence? editedRule,
  required EditScope scope,
  required String newId,
  required DateTime now,
}) {
  final target = _Target(series, exceptions, occurrenceDay, now);
  final from = _tidy(opened);
  final to = _tidy(edited);
  final changed = changedFields(from, to);
  final ruleChanged = openedRule != editedRule;
  target.require(scope, changed: changed, ruleChanged: ruleChanged);
  if (changed.isEmpty && !ruleChanged) return const SeriesEditResult();
  return _Edit(
    target,
    opened: from,
    edited: to,
    changed: changed,
    ruleChanged: ruleChanged,
    editedRule: editedRule,
    newId: newId,
  ).plan(scope);
}

/// [series] 의 [occurrenceDay] 회차(부터)를 지운다. 보이는 회차가 남지 않으면 시리즈를 지우기 전
/// 그대로(규칙 · 예외까지) 휴지통에 넣는다 — 되살리면 지우기 전이 된다. 모두는 휴지통으로 따로 —
/// [ArgumentError].
SeriesEditResult planSeriesDelete({
  required ScheduleEvent series,
  required List<EventException> exceptions,
  required DateTime occurrenceDay,
  required EditScope scope,
  required DateTime now,
}) {
  final target = _Target(series, exceptions, occurrenceDay, now)
    ..require(scope, changed: const {}, ruleChanged: false);
  switch (scope) {
    case EditScope.thisOne when !target.othersVisible:
    case EditScope.following when !target.frontVisible:
      return SeriesEditResult(upsertEvents: [target.trashed]);
    case EditScope.thisOne:
      return SeriesEditResult(upsertExceptions: [target.cancelled]);
    case EditScope.following:
      return SeriesEditResult(
        upsertEvents: [target.ended],
        removeExceptions: [
          for (final (_, x) in target.rowsFromDay) (x.eventId, x.occurrenceDay),
        ],
      );
    case EditScope.all:
      throw ArgumentError.value(scope, 'scope', '시리즈는 휴지통으로');
  }
}

/// [r] 을 쓰기 전([series] · [exceptions])으로 되돌리는 쓰기.
SeriesEditResult undoSeriesEdit(
  SeriesEditResult r, {
  required ScheduleEvent series,
  required List<EventException> exceptions,
}) {
  final removed = r.removeEvents.contains(series.id);
  final keys = {
    ...r.removeExceptions,
    for (final x in r.upsertExceptions) (x.eventId, x.occurrenceDay),
    if (removed)
      for (final x in exceptions)
        if (x.eventId == series.id) (x.eventId, x.occurrenceDay),
  };
  final before = [
    for (final x in exceptions)
      if (keys.remove((x.eventId, x.occurrenceDay))) x,
  ];
  return SeriesEditResult(
    upsertEvents: [
      if (removed || r.upsertEvents.any((e) => e.id == series.id)) series,
    ],
    upsertExceptions: before,
    removeExceptions: keys.toList(),
    removeEvents: [
      for (final e in r.upsertEvents)
        if (e.id != series.id) e.id,
    ],
  );
}

/// [edit] 를 쓴 뒤로 그 행들이 그대로여서 되돌려도 새 것을 덮지 않는지. [events] · [exceptions] 는 지금
/// 저장된 것(휴지통 포함, 다른 일정 것이 섞여도 된다).
///
/// `updatedAt` 은 분까지만 저장해 같은 분에 고친 것을 모른다 — 행 전체를 견준다. 이 일정만 고친 것은
/// 시리즈 행을 쓰지 않지만 그것도 그대로여야 한다(날짜가 옮겨졌으면 그날의 회차가 아니다).
bool canUndoSeriesEdit(
  AppliedSeriesEdit edit, {
  required Iterable<ScheduleEvent> events,
  required Iterable<EventException> exceptions,
}) {
  final (:applied, :undo, :before) = edit;
  final stored = {for (final e in events) e.id: _storedEvent(e)};
  final rows = {
    for (final x in exceptions)
      (x.eventId, dayNumber(x.occurrenceDay)): _storedException(x),
  };
  final written = {for (final e in applied.upsertEvents) e.id: e};
  final writtenRows = {
    for (final x in applied.upsertExceptions)
      (x.eventId, dayNumber(x.occurrenceDay)): x,
  };
  final expected = {
    if (!applied.removeEvents.contains(before.id)) before.id: before,
    ...written,
  };
  return {before.id, ...written.keys}.every(
        (id) =>
            stored[id] ==
            switch (expected[id]) {
              null => null,
              final e => _storedEvent(e),
            },
      ) &&
      writtenRows.entries.every(
        (row) => rows[row.key] == _storedException(row.value),
      ) &&
      applied.removeExceptions.every((key) {
        final row = (key.$1, dayNumber(key.$2));
        return writtenRows.containsKey(row) || !rows.containsKey(row);
      }) &&
      // 되돌리며 예외까지 치울 일정에 생긴 예외.
      rows.keys.every(
        (row) =>
            !undo.removeEvents.contains(row.$1) || writtenRows.containsKey(row),
      );
}

ScheduleEvent _storedEvent(ScheduleEvent e) => e.copyWith(
  createdAt: _toMinute(e.createdAt),
  updatedAt: _toMinute(e.updatedAt),
  deletedAt: switch (e.deletedAt) {
    null => null,
    final t => _toMinute(t),
  },
);

EventException _storedException(EventException x) =>
    x.copyWith(updatedAt: _toMinute(x.updatedAt));

/// 저장되는 만큼 — 벽시계 글은 분까지다.
DateTime _toMinute(DateTime t) =>
    DateTime(t.year, t.month, t.day, t.hour, t.minute);

/// 회차를 [oldDay] 에서 [newDay] 로 옮긴 시리즈의 규칙(스펙 §5.3 날짜 옮김 표). 매년, 그리고 날을
/// 적지 않은 매주 · 매월은 시작을 따르므로 그대로다.
Recurrence shiftRule(
  Recurrence r, {
  required DateTime oldDay,
  required DateTime newDay,
}) {
  final days = dayNumber(newDay) - dayNumber(oldDay);
  if (days == 0) return r;
  final until = r.until;
  final moved = until == null
      ? r
      : r.copyWith(until: dayFromNumber(dayNumber(until) + days));
  return switch (r.freq) {
    RecurFreq.daily || RecurFreq.yearly => moved,
    RecurFreq.weekly => moved.copyWith(
      weekdays: {for (final w in r.weekdays) _shiftWeekday(w, days)},
      // 격주 이상은 주의 시작도 옮겨야 쉬는 주까지 그대로 밀린다.
      weekStart: r.interval == 1
          ? r.weekStart
          : _shiftWeekday(r.weekStart, days),
    ),
    RecurFreq.monthly => moved.copyWith(
      monthly: switch (r.monthly) {
        null => null,
        final by => _shiftMonthly(by, newDay),
      },
    ),
  };
}

int _shiftWeekday(int weekday, int days) =>
    (weekday - 1 + days) % DateTime.daysPerWeek + 1;

MonthlyBy _shiftMonthly(MonthlyBy by, DateTime day) {
  final lastDay = DateTime.utc(day.year, day.month + 1, 0).day;
  final lastWeek = day.day + DateTime.daysPerWeek > lastDay;
  switch (by) {
    case MonthlyByLastDay() when day.day == lastDay:
      return by;
    case MonthlyByNthWeekday(nth: -1) when lastWeek:
      return MonthlyBy.nthWeekday(-1, day.weekday);
    case MonthlyByNthWeekday(:final nth) when nth != -1:
      final week = (day.day - 1) ~/ DateTime.daysPerWeek + 1;
      return MonthlyBy.nthWeekday(week > 4 ? -1 : week, day.weekday);
    case MonthlyByDay() || MonthlyByLastDay() || MonthlyByNthWeekday():
      return MonthlyBy.day(day.day);
  }
}

EventContent _tidy(EventContent c) =>
    c.copyWith(reminders: normalizeReminders(c.reminders));

/// 시리즈와 고른 회차.
class _Target {
  _Target(
    this.series,
    List<EventException> all,
    DateTime occurrenceDay,
    this.now,
  ) : day = dayNumber(occurrenceDay),
      start = dayNumber(series.content.start),
      exceptions = [
        for (final x in all)
          if (x.eventId == series.id) (dayNumber(x.occurrenceDay), x),
      ]..sort((a, b) => a.$1.compareTo(b.$1));

  final ScheduleEvent series;
  final DateTime now;

  /// 회차의 날 · 시리즈가 시작하는 날([dayNumber]).
  final int day;
  final int start;

  /// 이 시리즈의 예외, 날짜 순.
  final List<(int, EventException)> exceptions;

  /// 고른 회차부터의 예외.
  Iterable<(int, EventException)> get rowsFromDay =>
      exceptions.where((row) => row.$1 >= day);

  EventException? get row =>
      exceptions.where((row) => row.$1 == day).firstOrNull?.$2;

  /// 시리즈가 만드는 [day] 회차의 내용.
  EventContent get generated => shiftDays(series.content, day - start);

  /// [day] 앞의 회차 수(지운 것도).
  int get before => seriesDays(series, start, day).length;

  void require(
    EditScope scope, {
    required Set<EventField> changed,
    required bool ruleChanged,
  }) {
    final x = row;
    if (!isSeriesDay(series, day) || x != null && x.cancelled) {
      throw ArgumentError.value(dayFromNumber(day), 'occurrenceDay', '회차 없음');
    }
    final allowed = allowedScopes(
      series: series,
      occurrenceDay: dayFromNumber(day),
      isOverridden: x?.overrideContent != null,
      changed: changed,
      ruleChanged: ruleChanged,
    );
    if (!allowed.contains(scope)) {
      throw ArgumentError.value(scope, 'scope', '고를 수 없는 범위');
    }
  }

  /// 지운 회차의 날.
  late final cancelledDays = {
    for (final (day, x) in exceptions)
      if (x.cancelled) day,
  };

  /// [day] 앞에 보이는 회차가 있는지.
  bool get frontVisible => _hasVisible(series, cancelledDays, before: day);

  /// [day] 말고 보이는 회차가 있는지.
  bool get othersVisible => _hasVisible(series, {...cancelledDays, day});

  /// 휴지통에 넣은 시리즈.
  ScheduleEvent get trashed => series.copyWith(deletedAt: now);

  EventException get cancelled => EventException(
    eventId: series.id,
    occurrenceDay: dayFromNumber(day),
    cancelled: true,
    updatedAt: now,
  );

  /// [day] 앞에서 끝난 시리즈.
  ScheduleEvent get ended {
    final rule = series.rule!;
    return series.copyWith(
      rule: rule.count == null
          ? rule.copyWith(until: dayFromNumber(day - 1))
          : rule.copyWith(count: before),
      updatedAt: now,
    );
  }
}

/// [e] 에 [cancelled] 가 아닌 회차가 [before] 앞에 있는지.
bool _hasVisible(ScheduleEvent e, Set<int> cancelled, {int? before}) =>
    seriesDays(
      e,
      dayNumber(e.content.start),
      before ?? endOfWallClock,
    ).any((d) => !cancelled.contains(d));

class _Edit {
  _Edit(
    this.target, {
    required this.opened,
    required this.edited,
    required this.changed,
    required this.ruleChanged,
    required this.editedRule,
    required this.newId,
  });

  final _Target target;
  final EventContent opened;
  final EventContent edited;
  final Set<EventField> changed;
  final bool ruleChanged;
  final Recurrence? editedRule;
  final String newId;

  ScheduleEvent get series => target.series;

  /// 날짜 · 시각 · 종일 · 반복을 바꿨는지. 그러면 따로 고친 회차에서 열지 않았다([_Target.require]).
  late final timing = ruleChanged || changed.any(_timeFields.contains);

  /// 움직인 날수.
  late final days = dayNumber(edited.start) - dayNumber(opened.start);

  SeriesEditResult plan(EditScope scope) => switch (scope) {
    EditScope.thisOne => _thisOne(),
    EditScope.following => _following(),
    EditScope.all => _all(),
  };

  SeriesEditResult _thisOne() => _putOverride(series, edited);

  SeriesEditResult _all() {
    final ScheduleEvent event;
    final SeriesEditResult moved;
    if (timing) {
      final rule = _rule();
      event = series.copyWith(
        content: _timed(_fields(series.content), _seriesStart(rule)),
        rule: rule,
        updatedAt: target.now,
      );
      moved = _moveExceptions(target.exceptions, to: event);
    } else {
      event = series.copyWith(
        content: _fields(series.content),
        updatedAt: target.now,
      );
      final own = target.row?.overrideContent;
      moved = own == null
          ? const SeriesEditResult()
          : _putOverride(event, _fields(own));
    }
    return moved.copyWith(upsertEvents: [event]);
  }

  SeriesEditResult _following() {
    final rule = _followingRule();
    final content = _fields(target.generated);
    final event = ScheduleEvent(
      id: newId,
      content: timing
          ? _timed(content, _fit(rule, target.day + days))
          : content,
      rule: rule,
      createdAt: target.now,
      updatedAt: target.now,
    );
    final moved = _moveExceptions(target.rowsFromDay, to: event);
    if (target.frontVisible) {
      return moved.copyWith(upsertEvents: [target.ended, event]);
    }
    // 앞에 보이는 것이 없으면 원래 시리즈를 치운다. 지운 것이 아니라 휴지통에 남기지 않는다 —
    // 되살리면 새 시리즈와 겹친다.
    return moved.copyWith(
      upsertEvents: [event],
      removeEvents: [series.id],
      removeExceptions: const [],
    );
  }

  /// [event] 시리즈의 고른 회차를 [content] 로 따로 둔다. 시리즈가 만든 것과 같으면 따로 두지 않는다.
  SeriesEditResult _putOverride(ScheduleEvent event, EventContent content) {
    final row = target.row;
    final start = dayNumber(event.content.start);
    final generated = shiftDays(event.content, target.day - start);
    if (_same(content, generated)) {
      return SeriesEditResult(
        removeExceptions: [if (row != null) (row.eventId, row.occurrenceDay)],
      );
    }
    return SeriesEditResult(
      upsertExceptions: [
        EventException(
          eventId: event.id,
          occurrenceDay: dayFromNumber(target.day),
          cancelled: false,
          overrideContent: content,
          updatedAt: target.now,
        ),
      ],
    );
  }

  /// [rows] 를 새 시리즈 [to] 의 회차로 옮긴다. 옮길 곳이 없는 것은 빼고 센다. 옮기면 [to] 에
  /// 보이는 회차가 없을 때는 지운 회차를 모두 빼고 센다 — 고친 것이 통째로 사라지지 않게.
  ///
  /// 고른 회차 + 움직인 날수는 지운 날이 덮지 않는다 — 고른 회차는 지운 회차가 아니고 모두 같은
  /// 날수만큼 옮긴다. 그러나 새 규칙에 안 맞아 [_fit] 이 시작을 더 미루면 지운 날에 닿을 수 있다.
  /// 고른 회차가 그 시작이 되는 때([_startsAtChosen])는 시작 날의 지운 표시를 빼고 센다.
  SeriesEditResult _moveExceptions(
    Iterable<(int, EventException)> rows, {
    required ScheduleEvent to,
  }) {
    final movedCancelled = {
      for (final (day, x) in rows)
        if (x.cancelled && isSeriesDay(series, day)) day + days,
    };
    final start = dayNumber(to.content.start);
    if (_startsAtChosen(to)) movedCancelled.remove(start);
    final keepCancelled = _hasVisible(to, movedCancelled);
    final upserts = <EventException>[];
    final removes = <(String, DateTime)>[];
    var overrides = 0;
    var cancelled = 0;
    for (final (day, x) in rows) {
      EventException? kept;
      if (!isSeriesDay(series, day)) {
        // 어느 회차도 아니던 예외(복원 자료)는 새 시리즈에서 되살아나지 않게 치운다.
      } else if (x.cancelled) {
        final moved = day + days;
        if (keepCancelled &&
            movedCancelled.contains(moved) &&
            isSeriesDay(to, moved)) {
          kept = x.copyWith(
            eventId: to.id,
            occurrenceDay: dayFromNumber(moved),
            updatedAt: target.now,
          );
        } else {
          cancelled++;
        }
      } else if (x.overrideContent case final own?) {
        if (timing) {
          overrides++;
        } else {
          kept = day == target.day
              ? _putOverride(to, _fields(own)).upsertExceptions.firstOrNull
              : x.copyWith(eventId: to.id, updatedAt: target.now);
        }
      }
      final key = (x.eventId, x.occurrenceDay);
      if (kept != null && (kept.eventId, kept.occurrenceDay) == key) continue;
      removes.add(key);
      if (kept != null) upserts.add(kept);
    }
    final written = {for (final x in upserts) (x.eventId, x.occurrenceDay)};
    return SeriesEditResult(
      upsertExceptions: upserts,
      removeExceptions: removes.where((k) => !written.contains(k)).toList(),
      droppedOverrides: overrides,
      droppedCancelled: cancelled,
    );
  }

  /// 고른 회차가 시리즈 [to] 의 첫 회차가 되는지 — 이후 모두이거나 첫 회차에서 연 모두.
  bool _startsAtChosen(ScheduleEvent to) =>
      to.id != series.id || target.day == target.start;

  Recurrence? _rule() => switch (series.rule) {
    _ when ruleChanged => editedRule,
    null => null,
    final rule => shiftRule(rule, oldDay: opened.start, newDay: edited.start),
  };

  /// 나눈 뒤의 규칙. 횟수를 따로 바꾸지 않았으면 남은 횟수다.
  Recurrence? _followingRule() {
    final rule = _rule();
    final total = series.rule?.count;
    return rule == null || total == null || rule.count != total
        ? rule
        : rule.copyWith(count: total - target.before);
  }

  /// [day] 와 같거나 뒤에서 [rule] 에 맞는 첫 날.
  int _fit(Recurrence? rule, int day) =>
      rule == null ? day : dayNumber(rule.normalizeStart(dayFromNumber(day)));

  /// "모두"의 새 시작 날.
  int _seriesStart(Recurrence? rule) {
    if (rule == null) {
      // 지운 첫 회차는 살리지 않는다 — 고른 회차까지는 남은 회차가 있다.
      return seriesDays(
            series,
            target.start,
            target.day + 1,
          ).firstWhere((d) => !target.cancelledDays.contains(d)) +
          days;
    }
    if (ruleChanged) return _fit(rule, target.start + days);
    // 시각만 바꾸면 규칙에 안 맞는 시작(복원 자료)이어도 날짜는 그대로다.
    return days == 0 ? target.start : _movedStart(rule);
  }

  /// 날짜를 옮긴 [rule] 의 시작 — (옛 시작 + 움직인 날수)가 든 달 · 주에서 맞는 날(매년은 옮긴 날과의
  /// 햇수를 지킨 날). 간격의 주기는 옮긴 회차의 새 날을 따르므로 그 달이 쉬는 때면 다음 주기다.
  /// 날짜가 달라져 앞 회차가 늘었으면 옮긴 회차가 `COUNT` 안에 남게 늦춘다.
  int _movedStart(Recurrence rule) {
    final moved = target.day + days;
    final shifted = target.start + days;
    final from = dayFromNumber(shifted);
    final to = dayFromNumber(moved);
    final lower = switch (rule.freq) {
      RecurFreq.daily || RecurFreq.weekly => shifted,
      RecurFreq.monthly => dayNumber(DateTime.utc(from.year, from.month)),
      RecurFreq.yearly => dayNumber(
        DateTime.utc(
          to.year -
              dayFromNumber(target.day).year +
              dayFromNumber(target.start).year,
          to.month,
          to.day,
        ),
      ),
    };
    final upTo = cycleDays(rule, moved, lower, moved).toList();
    // 시작이 규칙에 안 맞던 시리즈(복원 자료)의 첫 회차를 옮겼다.
    if (upTo.isEmpty) return _fit(rule, shifted);
    final count = rule.count;
    return count != null && upTo.length > count
        ? upTo[upTo.length - 1 - target.before]
        : upTo.first;
  }

  /// [base] 에 바꾼 내용 칸만 쓴 것. 날짜 · 시각은 [base] 의 것.
  EventContent _fields(EventContent base) {
    final place = changed.contains(EventField.place) ? edited : base;
    return _tidy(
      base.copyWith(
        categoryId: changed.contains(EventField.category)
            ? edited.categoryId
            : base.categoryId,
        title: changed.contains(EventField.title) ? edited.title : base.title,
        note: changed.contains(EventField.note) ? edited.note : base.note,
        place: place.place,
        lat: place.lat,
        lng: place.lng,
        reminders: changed.contains(EventField.reminders)
            ? edited.reminders
            : base.reminders,
      ),
    );
  }

  /// [base] 를 [startDay] 에 놓고 바꾼 시각 · 길이 · 종일만 쓴 것.
  EventContent _timed(EventContent base, int startDay) {
    final time = _clock(opened.start) == _clock(edited.start) ? base : edited;
    final length = _endOf(opened) == _endOf(edited) ? base : edited;
    final allDay = opened.allDay == edited.allDay ? base.allDay : edited.allDay;
    DateTime at(int day, DateTime time) {
      final d = dayFromNumber(day);
      return allDay
          ? d
          : DateTime(d.year, d.month, d.day, time.hour, time.minute);
    }

    final start = at(startDay, time.start);
    final end = at(startDay + _endOf(length).$1, length.end);
    return base.copyWith(
      allDay: allDay,
      start: start,
      end: end.isBefore(start) ? start : end,
    );
  }
}

(int, int) _clock(DateTime t) => (t.hour, t.minute);

/// 시작 날에서 끝 날까지의 날수와 끝 시각.
(int, int, int) _endOf(EventContent c) =>
    (dayNumber(c.end) - dayNumber(c.start), c.end.hour, c.end.minute);

bool _same(EventContent a, EventContent b) =>
    changedFields(a, _tidy(b)).isEmpty;

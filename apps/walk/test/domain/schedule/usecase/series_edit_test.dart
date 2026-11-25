import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/domain/schedule/usecase/occurrences.dart';
import 'package:walk/domain/schedule/usecase/series_edit.dart';

const _mon = DateTime.monday;
const _tue = DateTime.tuesday;
const _wed = DateTime.wednesday;
const _thu = DateTime.thursday;
const _fri = DateTime.friday;
const _sat = DateTime.saturday;
const _sun = DateTime.sunday;

const _daily = Recurrence(freq: RecurFreq.daily);
const _weeklyTue = Recurrence(freq: RecurFreq.weekly, weekdays: {_tue});
const _yearly = Recurrence(freq: RecurFreq.yearly);

Recurrence _monthly(MonthlyBy? by, {int interval = 1, int? count}) =>
    Recurrence(
      freq: RecurFreq.monthly,
      monthly: by,
      interval: interval,
      count: count,
    );

final _now = DateTime(2026, 12, 1, 9);

DateTime _d(int month, int day, [int year = 2026]) =>
    DateTime(year, month, day);

/// 그날 10:00–11:00.
EventContent _content(
  DateTime day, {
  String title = '회의',
  String place = '회사',
}) => EventContent(
  categoryId: 'c',
  title: title,
  note: '메모',
  place: place,
  lat: 37.5,
  lng: 127,
  allDay: false,
  start: DateTime(day.year, day.month, day.day, 10),
  end: DateTime(day.year, day.month, day.day, 11),
  reminders: const [10],
);

ScheduleEvent _series(Recurrence? rule, DateTime day, {String? rawRule}) =>
    ScheduleEvent(
      id: 'e',
      content: _content(day),
      rule: rule,
      rawRule: rawRule,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

EventException _cancel(DateTime day) => EventException(
  eventId: 'e',
  occurrenceDay: day,
  cancelled: true,
  updatedAt: DateTime(2026),
);

EventException _override(DateTime day, EventContent c) => EventException(
  eventId: 'e',
  occurrenceDay: day,
  cancelled: false,
  overrideContent: c,
  updatedAt: DateTime(2026),
);

/// 일정 · 예외 한 벌. [apply] 는 저장소가 하는 일(빼고 나서 넣는다).
class _State {
  _State(
    Iterable<ScheduleEvent> events, [
    Iterable<EventException> exceptions = const [],
  ]) {
    for (final e in events) {
      this.events[e.id] = e;
    }
    for (final x in exceptions) {
      this.exceptions[(x.eventId, x.occurrenceDay)] = x;
    }
  }

  final events = <String, ScheduleEvent>{};
  final exceptions = <(String, DateTime), EventException>{};

  _State apply(SeriesEditResult r) {
    final next = _State(events.values, exceptions.values);
    r.removeExceptions.forEach(next.exceptions.remove);
    for (final id in r.removeEvents) {
      next.events.remove(id);
      next.exceptions.removeWhere((k, _) => k.$1 == id);
    }
    for (final e in r.upsertEvents) {
      next.events[e.id] = e;
    }
    for (final x in r.upsertExceptions) {
      next.exceptions[(x.eventId, x.occurrenceDay)] = x;
    }
    return next;
  }

  List<EventException> get rows => exceptions.values.toList();

  List<Occurrence> expand(DateTime from, int days) => occurrencesIn(
    events.values,
    {
      for (final e in events.values)
        e.id: [
          for (final x in rows)
            if (x.eventId == e.id) x,
        ],
    },
    from,
    DateTime(from.year, from.month, from.day + days),
  );

  /// [from] 부터 [days] 일 안의 회차가 실제로 열리는 날.
  List<DateTime> days(DateTime from, [int days = 60]) => [
    for (final o in expand(from, days)) dayOf(o.content.start),
  ];

  /// 어느 회차도 가리키지 않는 예외.
  List<EventException> get orphans => [
    for (final x in rows)
      if (events[x.eventId] case final e
          when e == null || !isSeriesDay(e, dayNumber(x.occurrenceDay)))
        x,
  ];
}

/// [s] 의 [day] 회차를 [edit] 로 고친 계획.
SeriesEditResult _edit(
  ScheduleEvent s,
  DateTime day,
  EditScope scope,
  EventContent Function(EventContent c) edit, {
  List<EventException> exceptions = const [],
  Recurrence? Function(Recurrence? r)? rule,
}) {
  final opened = occurrenceOn(s, exceptions, day)!.content;
  return planSeriesEdit(
    series: s,
    exceptions: exceptions,
    occurrenceDay: day,
    opened: opened,
    edited: edit(opened),
    openedRule: s.rule,
    editedRule: rule == null ? s.rule : rule(s.rule),
    scope: scope,
    newId: 'new',
    now: _now,
  );
}

EventContent _retitle(EventContent c) => c.copyWith(title: '새 제목');

/// 시각만 한 시간 뒤로.
EventContent _later(EventContent c) => c.copyWith(
  start: addWall(c.start, const Duration(hours: 1)),
  end: addWall(c.end, const Duration(hours: 1)),
);

EventContent Function(EventContent) _move(int days) =>
    (c) => shiftDays(c, days);

void main() {
  // 2026-11-24 는 화요일.
  group('allowedScopes', () {
    Set<EditScope> allowed({
      Recurrence? rule = _weeklyTue,
      String? rawRule,
      DateTime? day,
      bool isOverridden = false,
      Set<EventField> changed = const {EventField.title},
      bool ruleChanged = false,
    }) => allowedScopes(
      series: _series(rule, _d(11, 3), rawRule: rawRule),
      occurrenceDay: day ?? _d(11, 24),
      isOverridden: isOverridden,
      changed: changed,
      ruleChanged: ruleChanged,
    );

    test('보통은 셋 다', () {
      expect(allowed(), EditScope.values.toSet());
      expect(allowed(changed: {EventField.start}), EditScope.values.toSet());
      expect(allowed(changed: {}), EditScope.values.toSet());
    });

    test('반복 규칙을 바꿨으면 이 일정만은 없다', () {
      expect(allowed(ruleChanged: true), {EditScope.following, EditScope.all});
    });

    test('첫 회차에서는 이후 모두가 없다', () {
      expect(allowed(day: _d(11, 3)), {EditScope.thisOne, EditScope.all});
      expect(allowed(day: _d(11, 3), ruleChanged: true), {EditScope.all});
    });

    test('따로 고친 회차에서 날짜 · 시각 · 종일 · 반복을 바꾸면 이 일정만', () {
      for (final f in [EventField.start, EventField.end, EventField.allDay]) {
        expect(allowed(isOverridden: true, changed: {f, EventField.title}), {
          EditScope.thisOne,
        });
      }
      expect(allowed(isOverridden: true, changed: {}, ruleChanged: true), {
        EditScope.thisOne,
      });
      expect(allowed(isOverridden: true), EditScope.values.toSet());
    });

    test('읽을 수 없는 규칙은 내용만 모두', () {
      expect(allowed(rule: null, rawRule: 'FREQ=BOGUS', day: _d(11, 3)), {
        EditScope.all,
      });
      for (final overridden in [true, false]) {
        expect(
          allowed(
            rule: null,
            rawRule: 'FREQ=BOGUS',
            day: _d(11, 3),
            isOverridden: overridden,
            changed: {EventField.end},
          ),
          isEmpty,
        );
      }
      expect(
        allowed(rule: null, rawRule: 'FREQ=BOGUS', ruleChanged: true),
        isEmpty,
      );
    });

    test('홑 일정은 모두뿐', () {
      expect(allowed(rule: null, day: _d(11, 3)), {EditScope.all});
    });
  });

  group('shiftRule', () {
    void table(
      String name,
      Recurrence rule,
      DateTime oldDay,
      DateTime newDay,
      Recurrence expected,
    ) => test(
      name,
      () => expect(shiftRule(rule, oldDay: oldDay, newDay: newDay), expected),
    );

    const every3 = Recurrence(freq: RecurFreq.daily, interval: 3);
    table('매일은 그대로', every3, _d(11, 24), _d(11, 26), every3);
    table(
      '매주는 모든 요일을 움직인 날수만큼',
      const Recurrence(
        freq: RecurFreq.weekly,
        interval: 2,
        weekdays: {_tue, _sat},
        weekStart: _mon,
      ),
      _d(11, 24),
      _d(11, 26),
      const Recurrence(
        freq: RecurFreq.weekly,
        interval: 2,
        weekdays: {_thu, _mon},
        weekStart: _wed,
      ),
    );
    table(
      '격주 — 주의 시작도 함께, 앞으로도',
      const Recurrence(
        freq: RecurFreq.weekly,
        interval: 2,
        weekdays: {_tue},
        weekStart: _mon,
      ),
      _d(11, 24),
      _d(11, 22),
      const Recurrence(
        freq: RecurFreq.weekly,
        interval: 2,
        weekdays: {_sun},
        weekStart: _sat,
      ),
    );
    table(
      '매주(간격 1)는 주의 시작이 뜻이 없어 그대로',
      const Recurrence(
        freq: RecurFreq.weekly,
        weekdays: {_tue},
        weekStart: _mon,
      ),
      _d(11, 24),
      _d(11, 26),
      const Recurrence(
        freq: RecurFreq.weekly,
        weekdays: {_thu},
        weekStart: _mon,
      ),
    );
    table(
      '매주 — 앞으로, 한 주 넘게',
      const Recurrence(freq: RecurFreq.weekly, weekdays: {_tue, _sun}),
      _d(11, 24),
      _d(11, 13),
      const Recurrence(freq: RecurFreq.weekly, weekdays: {_fri, _wed}),
    );
    const noDay = Recurrence(freq: RecurFreq.weekly);
    table('매주 — 요일이 없으면 시작을 따른다', noDay, _d(11, 24), _d(11, 26), noDay);
    table(
      '매월 n일',
      _monthly(const MonthlyBy.day(15)),
      _d(11, 15),
      _d(12, 2),
      _monthly(const MonthlyBy.day(2)),
    );
    table(
      '매월 — 날이 없으면 시작을 따른다',
      _monthly(null),
      _d(11, 15),
      _d(11, 17),
      _monthly(null),
    );
    table(
      '매월 n번째 x요일',
      _monthly(const MonthlyBy.nthWeekday(2, _tue)),
      _d(11, 10),
      _d(11, 19),
      _monthly(const MonthlyBy.nthWeekday(3, _thu)),
    );
    table(
      '매월 n번째 — 4번째는 그 달의 마지막이어도 4번째',
      _monthly(const MonthlyBy.nthWeekday(1, _tue)),
      _d(11, 3),
      _d(11, 24),
      _monthly(const MonthlyBy.nthWeekday(4, _tue)),
    );
    table(
      '매월 n번째 — 5번째는 마지막',
      _monthly(const MonthlyBy.nthWeekday(2, _tue)),
      _d(11, 10),
      _d(11, 30),
      _monthly(const MonthlyBy.nthWeekday(-1, _mon)),
    );
    table(
      '매월 마지막 x요일 — 새 날짜도 마지막이면 새 요일로',
      _monthly(const MonthlyBy.nthWeekday(-1, _tue)),
      _d(11, 24),
      _d(11, 30),
      _monthly(const MonthlyBy.nthWeekday(-1, _mon)),
    );
    table(
      '매월 마지막 x요일 — 마지막이 아니면 n일',
      _monthly(const MonthlyBy.nthWeekday(-1, _tue)),
      _d(11, 24),
      _d(11, 23),
      _monthly(const MonthlyBy.day(23)),
    );
    table(
      '마지막 날 — 새 날짜도 마지막 날이면 그대로',
      _monthly(const MonthlyBy.lastDay()),
      _d(11, 30),
      _d(12, 31),
      _monthly(const MonthlyBy.lastDay()),
    );
    table(
      '마지막 날 — 아니면 n일',
      _monthly(const MonthlyBy.lastDay()),
      _d(11, 30),
      _d(11, 28),
      _monthly(const MonthlyBy.day(28)),
    );
    table('매년은 시작을 따른다', _yearly, _d(2, 20), _d(2, 29, 2028), _yearly);
    table(
      'UNTIL 은 같은 날수만큼',
      Recurrence(freq: RecurFreq.daily, until: _d(12, 30)),
      _d(11, 24),
      _d(11, 27),
      Recurrence(freq: RecurFreq.daily, until: _d(1, 2, 2027)),
    );
    table(
      'COUNT 는 그대로',
      _monthly(const MonthlyBy.day(15), interval: 2, count: 7),
      _d(11, 15),
      _d(11, 16),
      _monthly(const MonthlyBy.day(16), interval: 2, count: 7),
    );
    for (final r in [
      _weeklyTue,
      _monthly(const MonthlyBy.nthWeekday(2, _tue)),
      _monthly(const MonthlyBy.lastDay()),
    ]) {
      table('날짜가 같으면 그대로 ${r.toRRule()}', r, _d(11, 24), _d(11, 24), r);
    }
  });

  group('이 일정만', () {
    final s = _series(_weeklyTue, _d(11, 3));

    test('그 회차만 따로 — 고친 내용 전체', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.thisOne,
        (c) => shiftDays(_retitle(c), 1),
      );
      expect(r.upsertEvents, isEmpty);
      expect(r.removeExceptions, isEmpty);
      expect((r.droppedOverrides, r.droppedCancelled), (0, 0));
      expect(
        r.upsertExceptions.single,
        EventException(
          eventId: 'e',
          occurrenceDay: _d(11, 24),
          cancelled: false,
          overrideContent: _content(_d(11, 25), title: '새 제목'),
          updatedAt: _now,
        ),
      );
    });

    test('시리즈가 만든 것과 같아지면 따로 고친 것을 거둔다', () {
      final x = _override(_d(11, 24), _content(_d(11, 25), title: '따로'));
      final r = _edit(s, _d(11, 24), EditScope.thisOne, (_) {
        return _content(_d(11, 24));
      }, exceptions: [x]);
      expect(r.upsertExceptions, isEmpty);
      expect(r.removeExceptions, [('e', _d(11, 24))]);
      expect(r.droppedOverrides, 0);
    });

    test('바꾼 것이 없으면 아무것도 쓰지 않는다', () {
      for (final scope in EditScope.values) {
        expect(_edit(s, _d(11, 24), scope, (c) => c), const SeriesEditResult());
      }
    });

    test('따로 고친 회차에서는 규칙을 바꿔도 규칙은 그대로', () {
      final x = _override(_d(11, 24), _content(_d(11, 25)));
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.thisOne,
        _later,
        exceptions: [x],
        rule: (_) => _daily,
      );
      expect(r.upsertEvents, isEmpty);
      expect(
        r.upsertExceptions.single.overrideContent,
        _later(_content(_d(11, 25))),
      );
    });

    test('알림은 정리해서 쓴다', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.thisOne,
        (c) => c.copyWith(reminders: [60, -1, 10, 10, 5, 1440, 30, 0, 999999]),
      );
      expect(r.upsertExceptions.single.overrideContent!.reminders, [
        0, 5, 10, 30, 60, //
      ]);
    });
  });

  group('고를 수 없는 범위 · 없는 회차는 ArgumentError', () {
    final s = _series(_weeklyTue, _d(11, 3));
    final overridden = _override(_d(11, 24), _content(_d(11, 25)));
    for (final (name, run) in [
      ('첫 회차의 이후 모두', () => _edit(s, _d(11, 3), EditScope.following, _retitle)),
      (
        '규칙을 바꾼 이 일정만',
        () => _edit(
          s,
          _d(11, 24),
          EditScope.thisOne,
          _retitle,
          rule: (_) => _daily,
        ),
      ),
      (
        '따로 고친 회차의 시각을 모두',
        () => _edit(
          s,
          _d(11, 24),
          EditScope.all,
          _later,
          exceptions: [overridden],
        ),
      ),
      (
        '읽을 수 없는 규칙의 시각',
        () => _edit(
          _series(null, _d(11, 3), rawRule: 'FREQ=BOGUS'),
          _d(11, 3),
          EditScope.all,
          _later,
        ),
      ),
      (
        '시리즈의 날이 아님',
        () => planSeriesEdit(
          series: s,
          exceptions: const [],
          occurrenceDay: _d(11, 25),
          opened: _content(_d(11, 25)),
          edited: _retitle(_content(_d(11, 25))),
          scope: EditScope.all,
          newId: 'new',
          now: _now,
        ),
      ),
      (
        '지운 회차',
        () => planSeriesEdit(
          series: s,
          exceptions: [_cancel(_d(11, 24))],
          occurrenceDay: _d(11, 24),
          opened: _content(_d(11, 24)),
          edited: _retitle(_content(_d(11, 24))),
          scope: EditScope.thisOne,
          newId: 'new',
          now: _now,
        ),
      ),
    ]) {
      test(name, () => expect(run, throwsArgumentError));
    }
  });

  group('모두 — 내용만', () {
    final s = _series(_weeklyTue, _d(11, 3));
    final moved = _override(
      _d(11, 17),
      _content(_d(11, 18), title: '따로', place: '강남'),
    );

    test('바꾼 칸만 — 따로 고친 회차 · 지운 회차는 그대로', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        _retitle,
        exceptions: [moved, _cancel(_d(11, 10))],
      );
      expect(
        r.upsertEvents.single,
        s.copyWith(
          content: _content(_d(11, 3), title: '새 제목'),
          updatedAt: _now,
        ),
      );
      expect(r.upsertExceptions, isEmpty);
      expect(r.removeExceptions, isEmpty);
      expect((r.droppedOverrides, r.droppedCancelled), (0, 0));
    });

    test('따로 고친 회차에서 열면 시리즈와 그 회차 둘 다 — 다른 값은 번지지 않는다', () {
      final r = _edit(
        s,
        _d(11, 17),
        EditScope.all,
        _retitle,
        exceptions: [moved],
      );
      expect(r.upsertEvents.single.content, _retitle(s.content));
      expect(r.upsertExceptions.single.occurrenceDay, _d(11, 17));
      expect(
        r.upsertExceptions.single.overrideContent,
        _content(_d(11, 18), title: '새 제목', place: '강남'),
      );
      expect(r.droppedOverrides, 0);
    });

    test('그 회차가 시리즈와 같아지면 따로 고친 것을 거둔다', () {
      final titled = _override(_d(11, 17), _content(_d(11, 17), title: '따로'));
      final r = _edit(
        s,
        _d(11, 17),
        EditScope.all,
        _retitle,
        exceptions: [titled],
      );
      expect(r.upsertExceptions, isEmpty);
      expect(r.removeExceptions, [('e', _d(11, 17))]);
      expect(r.droppedOverrides, 0);
    });

    test('장소는 좌표와 함께 한 칸', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        (c) => c.copyWith(place: '회사', lat: null, lng: null),
      );
      expect(
        r.upsertEvents.single.content,
        s.content.copyWith(lat: null, lng: null),
      );
    });

    test('알림 · 분류 · 메모', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        (c) => c.copyWith(note: '새', categoryId: 'k', reminders: [60, 60, 5]),
      );
      expect(
        r.upsertEvents.single.content,
        s.content.copyWith(note: '새', categoryId: 'k', reminders: [5, 60]),
      );
    });

    test('읽을 수 없는 규칙은 원문을 지킨다', () {
      final raw = _series(null, _d(11, 3), rawRule: 'FREQ=BOGUS');
      final r = _edit(raw, _d(11, 3), EditScope.all, _retitle);
      expect(r.upsertEvents.single.rawRule, 'FREQ=BOGUS');
      expect(r.upsertEvents.single.rule, isNull);
      expect(r.upsertEvents.single.content, _retitle(raw.content));
    });

    test('규칙에 안 맞는 시작(복원 자료)도 날짜를 옮기지 않는다', () {
      final odd = _series(_weeklyTue, _d(11, 1));
      for (final edit in [_retitle, _later]) {
        final r = _edit(odd, _d(11, 10), EditScope.all, edit);
        expect(dayOf(r.upsertEvents.single.content.start), _d(11, 1));
      }
    });
  });

  group('모두 — 시각 · 길이 · 종일', () {
    final s = _series(_weeklyTue, _d(11, 3));

    test('시리즈의 시각에 쓰고 날짜는 그대로 — 따로 고친 회차는 버리고 센다', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        _later,
        exceptions: [
          _override(_d(11, 10), _content(_d(11, 10), title: 'a')),
          _override(_d(12, 1), _content(_d(12, 2))),
          _cancel(_d(11, 17)),
        ],
      );
      expect(r.upsertEvents.single.content, _later(s.content));
      expect(r.upsertEvents.single.rule, _weeklyTue);
      expect((r.droppedOverrides, r.droppedCancelled), (2, 0));
      expect(r.removeExceptions, [('e', _d(11, 10)), ('e', _d(12, 1))]);
      // 지운 회차는 그대로 둔다.
      expect(r.upsertExceptions, isEmpty);
    });

    test('길이만 — 시작 시각은 그대로, 자정 넘김', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        (c) => c.copyWith(end: DateTime(2026, 11, 25, 1)),
      );
      expect(
        r.upsertEvents.single.content,
        s.content.copyWith(end: DateTime(2026, 11, 4, 1)),
      );
    });

    test('종일로, 다시 시각으로', () {
      final allDay = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        (c) => c.copyWith(allDay: true, start: _d(11, 24), end: _d(11, 25)),
      ).upsertEvents.single;
      expect(
        allDay.content,
        s.content.copyWith(allDay: true, start: _d(11, 3), end: _d(11, 4)),
      );
      final timed = _edit(
        allDay,
        _d(11, 24),
        EditScope.all,
        (_) => _content(_d(11, 24)),
      ).upsertEvents.single;
      expect(timed.content, s.content);
    });

    test('시리즈에 없는 날의 예외는 세지 않고 치운다', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        _later,
        exceptions: [
          _override(_d(11, 11), _content(_d(11, 11))),
          _cancel(_d(11, 12)),
        ],
      );
      expect((r.droppedOverrides, r.droppedCancelled), (0, 0));
      expect(r.removeExceptions, [('e', _d(11, 11)), ('e', _d(11, 12))]);
    });
  });

  group('모두 — 날짜 옮김', () {
    /// [rule] 시리즈([start] 시작)의 [day] 회차를 [to] 로 옮긴 "모두".
    (ScheduleEvent, SeriesEditResult) moveAll(
      Recurrence rule,
      DateTime start,
      DateTime day,
      DateTime to, {
      List<EventException> exceptions = const [],
    }) {
      final r = _edit(
        _series(rule, start),
        day,
        EditScope.all,
        _move(dayNumber(to) - dayNumber(day)),
        exceptions: exceptions,
      );
      final e = r.upsertEvents.single;
      expect(e.id, 'e');
      expect((e.content.start.hour, e.content.end.hour), (10, 11));
      expect(isSeriesDay(e, dayNumber(to)), isTrue, reason: '옮긴 날이 있다');
      return (e, r);
    }

    DateTime startOf((ScheduleEvent, SeriesEditResult) r) =>
        dayOf(r.$1.content.start);

    test('매일 간격 — 시작이 옮겨지고 주기가 따라온다', () {
      final r = moveAll(
        Recurrence(freq: RecurFreq.daily, interval: 3, until: _d(12, 20)),
        _d(11, 1),
        _d(11, 7),
        _d(11, 8),
      );
      expect(startOf(r), _d(11, 2));
      expect(r.$1.rule!.until, _d(12, 21));
    });

    test('매주 — 주를 넘어 옮겨도 주마다 하나', () {
      final r = moveAll(_weeklyTue, _d(11, 3), _d(11, 24), _d(11, 30));
      expect(startOf(r), _d(11, 9));
      expect(r.$1.rule!.weekdays, {_mon});
    });

    test('격주 — 여러 요일이 같은 주 안에서 옮겨지면 그대로 밀린다', () {
      final r = moveAll(
        const Recurrence(
          freq: RecurFreq.weekly,
          interval: 2,
          weekdays: {_mon, _wed},
        ),
        _d(11, 2),
        _d(11, 18),
        _d(11, 20),
      );
      expect(_State([r.$1]).days(_d(11, 1), 35), [
        _d(11, 4), _d(11, 6), _d(11, 18), _d(11, 20), _d(12, 2), _d(12, 4), //
      ]);
    });

    test('격주 — 주 경계를 걸쳐도 모든 회차 · 지운 회차가 정확히 그 날수만큼', () {
      const rule = Recurrence(
        freq: RecurFreq.weekly,
        interval: 2,
        weekdays: {_tue, _thu},
      );
      // 화 · 목(11-03, 05, 17, 19, 12-01)을 +3일. 어느 회차에서 옮겨도 같다.
      for (final (day, to) in [
        (_d(11, 17), _d(11, 20)),
        (_d(11, 5), _d(11, 8)),
      ]) {
        final (e, r) = moveAll(
          rule,
          _d(11, 3),
          day,
          to,
          exceptions: [_cancel(_d(11, 19))],
        );
        expect(_State([e]).days(_d(11, 1), 34), [
          _d(11, 6), _d(11, 8), _d(11, 20), _d(11, 22), _d(12, 4), //
        ]);
        expect(r.upsertExceptions.single.occurrenceDay, _d(11, 22));
        expect(r.droppedCancelled, 0);
      }
      final (monday, _) = moveAll(
        rule.copyWith(weekStart: _mon),
        _d(11, 3),
        _d(11, 19),
        _d(11, 18),
      );
      expect(_State([monday]).days(_d(11, 1), 30), [
        _d(11, 2), _d(11, 4), _d(11, 16), _d(11, 18), _d(11, 30), //
      ]);
    });

    test('격주 COUNT — 횟수도 그대로 밀린다', () {
      // 금에서 시작해 두 번: 11-06(금) · 11-16(월).
      final (e, _) = moveAll(
        const Recurrence(
          freq: RecurFreq.weekly,
          interval: 2,
          weekdays: {_mon, _thu, _fri},
          count: 2,
        ),
        _d(11, 6),
        _d(11, 16),
        _d(11, 19),
      );
      expect(_State([e]).days(_d(11, 1)), [_d(11, 9), _d(11, 19)]);
    });

    test('매주 규칙은 간격 · 요일 · 주의 시작 · 끝이 무엇이든 정확히 밀린다', () {
      final random = Random(13);
      for (var n = 0; n < 300; n++) {
        final end = random.nextInt(3);
        final rule = Recurrence(
          freq: RecurFreq.weekly,
          interval: 1 + random.nextInt(4),
          weekdays: {
            for (var k = random.nextInt(5); k > 0; k--) 1 + random.nextInt(7),
          },
          weekStart: 1 + random.nextInt(7),
          until: end == 1 ? _d(11, 10 + random.nextInt(150)) : null,
          count: end == 2 ? 1 + random.nextInt(15) : null,
        );
        final start = dayOf(
          rule.normalizeStart(_d(11, 1 + random.nextInt(14))),
        );
        final s = _series(rule, start);
        final first = dayNumber(start);
        final days = seriesDays(s, first, first + 400).toList();
        final cancelled = [
          for (final day in days)
            if (random.nextInt(4) == 0) day,
        ];
        final open = days.where((d) => !cancelled.contains(d)).toList();
        if (open.isEmpty) continue;
        final day = open[random.nextInt(open.length)];
        for (var delta = -20; delta <= 20; delta++) {
          for (final scope in [
            EditScope.all,
            if (day != first) EditScope.following,
          ]) {
            final r = _edit(
              s,
              dayFromNumber(day),
              scope,
              _move(delta),
              exceptions: [
                for (final d in cancelled) _cancel(dayFromNumber(d)),
              ],
            );
            final why = '$n ${rule.toRRule()} $start $delta $scope';
            if (delta == 0) continue;
            final e = r.upsertEvents.last;
            // 글로 저장했다 읽어도 같다.
            final stored = Recurrence.tryParse(e.rule!.toRRule());
            expect(stored, e.rule, reason: why);
            final from = scope == EditScope.all ? first : day;
            expect(seriesDays(e, first - 100, first + 400 + delta), [
              for (final d in days)
                if (d >= from) d + delta,
            ], reason: why);
            expect(r.droppedCancelled, 0, reason: why);
            expect(
              [for (final x in r.upsertExceptions) dayNumber(x.occurrenceDay)],
              [
                for (final d in cancelled)
                  if (d >= from) d + delta,
              ],
              reason: why,
            );
          }
        }
      }
    });

    test('매월 n일 — 시작의 달에서', () {
      final r = moveAll(
        _monthly(const MonthlyBy.day(15)),
        _d(1, 15),
        _d(3, 15),
        _d(3, 17),
      );
      expect(startOf(r), _d(1, 17));
      expect(r.$1.rule!.monthly, const MonthlyBy.day(17));
    });

    test('매월 — 다음 달로 넘겨도 격월 주기가 옮긴 날을 따른다', () {
      final r = moveAll(
        _monthly(const MonthlyBy.day(20), interval: 3),
        _d(1, 20),
        _d(4, 20),
        _d(5, 1),
      );
      expect(startOf(r), _d(2, 1));
    });

    test('매월 — 시작의 달에 그날이 없으면 다음 달부터', () {
      final r = moveAll(
        _monthly(const MonthlyBy.lastDay()),
        _d(2, 28),
        _d(3, 31),
        _d(3, 30),
      );
      expect(startOf(r), _d(3, 30));
      expect(r.$1.rule!.monthly, const MonthlyBy.day(30));
    });

    test('매월 n번째 x요일 — 시작의 달에서 새 요일', () {
      final r = moveAll(
        _monthly(const MonthlyBy.nthWeekday(2, _tue)),
        _d(1, 13),
        _d(3, 10),
        _d(3, 19),
      );
      expect(startOf(r), _d(1, 15));
      expect(r.$1.rule!.monthly, const MonthlyBy.nthWeekday(3, _thu));
    });

    test('매월 마지막 날 — 새 날짜도 마지막이면 그대로', () {
      final r = moveAll(
        _monthly(const MonthlyBy.lastDay()),
        _d(1, 31),
        _d(3, 31),
        _d(4, 30),
      );
      expect(startOf(r), _d(3, 31));
      expect(r.$1.rule!.monthly, const MonthlyBy.lastDay());
    });

    test('매월 COUNT — 옮긴 날이 횟수 밖으로 밀려나지 않는다', () {
      // 31일: 1-31 · 3-31. 28일로 옮기면 2-28 이 새로 생긴다.
      final r = moveAll(
        _monthly(const MonthlyBy.day(31), count: 2),
        _d(1, 31),
        _d(3, 31),
        _d(3, 28),
      );
      expect(_State([r.$1]).days(_d(1, 1), 365), [_d(2, 28), _d(3, 28)]);
    });

    test('매년 — 해를 넘겨도, 윤년 날짜로도', () {
      expect(
        startOf(moveAll(_yearly, _d(12, 30), _d(12, 30, 2028), _d(1, 2, 2029))),
        _d(1, 2, 2027),
      );
      // 시작의 해에 2-29 가 없으면 있는 첫 해부터.
      final leap = moveAll(
        _yearly,
        _d(2, 28),
        _d(2, 28, 2028),
        _d(2, 29, 2028),
      );
      expect(startOf(leap), _d(2, 29, 2028));
      // 2-29 에서 나가면 해마다.
      expect(
        startOf(
          moveAll(_yearly, _d(2, 29, 2024), _d(2, 29, 2028), _d(3, 1, 2028)),
        ),
        _d(3, 1, 2024),
      );
      // 윤일을 낀 해의 먼 이동도 해가 밀리지 않는다.
      expect(
        startOf(moveAll(_yearly, _d(2, 27, 2024), _d(2, 27), _d(1, 1, 2027))),
        _d(1, 1, 2025),
      );
    });

    test('매년 COUNT — 옮긴 날이 횟수 밖으로 밀려나지 않는다', () {
      final r = moveAll(
        _yearly.copyWith(count: 2),
        _d(2, 29, 2024),
        _d(2, 29, 2028),
        _d(3, 1, 2028),
      );
      expect(startOf(r), _d(3, 1, 2027));
    });

    test('지운 회차는 같이 옮기고, 새 시리즈에 없는 날은 버리고 센다', () {
      // 2번째 화 → 3번째 목(+9): 12-08 + 9 = 12-17(3번째 목), 10-13 + 9 = 10-22(4번째 목).
      final (e, r) = moveAll(
        _monthly(const MonthlyBy.nthWeekday(2, _tue)),
        _d(9, 8),
        _d(11, 10),
        _d(11, 19),
        exceptions: [
          _cancel(_d(12, 8)),
          _cancel(_d(10, 13)),
          _override(_d(1, 12, 2027), _content(_d(1, 12, 2027))),
        ],
      );
      expect(r.upsertExceptions, [
        _cancel(_d(12, 17)).copyWith(updatedAt: _now),
      ]);
      expect((r.droppedOverrides, r.droppedCancelled), (1, 1));
      expect(r.removeExceptions, [
        ('e', _d(10, 13)), ('e', _d(12, 8)), ('e', _d(1, 12, 2027)), //
      ]);
      expect(_State([e], r.upsertExceptions).orphans, isEmpty);
    });

    test('지운 회차를 매주 +2일 — 첫 회차 것도', () {
      final (_, r) = moveAll(
        _weeklyTue,
        _d(11, 3),
        _d(11, 24),
        _d(11, 26),
        exceptions: [_cancel(_d(11, 3)), _cancel(_d(12, 1))],
      );
      expect(
        [for (final x in r.upsertExceptions) x.occurrenceDay],
        [
          _d(11, 5), _d(12, 3), //
        ],
      );
      expect(r.droppedCancelled, 0);
    });

    test('옮긴 지운 날이 옛 예외 날과 겹쳐도 하나만 남는다', () {
      // 매일 +1일: 지운 11-05 → 11-06, 거기 있던 따로 고친 것은 버린다.
      final (_, r) = moveAll(
        _daily,
        _d(11, 1),
        _d(11, 3),
        _d(11, 4),
        exceptions: [
          _cancel(_d(11, 5)),
          _override(_d(11, 6), _content(_d(11, 6), title: '따로')),
          _cancel(_d(11, 7)),
        ],
      );
      expect(
        [for (final x in r.upsertExceptions) x.occurrenceDay],
        [
          _d(11, 6), _d(11, 8), //
        ],
      );
      expect(r.upsertExceptions.every((x) => x.cancelled), isTrue);
      expect(r.removeExceptions, [('e', _d(11, 5)), ('e', _d(11, 7))]);
      expect(r.droppedOverrides, 1);
    });

    test('날짜와 시각을 함께', () {
      final r = _edit(
        _series(_weeklyTue, _d(11, 3)),
        _d(11, 24),
        EditScope.all,
        (c) => _later(shiftDays(c, -1)),
      ).upsertEvents.single;
      expect(r.content, _later(_content(_d(11, 2))));
      expect(r.rule!.weekdays, {_mon});
    });
  });

  group('모두 — 반복 바꾸기', () {
    final s = _series(_weeklyTue, _d(11, 3));

    test('새 규칙에 맞는 시작, 지운 회차는 새 규칙에도 있는 날만', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        (c) => c,
        rule: (_) => const Recurrence(
          freq: RecurFreq.weekly,
          interval: 2,
          weekdays: {_tue, _thu},
        ),
        exceptions: [
          _cancel(_d(11, 10)),
          _cancel(_d(11, 17)),
          _override(_d(12, 1), _content(_d(12, 1), title: 'a')),
        ],
      );
      expect(r.upsertEvents.single.content, s.content);
      expect((r.droppedOverrides, r.droppedCancelled), (1, 1));
      expect(r.removeExceptions, [('e', _d(11, 10)), ('e', _d(12, 1))]);
      expect(r.upsertExceptions, isEmpty);
    });

    test('시작이 새 규칙에 안 맞으면 맞는 첫 날로', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        (c) => c,
        rule: (_) =>
            const Recurrence(freq: RecurFreq.weekly, weekdays: {_mon, _fri}),
      );
      expect(r.upsertEvents.single.content, _content(_d(11, 6)));
    });

    test('끝만 줄이면 그 뒤의 지운 회차는 버린다', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        (c) => c,
        rule: (_) => _weeklyTue.copyWith(until: _d(12, 1)),
        exceptions: [_cancel(_d(11, 10)), _cancel(_d(12, 8))],
      );
      expect(r.removeExceptions, [('e', _d(12, 8))]);
      expect(r.droppedCancelled, 1);
    });

    test('반복 안 함 — 시리즈의 첫날 하나로, 예외는 모두 치우고 센다', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        _retitle,
        rule: (_) => null,
        exceptions: [
          _cancel(_d(11, 10)),
          _override(_d(12, 1), _content(_d(12, 1), title: 'a')),
        ],
      );
      final e = r.upsertEvents.single;
      expect(e.rule, isNull);
      expect(e.content, _content(_d(11, 3), title: '새 제목'));
      expect((r.droppedOverrides, r.droppedCancelled), (1, 1));
      expect(r.removeExceptions, hasLength(2));
      expect(r.upsertExceptions, isEmpty);
    });

    test('반복 안 함 — 첫날을 지웠으면 남은 첫 회차의 날', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        (c) => c,
        rule: (_) => null,
        exceptions: [_cancel(_d(11, 3)), _cancel(_d(11, 10))],
      );
      expect(r.upsertEvents.single.content, _content(_d(11, 17)));
    });

    test('반복 안 함 — 날짜도 옮겼으면 그만큼', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.all,
        _move(2),
        rule: (_) => null,
      );
      expect(r.upsertEvents.single.content, _content(_d(11, 5)));
    });
  });

  group('이후 모두', () {
    final s = _series(_weeklyTue, _d(11, 3));

    (ScheduleEvent, ScheduleEvent) split(SeriesEditResult r) =>
        (r.upsertEvents[0], r.upsertEvents[1]);

    test('내용만 — 원래는 전날까지, 그 회차부터 새 시리즈', () {
      final r = _edit(s, _d(11, 24), EditScope.following, _retitle);
      final (before, after) = split(r);
      expect(
        before,
        s.copyWith(
          rule: _weeklyTue.copyWith(until: _d(11, 23)),
          updatedAt: _now,
        ),
      );
      expect(
        after,
        ScheduleEvent(
          id: 'new',
          content: _content(_d(11, 24), title: '새 제목'),
          rule: _weeklyTue,
          createdAt: _now,
          updatedAt: _now,
        ),
      );
    });

    test('내용만 — 예외는 새 시리즈로, 앞의 것은 그대로', () {
      final later = _override(_d(12, 8), _content(_d(12, 9), title: '따로'));
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.following,
        _retitle,
        exceptions: [
          _cancel(_d(11, 10)),
          _override(_d(11, 17), _content(_d(12, 20))),
          _cancel(_d(12, 1)),
          later,
        ],
      );
      expect(r.upsertExceptions, [
        _cancel(_d(12, 1)).copyWith(eventId: 'new', updatedAt: _now),
        later.copyWith(eventId: 'new', updatedAt: _now),
      ]);
      expect(r.removeExceptions, [('e', _d(12, 1)), ('e', _d(12, 8))]);
      expect((r.droppedOverrides, r.droppedCancelled), (0, 0));
    });

    test('따로 고친 회차에서 — 그 회차도 바꾼 칸만, 다른 값은 번지지 않는다', () {
      final x = _override(
        _d(11, 24),
        _content(_d(11, 26), title: '따로', place: '강남'),
      );
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.following,
        _retitle,
        exceptions: [x],
      );
      expect(split(r).$2.content, _content(_d(11, 24), title: '새 제목'));
      expect(r.upsertExceptions.single.eventId, 'new');
      expect(
        r.upsertExceptions.single.overrideContent,
        _content(_d(11, 26), title: '새 제목', place: '강남'),
      );
      expect(r.removeExceptions, [('e', _d(11, 24))]);
    });

    test('따로 고친 회차에서 — 새 시리즈와 같아진 것만 거둔다', () {
      EventException? kept(DateTime at) => _edit(
        s,
        _d(11, 24),
        EditScope.following,
        _retitle,
        exceptions: [_override(_d(11, 24), _content(at, title: '따로'))],
      ).upsertExceptions.firstOrNull;
      expect(kept(_d(11, 24)), isNull);
      // 나눈 자리에서 (회차 − 옛 시작)만큼 더 옮겨 둔 회차.
      expect(kept(_d(12, 15))!.overrideContent!.start.day, 15);
    });

    test('COUNT — 앞은 앞의 횟수, 새 시리즈는 남은 횟수', () {
      final r = _edit(
        _series(_weeklyTue.copyWith(count: 10), _d(11, 3)),
        _d(11, 24),
        EditScope.following,
        _retitle,
        exceptions: [_cancel(_d(11, 10))],
      );
      final (before, after) = split(r);
      expect((before.rule!.count, before.rule!.until), (3, null));
      expect(after.rule!.count, 7);
    });

    test('UNTIL — 새 시리즈에 남고, 날짜를 옮기면 같이 옮긴다', () {
      final until = _series(_weeklyTue.copyWith(until: _d(12, 15)), _d(11, 3));
      final (before, after) = split(
        _edit(until, _d(11, 24), EditScope.following, _retitle),
      );
      expect(before.rule!.until, _d(11, 23));
      expect(after.rule!.until, _d(12, 15));
      expect(
        split(
          _edit(until, _d(11, 24), EditScope.following, _move(2)),
        ).$2.rule!.until,
        _d(12, 17),
      );
    });

    test('날짜 옮김 — 고른 회차의 새 날짜부터, 그 범위의 예외만', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.following,
        _move(2),
        exceptions: [
          _cancel(_d(11, 10)),
          _override(_d(11, 17), _content(_d(11, 17), title: '앞')),
          _cancel(_d(12, 1)),
          _override(_d(12, 8), _content(_d(12, 8), title: '뒤')),
        ],
      );
      final (before, after) = split(r);
      expect(before.rule!.until, _d(11, 23));
      expect(after.content, _content(_d(11, 26)));
      expect(after.rule!.weekdays, {_thu});
      expect(r.upsertExceptions, [
        _cancel(_d(12, 3)).copyWith(eventId: 'new', updatedAt: _now),
      ]);
      expect(r.removeExceptions, [('e', _d(12, 1)), ('e', _d(12, 8))]);
      expect((r.droppedOverrides, r.droppedCancelled), (1, 0));
    });

    test('날짜를 앞으로 옮겨도 앞부분은 그대로', () {
      final (before, after) = split(
        _edit(s, _d(11, 24), EditScope.following, _move(-9)),
      );
      expect(before.rule!.until, _d(11, 23));
      expect(after.content, _content(_d(11, 15)));
      expect(after.rule!.weekdays, {_sun});
    });

    test('시각만 — 지운 회차는 새 시리즈로', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.following,
        _later,
        exceptions: [
          _cancel(_d(12, 1)),
          _override(_d(12, 8), _content(_d(12, 8), title: '뒤')),
        ],
      );
      expect(split(r).$1.content, s.content);
      expect(split(r).$2.content, _later(_content(_d(11, 24))));
      expect(r.upsertExceptions.single.occurrenceDay, _d(12, 1));
      expect((r.droppedOverrides, r.droppedCancelled), (1, 0));
    });

    test('격주 — 나눈 뒤에도 같은 주', () {
      final biweekly = _series(
        const Recurrence(
          freq: RecurFreq.weekly,
          interval: 2,
          weekdays: {_tue, _sat},
        ),
        _d(11, 3),
      );
      final state = _State([biweekly]);
      final r = _edit(biweekly, _d(11, 21), EditScope.following, _retitle);
      expect(state.apply(r).days(_d(11, 1), 90), state.days(_d(11, 1), 90));
    });

    test('반복 바꾸기 — 앞부분은 옛 규칙, 새 시리즈는 새 규칙에 맞는 첫 날부터', () {
      final (before, after) = split(
        _edit(
          s,
          _d(11, 24),
          EditScope.following,
          (c) => c,
          rule: (_) =>
              const Recurrence(freq: RecurFreq.weekly, weekdays: {_fri}),
        ),
      );
      expect(before.rule, _weeklyTue.copyWith(until: _d(11, 23)));
      expect(after.content, _content(_d(11, 27)));
    });

    test('반복 바꾸기 — 횟수를 그대로 뒀으면 남은 횟수, 바꿨으면 바꾼 횟수', () {
      final counted = _series(_weeklyTue.copyWith(count: 10), _d(11, 3));
      int? countAfter(Recurrence Function(Recurrence r) rule) => split(
        _edit(
          counted,
          _d(11, 24),
          EditScope.following,
          (c) => c,
          rule: (r) => rule(r!),
        ),
      ).$2.rule!.count;
      expect(countAfter((r) => r.copyWith(interval: 2)), 7);
      expect(countAfter((r) => r.copyWith(count: 4)), 4);
      expect(countAfter((r) => r.copyWith(count: null)), isNull);
    });

    test('반복 안 함 — 앞부분이 끝나고 홑 일정 하나', () {
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.following,
        (c) => _retitle(shiftDays(c, 1)),
        rule: (_) => null,
        exceptions: [
          _cancel(_d(11, 10)),
          _cancel(_d(12, 1)),
          _override(_d(12, 8), _content(_d(12, 8), title: '뒤')),
        ],
      );
      final (before, after) = split(r);
      expect(before.rule!.until, _d(11, 23));
      expect((after.id, after.rule, after.rawRule), ('new', null, null));
      expect(after.content, _content(_d(11, 25), title: '새 제목'));
      expect(r.upsertExceptions, isEmpty);
      expect((r.droppedOverrides, r.droppedCancelled), (1, 1));
    });
  });

  group('고친 것이 보이지 않게 되지 않는다', () {
    test('모두 + 반복 — 남는 회차가 모두 지운 날이면 그 표시를 버리고 센다', () {
      final s = _series(_weeklyTue, _d(11, 3));
      final xs = [_cancel(_d(11, 3)), _cancel(_d(11, 10)), _cancel(_d(12, 1))];
      final r = _edit(
        s,
        _d(11, 17),
        EditScope.all,
        _retitle,
        rule: (r) => r!.copyWith(count: 2),
        exceptions: xs,
      );
      expect(r.droppedCancelled, 3);
      expect(r.upsertExceptions, isEmpty);
      final after = _State([s], xs).apply(r);
      expect(after.rows, isEmpty);
      expect(after.days(_d(11, 1)), [_d(11, 3), _d(11, 10)]);
    });

    test('하나라도 보이면 지운 날을 지킨다', () {
      final s = _series(_weeklyTue, _d(11, 3));
      final xs = [_cancel(_d(11, 3)), _cancel(_d(11, 10))];
      final r = _edit(
        s,
        _d(11, 17),
        EditScope.all,
        _retitle,
        rule: (r) => r!.copyWith(count: 3),
        exceptions: xs,
      );
      expect(r.droppedCancelled, 0);
      expect(_State([s], xs).apply(r).days(_d(11, 1)), [_d(11, 17)]);
    });

    test('이후 모두 + 반복 — 새 시리즈가 모두 지운 날이면', () {
      final s = _series(_daily, _d(11, 20));
      final xs = [_cancel(_d(11, 25))];
      final r = _edit(
        s,
        _d(11, 24),
        EditScope.following,
        _retitle,
        rule: (_) => const Recurrence(
          freq: RecurFreq.weekly,
          weekdays: {_wed},
          count: 1,
        ),
        exceptions: xs,
      );
      expect(r.droppedCancelled, 1);
      expect(_State([s], xs).apply(r).days(_d(11, 20)), [
        _d(11, 20), _d(11, 21), _d(11, 22), _d(11, 23), _d(11, 25), //
      ]);
    });

    group('새 시작이 지운 날로 밀리면 그 표시를 버리고 센다', () {
      const onWed = Recurrence(freq: RecurFreq.weekly, weekdays: {_wed});
      const onThu = Recurrence(freq: RecurFreq.weekly, weekdays: {_thu});
      for (final (name, start, scope, edit, rule, cancelled, others, first) in [
        ('이후 모두 — 매주 수', 20, EditScope.following, _retitle, onWed, 25, 2, 25),
        (
          '이후 모두 — 하루 옮기고 매주 목',
          20,
          EditScope.following,
          _move(1),
          onThu,
          // 옮긴 날수만큼 함께 가므로 11-25 의 표시가 11-26 에 온다.
          25,
          2,
          26,
        ),
        (
          '첫 회차의 모두 — 매월 25일',
          24,
          EditScope.all,
          _retitle,
          _monthly(const MonthlyBy.day(25)),
          25,
          25,
          25,
        ),
        (
          '이후 모두 — 한 번뿐',
          20,
          EditScope.following,
          _retitle,
          onWed.copyWith(count: 1),
          25,
          null,
          25,
        ),
      ]) {
        test(name, () {
          final s = _series(_daily, _d(11, start));
          final xs = [
            _cancel(_d(11, cancelled)),
            // 새 규칙에도 있는 다른 지운 날은 그대로 지운 날이다.
            if (others != null) _cancel(_d(12, others)),
          ];
          final r = _edit(
            s,
            _d(11, 24),
            scope,
            edit,
            rule: (_) => rule,
            exceptions: xs,
          );
          final after = _State([s], xs).apply(r);
          expect(r.droppedCancelled, 1);
          expect(after.days(_d(11, 24), 60).first, _d(11, first));
          expect(
            after.rows.where((x) => x.cancelled),
            hasLength(others == null ? 0 : 1),
          );
        });
      }

      test('뒤 회차의 모두는 시작의 지운 날을 지킨다', () {
        final s = _series(_daily, _d(11, 20));
        final xs = [_cancel(_d(11, 25))];
        final r = _edit(
          s,
          _d(11, 24),
          EditScope.all,
          _retitle,
          rule: (_) => onWed,
          exceptions: xs,
        );
        expect(r.droppedCancelled, 0);
        expect(_State([s], xs).apply(r).days(_d(11, 20)).first, _d(12, 2));
      });
    });

    test('이후 모두 — 앞부분이 모두 지운 날이면 원래 시리즈를 예외까지 치운다', () {
      final s = _series(_weeklyTue, _d(11, 3));
      final xs = [
        _cancel(_d(11, 3)),
        _cancel(_d(11, 10)),
        _cancel(_d(11, 24)),
        _override(_d(12, 1), _content(_d(12, 2), title: '따로')),
      ];
      final before = _State([s], xs);
      for (final edit in [_retitle, _move(2)]) {
        final r = _edit(
          s,
          _d(11, 17),
          EditScope.following,
          edit,
          exceptions: xs,
        );
        final after = before.apply(r);
        // 지운 것이 아니니 휴지통에도 남기지 않는다.
        expect(after.events.keys, ['new']);
        expect(after.rows.map((x) => x.eventId), everyElement('new'));
        expect(r.droppedCancelled, 0);
        expect(after.events['new']!.deletedAt, isNull);
        expect(after.days(_d(11, 1)), isNot(contains(_d(11, 24))));
        expect(
          [
            for (final x in after.rows)
              if (x.eventId == 'new' && x.cancelled) x.occurrenceDay,
          ],
          [edit == _retitle ? _d(11, 24) : _d(11, 26)],
        );
        final undone = after.apply(
          undoSeriesEdit(r, series: s, exceptions: xs),
        );
        expect(undone.events, before.events);
        expect(undone.exceptions, before.exceptions);
      }
    });

    test('이후 모두 — 앞에 따로 고친 회차가 있으면 남는다', () {
      final s = _series(_weeklyTue, _d(11, 3));
      final r = _edit(
        s,
        _d(11, 17),
        EditScope.following,
        _retitle,
        exceptions: [
          _cancel(_d(11, 3)),
          _override(_d(11, 10), _content(_d(12, 20))),
        ],
      );
      expect(r.upsertEvents.first.deletedAt, isNull);
    });
  });

  group('홑 일정의 모두', () {
    final single = _series(null, _d(11, 24));

    test('고친 값 그대로', () {
      final e = _edit(
        single,
        _d(11, 24),
        EditScope.all,
        (c) => _later(shiftDays(_retitle(c), 3)),
      ).upsertEvents.single;
      expect(e.content, _later(_content(_d(11, 27), title: '새 제목')));
      expect(e.rule, isNull);
    });

    test('반복으로 바꾸면 규칙에 맞는 첫 날부터', () {
      final e = _edit(
        single,
        _d(11, 24),
        EditScope.all,
        (c) => c,
        rule: (_) => const Recurrence(freq: RecurFreq.weekly, weekdays: {_fri}),
      ).upsertEvents.single;
      expect(e.content, _content(_d(11, 27)));
    });
  });

  group('지우기', () {
    final s = _series(_weeklyTue, _d(11, 3));
    final xs = [
      _cancel(_d(11, 10)),
      _override(_d(11, 24), _content(_d(11, 25))),
      _cancel(_d(12, 1)),
    ];
    SeriesEditResult delete(
      EditScope scope, {
      ScheduleEvent? series,
      DateTime? day,
    }) => planSeriesDelete(
      series: series ?? s,
      exceptions: xs,
      occurrenceDay: day ?? _d(11, 24),
      scope: scope,
      now: _now,
    );

    test('이 일정만 — 그 회차만 빠진다(따로 고친 것도)', () {
      expect(
        delete(EditScope.thisOne),
        SeriesEditResult(
          upsertExceptions: [_cancel(_d(11, 24)).copyWith(updatedAt: _now)],
        ),
      );
    });

    test('이후 모두 — 전날까지로 끝나고 뒤의 예외도 치운다', () {
      expect(
        delete(EditScope.following),
        SeriesEditResult(
          upsertEvents: [
            s.copyWith(
              rule: _weeklyTue.copyWith(until: _d(11, 23)),
              updatedAt: _now,
            ),
          ],
          removeExceptions: [('e', _d(11, 24)), ('e', _d(12, 1))],
        ),
      );
    });

    test('이후 모두 — COUNT 는 앞의 횟수', () {
      final r = delete(
        EditScope.following,
        series: _series(_weeklyTue.copyWith(count: 10), _d(11, 3)),
      );
      expect(r.upsertEvents.single.rule, _weeklyTue.copyWith(count: 3));
    });

    group('보이는 회차가 남지 않으면 휴지통으로 — 지우기 전 그대로', () {
      void expectTrash(
        ScheduleEvent s,
        List<EventException> xs,
        DateTime day,
        EditScope scope, {
        bool trashed = true,
      }) {
        final before = _State([s], xs);
        final r = planSeriesDelete(
          series: s,
          exceptions: xs,
          occurrenceDay: day,
          scope: scope,
          now: _now,
        );
        final after = before.apply(r);
        if (!trashed) {
          expect(after.events['e']!.deletedAt, isNull);
          return;
        }
        expect(after.events['e'], s.copyWith(deletedAt: _now));
        // 되살리면(deletedAt 만 비운다) 지우기 전 그대로.
        final restored = after.apply(
          SeriesEditResult(
            upsertEvents: [after.events['e']!.copyWith(deletedAt: null)],
          ),
        );
        expect(restored.events, before.events);
        expect(restored.exceptions, before.exceptions);
        final undone = after.apply(
          undoSeriesEdit(r, series: s, exceptions: xs),
        );
        expect(undone.events, before.events);
        expect(undone.exceptions, before.exceptions);
      }

      final twice = _series(_weeklyTue.copyWith(count: 2), _d(11, 3));
      final until = _series(_weeklyTue.copyWith(until: _d(11, 12)), _d(11, 3));

      test('이 일정만 — 마지막 남은 회차(COUNT · UNTIL)', () {
        for (final s in [twice, until]) {
          expectTrash(s, [_cancel(_d(11, 3))], _d(11, 10), EditScope.thisOne);
        }
      });

      test('이 일정만 — 마지막 남은 것이 따로 고친 회차', () {
        expectTrash(
          twice,
          [_cancel(_d(11, 3)), _override(_d(11, 10), _content(_d(12, 1)))],
          _d(11, 10),
          EditScope.thisOne,
        );
      });

      test('이 일정만 — 따로 고친 회차가 남아 있으면 아니다', () {
        expectTrash(
          twice,
          [_override(_d(11, 3), _content(_d(12, 1)))],
          _d(11, 10),
          EditScope.thisOne,
          trashed: false,
        );
      });

      test('끝없는 시리즈는 아니다', () {
        expectTrash(
          s,
          [_cancel(_d(11, 3))],
          _d(11, 10),
          EditScope.thisOne,
          trashed: false,
        );
      });

      test('이후 모두 — 앞이 모두 지운 날(끝없는 시리즈도)', () {
        for (final series in [twice, until, s]) {
          expectTrash(
            series,
            [_cancel(_d(11, 3)), if (series == s) _cancel(_d(11, 24))],
            _d(11, 10),
            EditScope.following,
          );
        }
      });
    });

    test('모두는 휴지통으로 따로 · 첫 회차의 이후 모두 · 없는 회차는 ArgumentError', () {
      expect(() => delete(EditScope.all), throwsArgumentError);
      expect(
        () => delete(EditScope.following, day: _d(11, 3)),
        throwsArgumentError,
      );
      expect(
        () => delete(EditScope.thisOne, day: _d(11, 25)),
        throwsArgumentError,
      );
      for (final scope in [EditScope.thisOne, EditScope.following]) {
        expect(
          () => delete(
            scope,
            series: _series(null, _d(11, 24), rawRule: 'FREQ=BOGUS'),
          ),
          throwsArgumentError,
        );
      }
    });
  });

  group('seriesOutlook', () {
    /// 11월 24일 회차를 25일로 옮기며 규칙을 [to] 로 바꾼 모두의 모습.
    SeriesOutlook outlook(Recurrence from, Recurrence? to, List<DateTime> off) {
      final s = _series(from, _d(11, 3));
      final xs = off.map(_cancel).toList();
      final r = planSeriesEdit(
        series: s,
        exceptions: xs,
        occurrenceDay: _d(11, 24),
        opened: _content(_d(11, 24)),
        edited: _content(_d(11, 25)),
        openedRule: from,
        editedRule: to,
        scope: EditScope.all,
        newId: 'new',
        now: _now,
      );
      return seriesOutlook(
        r,
        event: r.upsertEvents.single,
        exceptions: xs,
        viewedDay: _d(11, 25),
      );
    }

    test('함께 옮긴 지운 날을 뺀 첫 날', () {
      final wednesdays = _weeklyTue.copyWith(weekdays: {_wed}, count: 9);
      final o = outlook(_weeklyTue, wednesdays, [_d(11, 3)]);
      expect(dayOf(o.ruleStart), _d(11, 4));
      expect(o.firstDay, _d(11, 11));
      expect(
        (o.rule, o.viewedDay, o.viewedStays),
        (wednesdays, _d(11, 25), true),
      );
    });

    test('옮기기 전의 지운 날은 남지 않는다', () {
      // 4일의 지운 표시는 5일로 간다.
      final o = outlook(_daily, _daily.copyWith(count: 99), [_d(11, 4)]);
      expect(o.firstDay, _d(11, 4));
    });

    test('보던 날이 없어지면 알린다 — 홑 일정', () {
      final o = outlook(_weeklyTue, null, const []);
      expect((o.firstDay, o.rule, o.viewedStays), (_d(11, 4), null, false));
    });
  });

  group('canUndoSeriesEdit', () {
    final day = _d(11, 24);
    final s = _series(_weeklyTue, _d(11, 3));
    final xs = [
      _cancel(_d(12, 1)),
      _override(_d(12, 8), _content(_d(12, 9), title: '따로')),
    ];

    /// 초까지 있는 지금 — 저장하면 분까지만 남는다.
    final now = DateTime(2026, 11, 20, 8, 30, 45);

    AppliedSeriesEdit edit(
      EditScope scope, {
      EventContent? to,
      List<EventException>? exceptions,
    }) {
      final applied = planSeriesEdit(
        series: s,
        exceptions: exceptions ?? xs,
        occurrenceDay: day,
        opened: _content(day),
        edited: to ?? _content(day, title: '새 제목'),
        openedRule: _weeklyTue,
        editedRule: _weeklyTue,
        scope: scope,
        newId: 'new',
        now: now,
      );
      return (
        applied: applied,
        undo: undoSeriesEdit(applied, series: s, exceptions: exceptions ?? xs),
        before: s,
      );
    }

    AppliedSeriesEdit delete(EditScope scope) {
      final applied = planSeriesDelete(
        series: s,
        exceptions: xs,
        occurrenceDay: day,
        scope: scope,
        now: now,
      );
      return (
        applied: applied,
        undo: undoSeriesEdit(applied, series: s, exceptions: xs),
        before: s,
      );
    }

    /// 저장했다 읽은 모양 — 시각이 분까지다.
    _State stored(AppliedSeriesEdit e) {
      DateTime minute(DateTime t) =>
          DateTime(t.year, t.month, t.day, t.hour, t.minute);
      final after = _State([s], xs).apply(e.applied);
      return _State(
        [
          for (final x in after.events.values)
            x.copyWith(
              createdAt: minute(x.createdAt),
              updatedAt: minute(x.updatedAt),
              deletedAt: x.deletedAt == null ? null : minute(x.deletedAt!),
            ),
        ],
        [
          for (final x in after.rows)
            x.copyWith(updatedAt: minute(x.updatedAt)),
        ],
      );
    }

    bool can(AppliedSeriesEdit e, _State state) => canUndoSeriesEdit(
      e,
      events: state.events.values,
      exceptions: state.rows,
    );

    final cases = {
      '이 일정만 고치기': edit(EditScope.thisOne),
      '이후 모두 고치기': edit(EditScope.following),
      '이후 모두 옮기기': edit(EditScope.following, to: _content(_d(11, 25))),
      '이 일정만 지우기': delete(EditScope.thisOne),
      '이후 모두 지우기': delete(EditScope.following),
    };

    for (final MapEntry(key: name, value: e) in cases.entries) {
      group(name, () {
        test('그대로면 된다', () => expect(can(e, stored(e)), isTrue));

        test('상관없는 일정 · 예외가 바뀌어도 된다', () {
          final state = stored(e);
          state.events['z'] = s.copyWith(id: 'z');
          final x = _cancel(day).copyWith(eventId: 'z');
          state.exceptions[('z', day)] = x;
          expect(can(e, state), isTrue);
        });

        test('시리즈가 바뀌었으면 — 같은 분에 고친 것도 — 안 된다', () {
          for (final id in stored(e).events.keys) {
            final state = stored(e);
            final row = state.events[id]!;
            state.events[id] = row.copyWith(
              content: row.content.copyWith(title: '그사이'),
            );
            expect(can(e, state), isFalse, reason: id);
            state.events[id] = row.copyWith(updatedAt: _d(11, 21));
            expect(can(e, state), isFalse, reason: id);
          }
        });

        test('지워졌거나 휴지통에 들어갔으면 안 된다', () {
          for (final id in stored(e).events.keys) {
            final state = stored(e);
            state.events[id] = state.events[id]!.copyWith(
              deletedAt: _d(11, 21),
            );
            expect(can(e, state), isFalse, reason: id);
            state.events.remove(id);
            expect(can(e, state), isFalse, reason: id);
          }
        });

        test('쓴 예외가 바뀌었거나 없어졌으면 안 된다', () {
          for (final x in e.applied.upsertExceptions) {
            final key = (x.eventId, x.occurrenceDay);
            final state = stored(e);
            state.exceptions[key] = x.copyWith(updatedAt: _d(11, 21));
            expect(can(e, state), isFalse);
            state.exceptions.remove(key);
            expect(can(e, state), isFalse);
          }
        });

        test('뺀 자리에 새 예외가 생겼으면 안 된다', () {
          for (final (id, on) in e.applied.removeExceptions) {
            final state = stored(e);
            state.exceptions[(id, on)] = _cancel(on).copyWith(eventId: id);
            expect(can(e, state), isFalse);
          }
        });
      });
    }

    test('되돌리면 치울 새 시리즈에 예외가 더 생겼으면 안 된다', () {
      final e = cases['이후 모두 고치기']!;
      final state = stored(e);
      state.exceptions[('new', _d(12, 15))] = _cancel(
        _d(12, 15),
      ).copyWith(eventId: 'new');
      expect(can(e, state), isFalse);
    });

    test('원래 시리즈를 치운 나누기 — 되살아나 있으면 안 된다', () {
      final hidden = [
        for (final d in [3, 10, 17]) _cancel(_d(11, d)),
      ];
      final e = edit(EditScope.following, exceptions: hidden);
      expect(e.applied.removeEvents, ['e']);
      final state = stored(e);
      state.exceptions.removeWhere((k, _) => k.$1 == 'e');
      expect(can(e, state), isTrue);
      state.events['e'] = s;
      expect(can(e, state), isFalse);
    });

    test('예외를 거두기만 한 이 일정만 고치기 — 시리즈가 바뀌었으면 안 된다', () {
      final own = [_override(day, _content(day, title: '따로'))];
      final applied = planSeriesEdit(
        series: s,
        exceptions: own,
        occurrenceDay: day,
        opened: _content(day, title: '따로'),
        edited: _content(day),
        openedRule: _weeklyTue,
        editedRule: _weeklyTue,
        scope: EditScope.thisOne,
        newId: 'new',
        now: now,
      );
      expect(applied.upsertExceptions, isEmpty);
      final e = (
        applied: applied,
        undo: undoSeriesEdit(applied, series: s, exceptions: own),
        before: s,
      );
      expect(can(e, _State([s])), isTrue);
      expect(
        can(e, _State([s.copyWith(content: _content(_d(11, 4)))])),
        isFalse,
      );
    });
  });

  test('undoSeriesEdit — 적용하기 전으로', () {
    final s = _series(_weeklyTue, _d(11, 3));
    final xs = [
      _cancel(_d(11, 10)),
      _override(_d(11, 24), _content(_d(11, 25), title: '따로')),
      _cancel(_d(12, 1)),
      _override(_d(12, 8), _content(_d(12, 8), title: '뒤')),
    ];
    final before = _State([s], xs);
    for (final r in [
      _edit(s, _d(11, 24), EditScope.thisOne, _later, exceptions: xs),
      _edit(s, _d(11, 17), EditScope.thisOne, _later, exceptions: xs),
      _edit(s, _d(11, 17), EditScope.following, _move(2), exceptions: xs),
      _edit(s, _d(11, 24), EditScope.following, _retitle, exceptions: xs),
      _edit(s, _d(11, 17), EditScope.all, _move(7), exceptions: xs),
      planSeriesDelete(
        series: s,
        exceptions: xs,
        occurrenceDay: _d(11, 24),
        scope: EditScope.following,
        now: _now,
      ),
    ]) {
      final after = before.apply(r);
      expect(after.rows, isNot(before.rows));
      final undone = after.apply(undoSeriesEdit(r, series: s, exceptions: xs));
      expect(undone.events, before.events);
      expect(undone.exceptions, before.exceptions);
    }
  });

  test('무작위 — 고른 범위 밖은 바뀌지 않는다', () {
    final seen = <String, int>{};
    for (var seed = 0; seed < 6000; seed++) {
      final c = _Case(Random(seed));
      final kind = c.check(reason: 'seed $seed');
      seen[kind] = (seen[kind] ?? 0) + 1;
    }
    // 모든 갈래를 밟았다.
    expect(seen, hasLength(33), reason: '$seen');
    expect(seen.values.every((n) => n > 2), isTrue, reason: '$seen');
  });
}

/// 무작위 시리즈 · 예외 · 고치기 하나.
class _Case {
  _Case(this.random) {
    var start = DateTime(2026, 1, 1 + _int(365));
    final rule = _rule(start);
    // 규칙에 안 맞는 시작(복원 자료)도 섞는다.
    if (_int(5) > 0) start = dayOf(rule.normalizeStart(start));
    final allDay = _int(4) == 0;
    final hour = 8 + _int(10);
    final span = _int(5) == 0 ? _int(3) : 0;
    series = ScheduleEvent(
      id: 'e',
      content: _content(start).copyWith(
        allDay: allDay,
        start: allDay
            ? start
            : DateTime(start.year, start.month, start.day, hour),
        end: allDay
            ? DateTime(start.year, start.month, start.day + span)
            : DateTime(start.year, start.month, start.day + span, hour + 2),
      ),
      rule: rule,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    first = dayNumber(start);
    final days = seriesDays(series, first, first + 500).take(40).toList();
    // 보이는 회차가 바닥나는 시리즈도 섞는다.
    final crowded = _int(3) == 0;
    for (final day in days) {
      switch (crowded ? _int(2) : _int(8)) {
        case 0:
          rows.add(_cancel(dayFromNumber(day)));
        case 1 when !crowded:
          rows.add(
            _override(
              dayFromNumber(day),
              shiftDays(
                series.content,
                day - first + (_int(2) == 0 ? 0 : _int(80) - 40),
              ).copyWith(title: '따로 $day'),
            ),
          );
      }
    }
    final cancelled = {
      for (final x in rows)
        if (x.cancelled) dayNumber(x.occurrenceDay),
    };
    final open = days.where((d) => !cancelled.contains(d)).toList();
    if (open.isEmpty) {
      rows.clear();
      open.add(days.first);
    }
    day = open[_int(4) == 0 ? 0 : _int(open.length)];
  }

  final Random random;
  late final ScheduleEvent series;
  late final int first;
  late final int day;
  final rows = <EventException>[];

  int _int(int max) => random.nextInt(max);

  Recurrence _rule(DateTime start) {
    final freq = _int(3) == 0 ? RecurFreq.daily : RecurFreq.values[_int(4)];
    final (until, count) = switch (_int(3)) {
      0 => (
        DateTime(start.year, start.month, start.day + 30 + _int(700)),
        null,
      ),
      1 => (null, 1 + _int(_int(2) == 0 ? 4 : 20)),
      _ => (null, null),
    };
    return Recurrence(
      freq: freq,
      interval: 1 + _int(4),
      weekdays: freq == RecurFreq.weekly
          ? {for (var n = _int(5); n > 0; n--) 1 + _int(7)}
          : const {},
      monthly: freq != RecurFreq.monthly
          ? null
          : switch (_int(5)) {
              0 => null,
              1 => const MonthlyBy.lastDay(),
              2 => MonthlyBy.nthWeekday(-1, 1 + _int(7)),
              3 => MonthlyBy.nthWeekday(1 + _int(4), 1 + _int(7)),
              _ => MonthlyBy.day(1 + _int(31)),
            },
      weekStart: 1 + _int(7),
      until: until,
      count: count,
    );
  }

  /// [e] 의 회차(지운 것은 null), 원래 날짜로.
  Map<int, EventContent?> _expand(
    _State state,
    String id, [
    int from = 0,
    int to = 40000,
  ]) {
    final e = state.events[id];
    if (e == null) return const {};
    final lo = max(from, first - 400);
    return {
      for (final d in seriesDays(e, lo, min(to, first + 1200)))
        d: _plain(occurrenceOn(e, state.rows, dayFromNumber(d))?.content),
    };
  }

  /// 종일의 시각을 뺀 것 — 자정이 없는 날(DST)을 거친 종일은 1시로 남기도 한다.
  EventContent? _plain(EventContent? c) => c != null && c.allDay
      ? c.copyWith(start: dayOf(c.start), end: dayOf(c.end))
      : c;

  int _total(ScheduleEvent e) => seriesDays(
    e,
    dayNumber(e.content.start),
    dayNumber(e.content.start) + 365 * 1500,
  ).length;

  /// 지우지 않은 회차가 있는지.
  bool _visible(_State state, String id) {
    final e = state.events[id];
    if (e == null || e.deletedAt != null) return false;
    final cancelled = {
      for (final x in state.rows)
        if (x.eventId == id && x.cancelled) dayNumber(x.occurrenceDay),
    };
    return seriesDays(
      e,
      dayNumber(e.content.start),
      dayNumber(e.content.start) + 365 * 1500,
    ).any((d) => !cancelled.contains(d));
  }

  bool _fits(ScheduleEvent e) =>
      e.rule?.normalizeStart(e.content.start) == null ||
      e.rule!.normalizeStart(e.content.start) == e.content.start;

  /// 고치고 확인한다. 밟은 갈래의 이름.
  String check({required String reason}) {
    var before = _State([series], rows);
    final o = occurrenceOn(series, rows, dayFromNumber(day))!;
    final opened = o.content;

    final kind = const [0, 1, 2, 3, 4, 4, 4, 4, 5, 6][_int(10)];
    final move = switch (kind) {
      2 => _int(81) - 40,
      4 when _int(2) == 0 => _int(21) - 10,
      _ => 0,
    };
    var edited = opened;
    Recurrence? rule = series.rule;
    switch (kind) {
      case 0: // 내용만
        edited = edited.copyWith(
          title: '새 제목',
          place: _int(2) == 0 ? '새 곳' : edited.place,
          reminders: _int(2) == 0 ? [600, 5, 5, 1, 2, 3, 4] : edited.reminders,
        );
      case 1: // 시각 · 길이
        edited = edited.copyWith(
          title: '새 제목',
          start: edited.allDay
              ? edited.start
              : addWall(edited.start, const Duration(minutes: 30)),
          end: addWall(edited.end, Duration(days: 1 + _int(2))),
        );
      case 2: // 날짜
        edited = shiftDays(edited, move).copyWith(title: '새 제목');
      case 3: // 종일
        final start = dayOf(edited.start);
        edited = edited.allDay
            ? edited.copyWith(
                allDay: false,
                start: DateTime(start.year, start.month, start.day, 9),
                end: DateTime(start.year, start.month, start.day, 10),
              )
            : edited.copyWith(allDay: true, start: start, end: start);
      case 4: // 반복
        while (rule == series.rule) {
          rule = _rule(dayFromNumber(day));
        }
        edited = shiftDays(edited, move);
        // 새 시작이 될 날을 지운 날로 만든다.
        if (_int(2) == 0) {
          for (final base in {day, first}) {
            final start = rule!.normalizeStart(dayFromNumber(base + move));
            final d = dayNumber(start) - move;
            if (d == day || !isSeriesDay(series, d)) continue;
            rows
              ..removeWhere((x) => dayNumber(x.occurrenceDay) == d)
              ..add(_cancel(dayFromNumber(d)));
          }
          before = _State([series], rows);
        }
      case 5: // 반복 안 함
        rule = null;
      case 6: // 지우기
        break;
    }
    final changed = changedFields(opened, edited);
    final ruleChanged = rule != series.rule;
    final timing =
        ruleChanged ||
        changed.intersection({
          EventField.start,
          EventField.end,
          EventField.allDay,
        }).isNotEmpty;
    final scopes = allowedScopes(
      series: series,
      occurrenceDay: dayFromNumber(day),
      isOverridden: o.overridden,
      changed: changed,
      ruleChanged: ruleChanged,
    ).toList();
    if (kind == 6) scopes.remove(EditScope.all);
    final scope = scopes[_int(scopes.length)];

    final r = kind == 6
        ? planSeriesDelete(
            series: series,
            exceptions: rows,
            occurrenceDay: dayFromNumber(day),
            scope: scope,
            now: _now,
          )
        : planSeriesEdit(
            series: series,
            exceptions: rows,
            occurrenceDay: dayFromNumber(day),
            opened: opened,
            edited: edited,
            openedRule: series.rule,
            editedRule: rule,
            scope: scope,
            newId: 'new',
            now: _now,
          );
    final after = before.apply(r);
    edited = edited.copyWith(reminders: normalizeReminders(edited.reminders));
    final why =
        '$reason: ${series.rule!.toRRule()} ${series.content.start} '
        '${dayFromNumber(day)} $scope 종류 $kind → $r';

    // 어느 회차도 가리키지 않는 예외가 없다.
    expect(after.orphans, isEmpty, reason: why);
    expect(
      {
        for (final x in r.upsertExceptions) (x.eventId, x.occurrenceDay),
      }.intersection(r.removeExceptions.toSet()),
      isEmpty,
      reason: why,
    );
    // 되돌리면 쓰기 전 그대로.
    final undone = after.apply(
      undoSeriesEdit(r, series: series, exceptions: rows),
    );
    expect(undone.events, before.events, reason: why);
    expect(undone.exceptions, before.exceptions, reason: why);
    // 쓰는 시작은 규칙에 맞는다 — 안 맞던 것을 옮기지 않은 때만 빼고.
    for (final e in r.upsertEvents) {
      final kept =
          e.id == 'e' && e.content.start.day == series.content.start.day;
      expect(
        _fits(e) ||
            kept && !_fits(series) && !(ruleChanged && scope == EditScope.all),
        isTrue,
        reason: why,
      );
      expect(e.content.end.isBefore(e.content.start), isFalse, reason: why);
    }
    // 고른 회차를 뺀 나머지(이후 모두면 앞부분)에 보이는 것이 있는지.
    final old = _expand(before, 'e');
    final cancelledDays = {
      for (final x in rows)
        if (x.cancelled) dayNumber(x.occurrenceDay),
    };
    final rest = scope == EditScope.following
        ? old.entries.any((o) => o.key < day && o.value != null)
        : seriesDays(
            series,
            first,
            first + 365 * 1500,
          ).any((d) => d != day && !cancelledDays.contains(d));
    final emptied = !rest && (kind == 6 || scope == EditScope.following);
    if (emptied && kind == 6) {
      // 휴지통에는 쓰기 전 그대로.
      expect(after.events, {
        'e': series.copyWith(deletedAt: _now),
      }, reason: why);
      expect(after.exceptions, before.exceptions, reason: why);
      return '$scope $kind 휴지통';
    } else if (emptied) {
      // 지우지 않았으니 휴지통 없이 치운다.
      expect(after.events.keys, ['new'], reason: why);
    } else {
      expect(after.events['e']!.deletedAt, isNull, reason: why);
    }
    expect(_visible(after, 'e') || _visible(after, 'new'), isTrue, reason: why);

    // 지운 회차는 남거나 센다.
    if (kind != 6) {
      final kept = after.rows.where((x) => x.cancelled);
      final front = emptied ? cancelledDays.where((d) => d < day).length : 0;
      expect(
        kept.length + front + r.droppedCancelled,
        cancelledDays.length,
        reason: why,
      );
    }

    // 이 일정만: 그 회차만 바뀐다.
    if (scope == EditScope.thisOne) {
      expect(_expand(after, 'e'), {
        ...old,
        day: kind == 6 ? null : _plain(edited),
      }, reason: why);
      return '$scope $kind';
    }

    // 이후 모두: 앞은 그대로이고, 원래 시리즈에 뒤가 남지 않는다.
    final from = scope == EditScope.following ? day : first;
    if (scope == EditScope.following) {
      expect(_expand(after, 'e'), {
        if (!emptied)
          for (final MapEntry(:key, :value) in old.entries)
            if (key < day) key: value,
      }, reason: why);
    }
    if (kind == 6) {
      expect(after.events.keys, ['e'], reason: why);
      return '$scope $kind';
    }

    final id = scope == EditScope.following ? 'new' : 'e';
    final event = after.events[id]!;
    final now = _expand(after, id);
    expect(event.deletedAt, isNull, reason: why);
    // 고친 회차의 날이 결과의 회차면 보인다.
    if (now.containsKey(day + move)) {
      expect(now[day + move], isNotNull, reason: why);
    }
    final overrides = {
      for (final x in rows)
        if (x.overrideContent != null) dayNumber(x.occurrenceDay),
    };
    if (timing) {
      expect(
        r.droppedOverrides,
        overrides.where((d) => d >= from).length,
        reason: why,
      );
    }

    // 횟수: 규칙을 바꾸지 않았으면 나눠도 · 옮겨도 전체 횟수는 그대로.
    if (!ruleChanged && series.rule!.count != null) {
      expect(
        [
          for (final e in after.events.values) _total(e),
          if (emptied) old.keys.where((d) => d < day).length,
        ].fold(0, (a, b) => a + b),
        _total(series),
        reason: why,
      );
    }

    EventContent fields(EventContent c) => c.copyWith(
      title: changed.contains(EventField.title) ? edited.title : c.title,
      place: changed.contains(EventField.place) ? edited.place : c.place,
      reminders: changed.contains(EventField.reminders)
          ? edited.reminders
          : c.reminders,
    );
    if (!timing) {
      // 내용만: 같은 날들에, 시리즈가 만든 회차와 고른 회차만 바뀐다.
      expect(r.droppedOverrides, 0, reason: why);
      expect(now, {
        for (final MapEntry(:key, :value) in old.entries)
          if (key >= from)
            key: value == null
                ? null
                : overrides.contains(key) && key != day
                ? value
                : fields(value),
      }, reason: why);
    } else if (!ruleChanged) {
      // 옮긴 회차는 고친 그대로 있다.
      if (_fits(series) || day != first || move == 0) {
        expect(now[day + move], _plain(edited), reason: why);
      }
      final image =
          move == 0 ||
          _fits(series) &&
              (series.rule!.freq == RecurFreq.daily ||
                  series.rule!.freq == RecurFreq.weekly);
      if (image) {
        final limit = first + 1200 - 40;
        expect(
          {
            for (final MapEntry(:key, :value) in now.entries)
              if (key < limit) key: value,
          },
          {
            for (final MapEntry(:key, :value) in old.entries)
              if (key >= from && key + move < limit)
                key + move: value == null
                    ? null
                    : _plain(shiftDays(edited, key - day)),
          },
          reason: why,
        );
      }
    } else if (rule == null) {
      expect((event.rule, event.rawRule), (null, null), reason: why);
      expect(now.values, hasLength(1), reason: why);
      final at = dayNumber(event.content.start);
      expect(at, scope == EditScope.following ? day : lessThanOrEqualTo(day));
      expect(old[at], isNotNull, reason: why);
    } else {
      expect(
        dayOf(event.content.start),
        dayOf(
          rule.normalizeStart(
            scope == EditScope.following
                ? edited.start
                : shiftDays(series.content, move).start,
          ),
        ),
        reason: why,
      );
      expect(event.rule!.copyWith(count: null), rule.copyWith(count: null));
      // 지운 날은 새 규칙에도 있는 날만. 고른 회차가 된 새 시작의 것과, 보이는 것이 남지 않으면
      // 모두 버린다.
      final at = dayNumber(event.content.start);
      final chosen = scope == EditScope.following || day == first;
      final stay = {
        for (final d in cancelledDays)
          if (d >= from && isSeriesDay(event, d + move)) d + move,
      };
      final hidden = chosen && stay.remove(at);
      final gone = seriesDays(event, at, at + 365 * 1500).every(stay.contains);
      if (chosen) expect(now[at], isNotNull, reason: why);
      expect(
        {
          for (final x in after.rows)
            if (x.eventId == id && x.cancelled) dayNumber(x.occurrenceDay),
        },
        gone ? <int>{} : stay,
        reason: why,
      );
      if (hidden) return '$scope $kind 새 시작${move == 0 ? '' : ' 옮김'}';
      if (gone) return '$scope $kind 지운 날 버림';
    }
    return '$scope $kind${emptied ? ' 앞 치움' : ''}';
  }
}

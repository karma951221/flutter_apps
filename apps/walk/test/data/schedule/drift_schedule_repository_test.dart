import 'dart:async';

import 'package:core/core.dart';
import 'package:drift/drift.dart' show OrderingTerm, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/schedule/database/schedule_database.dart';
import 'package:walk/data/schedule/drift_schedule_repository.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/domain/schedule/usecase/series_edit.dart';

class _FixedClock extends Clock {
  _FixedClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}

EventContent content({
  String categoryId = kDefaultCategoryId,
  bool allDay = false,
  DateTime? start,
  DateTime? end,
  List<int> reminders = const [10],
}) => EventContent(
  categoryId: categoryId,
  title: '회의',
  note: '메모',
  place: '강남',
  lat: 37.5,
  lng: 127.0,
  allDay: allDay,
  start: start ?? DateTime(2026, 11, 24, 19),
  end: end ?? DateTime(2026, 11, 24, 20),
  reminders: reminders,
);

ScheduleEvent ev(
  String id, {
  EventContent? c,
  Recurrence? rule,
  String? rawRule,
}) => ScheduleEvent(
  id: id,
  content: c ?? content(),
  rule: rule,
  rawRule: rawRule,
  createdAt: DateTime(2026, 11, 1, 9),
  updatedAt: DateTime(2026, 11, 2, 9),
);

EventException cancel(String id, DateTime day) => EventException(
  eventId: id,
  occurrenceDay: day,
  cancelled: true,
  updatedAt: DateTime(2026, 11, 3),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ScheduleDatabase db;
  late _FixedClock clock;
  late DriftScheduleRepository repo;
  late int changes;
  late StreamSubscription<void> sub;

  setUp(() {
    db = ScheduleDatabase(NativeDatabase.memory());
    clock = _FixedClock(DateTime(2026, 11, 25, 12));
    repo = DriftScheduleRepository(db, clock);
    changes = 0;
    sub = repo.changes.listen((_) => changes++);
  });
  tearDown(() async {
    await sub.cancel();
    repo.dispose();
    await db.close();
  });

  Future<int> settled() async {
    await Future<void>.delayed(Duration.zero);
    return changes;
  }

  group('읽을 수 없는 행', () {
    Future<void> corrupt(String table, String column, String id) =>
        db.customStatement(
          "UPDATE $table SET $column = '회의' WHERE "
          "${table == 'events' ? 'id' : 'event_id'} = '$id'",
        );

    for (final column in ['start_at', 'end_at', 'created_at', 'updated_at']) {
      test('일정 하나의 $column 이 깨져도 나머지를 읽는다 — 행은 건드리지 않는다', () async {
        await repo.save(ev('a'));
        await repo.save(ev('b'));
        await corrupt('events', column, 'a');
        expect([for (final e in await repo.events()) e.id], ['b']);
        expect(await db.select(db.events).get(), hasLength(2));
      });
    }

    test('휴지통 일정 하나의 deleted_at 이 깨져도 나머지를 읽는다', () async {
      await repo.save(ev('a'));
      await repo.save(ev('b'));
      await repo.trash('a');
      await repo.trash('b');
      await corrupt('events', 'deleted_at', 'a');
      expect([for (final e in await repo.events(deleted: true)) e.id], ['b']);
    });

    for (final column in ['occurrence_day', 'updated_at']) {
      test('따로 둔 회차 하나의 $column 이 깨져도 나머지를 읽는다', () async {
        await repo.putException(cancel('a', DateTime(2026, 12)));
        await repo.putException(cancel('b', DateTime(2026, 12)));
        await corrupt('exceptions', column, 'a');
        expect(await repo.exceptions(), {
          'b': [cancel('b', DateTime(2026, 12))],
        });
        expect(await db.select(db.exceptions).get(), hasLength(2));
      });
    }
  });

  test('저장 · 읽기 왕복, 시각은 벽시계 글로 들어간다', () async {
    await repo.save(ev('a'));
    final row = await db
        .customSelect('SELECT start_at, end_at, reminders FROM events')
        .getSingle();
    expect(row.read<String>('start_at'), '2026-11-24T19:00');
    expect(row.read<String>('end_at'), '2026-11-24T20:00');
    expect(row.read<String>('reminders'), '[10]');
    expect(await repo.event('a'), ev('a'));
    expect(await repo.events(), [ev('a')]);
    expect(await repo.event('none'), isNull);
  });

  test('종일 일정은 날짜 글로 들어가고 다시 읽힌다', () async {
    final e = ev(
      'd',
      c: content(
        allDay: true,
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 3),
        reminders: const [0, 1440],
      ),
    );
    await repo.save(e);
    final row = await db
        .customSelect('SELECT start_at, end_at FROM events')
        .getSingle();
    expect(row.read<String>('start_at'), '2026-12-01');
    expect(row.read<String>('end_at'), '2026-12-03');
    expect(await repo.event('d'), e);
  });

  test('같은 id 로 저장하면 덮어쓴다', () async {
    await repo.save(ev('a'));
    await repo.save(ev('a', c: content(reminders: const [5])));
    expect((await repo.events()).single.content.reminders, [5]);
  });

  test('반복 규칙 왕복, 읽을 수 없는 규칙은 원문 그대로 남는다', () async {
    final rule = Recurrence.tryParse('FREQ=WEEKLY;BYDAY=MO')!;
    await repo.save(ev('r', rule: rule));
    expect((await repo.event('r'))!.rule, rule);

    await db.customStatement(
      "UPDATE events SET rule = 'FREQ=SECONDLY;X=1' WHERE id = 'r'",
    );
    final broken = (await repo.event('r'))!;
    expect(broken.rule, isNull);
    expect(broken.rawRule, 'FREQ=SECONDLY;X=1');
    await repo.save(broken);
    final row = await db.customSelect('SELECT rule FROM events').getSingle();
    expect(row.read<String>('rule'), 'FREQ=SECONDLY;X=1');
  });

  test('알림은 정규화해 읽고 깨진 글은 빈 목록', () async {
    await repo.save(
      ev('a', c: content(reminders: const [60, 10, 10, 5, 1, 2, 3])),
    );
    final row = await db
        .customSelect('SELECT reminders FROM events')
        .getSingle();
    expect(row.read<String>('reminders'), '[1,2,3,5,10]');

    await db.customStatement("UPDATE events SET reminders = '[30,10,10]'");
    expect((await repo.event('a'))!.content.reminders, [10, 30]);
    await db.customStatement("UPDATE events SET reminders = 'oops'");
    expect((await repo.event('a'))!.content.reminders, isEmpty);
    await db.customStatement("UPDATE events SET reminders = '[1,2,3,4,5,6,7]'");
    expect((await repo.event('a'))!.content.reminders, [1, 2, 3, 4, 5]);
  });

  test('trash 하면 목록에서 빠지고 휴지통에 보이며 restore 로 돌아온다', () async {
    await repo.save(ev('a'));
    await repo.trash('a');
    expect(await repo.events(), isEmpty);
    final trashed = await repo.events(deleted: true);
    expect(trashed.single.deletedAt, DateTime(2026, 11, 25, 12));

    await repo.restore('a');
    expect(await repo.events(deleted: true), isEmpty);
    expect((await repo.events()).single.deletedAt, isNull);
  });

  test('이미 휴지통에 있는 일정을 또 지워도 30일 시계는 처음 지운 때부터다', () async {
    await repo.save(ev('a'));
    await repo.trash('a');
    final before = await settled();
    clock.value = DateTime(2026, 12, 20, 12);
    await repo.trash('a');
    expect((await repo.event('a'))!.deletedAt, DateTime(2026, 11, 25, 12));
    expect(await settled(), before);

    // 되살렸다 다시 지우면 새로 센다.
    await repo.restore('a');
    await repo.trash('a');
    expect((await repo.event('a'))!.deletedAt, DateTime(2026, 12, 20, 12));
  });

  test('deletePermanently — 일정과 예외를 함께, 변경은 한 번', () async {
    for (final id in ['a', 'b']) {
      await repo.save(ev(id));
      await repo.putException(id.cancelled(DateTime(2026, 11, 24)));
      await repo.trash(id);
    }
    final before = await settled();

    await repo.deletePermanently('a');

    expect(await repo.event('a'), isNull);
    expect((await repo.exceptions()).keys, ['b']);
    expect(await settled(), before + 1);
  });

  test('deletePermanently 는 휴지통 밖의 일정(되살린 것)을 지우지 않는다', () async {
    await repo.save(ev('a'));
    await repo.putException('a'.cancelled(DateTime(2026, 11, 24)));
    final before = await settled();

    await repo.deletePermanently('a');
    await repo.deletePermanently('none');

    expect(await repo.event('a'), isNotNull);
    expect((await repo.exceptions()).keys, ['a']);
    expect(await settled(), before);
  });

  test('purgeTrash: 29일은 남기고 31일은 예외까지 지운다', () async {
    final now = DateTime(2026, 12, 31, 12);
    await repo.save(ev('keep'));
    await repo.save(ev('old'));
    await repo.save(ev('new'));
    await repo.save(ev('live'));
    await repo.putException('old'.cancelled(DateTime(2026, 11, 24)));
    await repo.putException('new'.cancelled(DateTime(2026, 11, 24)));
    await repo.putException('live'.cancelled(DateTime(2026, 11, 24)));

    clock.value = now.subtract(const Duration(days: 31));
    await repo.trash('old');
    clock.value = now.subtract(const Duration(days: 29));
    await repo.trash('new');

    expect(await repo.purgeTrash(now), 1);
    expect(await repo.event('old'), isNull);
    expect(await repo.event('new'), isNotNull);
    final ex = await repo.exceptions();
    expect(ex.keys, unorderedEquals(['new', 'live']));
    expect(await repo.purgeTrash(now), 0);
  });

  test('예외 저장 · 읽기 · 지우기, 취소는 내용을 비운다', () async {
    await repo.save(ev('a'));
    final moved = EventException(
      eventId: 'a',
      occurrenceDay: DateTime(2026, 11, 24),
      cancelled: false,
      overrideContent: content(
        start: DateTime(2026, 11, 25, 8),
        end: DateTime(2026, 11, 25, 9),
      ),
      updatedAt: DateTime(2026, 11, 3, 10),
    );
    await repo.putException(moved);
    await repo.putException(cancel('a', DateTime(2026, 12, 1)));
    final row = await db
        .customSelect(
          "SELECT occurrence_day, start_at FROM exceptions ORDER BY occurrence_day",
        )
        .get();
    expect(row.first.read<String>('occurrence_day'), '2026-11-24');
    expect(row.first.read<String>('start_at'), '2026-11-25T08:00');
    expect(row.last.read<String?>('start_at'), isNull);

    final ex = (await repo.exceptions())['a']!;
    expect(ex, [moved, cancel('a', DateTime(2026, 12, 1))]);

    await repo.removeException('a', DateTime(2026, 11, 24));
    expect((await repo.exceptions())['a'], [
      cancel('a', DateTime(2026, 12, 1)),
    ]);
  });

  test('기본 분류는 지울 수 없다', () async {
    await expectLater(
      repo.deleteCategory(kDefaultCategoryId),
      throwsStateError,
    );
    expect(await repo.categories(), hasLength(1));
  });

  test('saveCategory — 기본 표시는 저장된 것을 지키고, 새 분류는 기본이 될 수 없다', () async {
    final defaults = (await repo.categories()).single;
    await repo.saveCategory(defaults.copyWith(name: '집', isDefault: false));
    var saved = (await repo.categories()).single;
    expect(saved.name, '집');
    expect(saved.isDefault, isTrue);

    const work = EventCategory(
      id: 'work',
      name: '일',
      color: 3,
      visible: true,
      sort: 1,
      isDefault: true,
    );
    await repo.saveCategory(work);
    await repo.saveCategory(work.copyWith(color: 5));
    saved = (await repo.categories()).last;
    expect(saved.color, 5);
    expect(saved.isDefault, isFalse);
  });

  test('분류를 지우면 휴지통의 일정도 기본 분류로', () async {
    await repo.saveCategory(
      const EventCategory(
        id: 'work',
        name: '일',
        color: 3,
        visible: true,
        sort: 1,
        isDefault: false,
      ),
    );
    await repo.save(ev('a', c: content(categoryId: 'work')));
    await repo.trash('a');
    await repo.deleteCategory('work');
    await repo.restore('a');
    expect((await repo.event('a'))!.content.categoryId, kDefaultCategoryId);
  });

  test('분류를 지우면 일정과 따로 고친 회차가 기본 분류로 옮겨진다', () async {
    const work = EventCategory(
      id: 'work',
      name: '일',
      color: 3,
      visible: true,
      sort: 1,
      isDefault: false,
    );
    await repo.saveCategory(work);
    expect(await repo.categories(), hasLength(2));
    await repo.save(ev('a', c: content(categoryId: 'work')));
    await repo.save(ev('b'));
    await repo.putException(
      EventException(
        eventId: 'a',
        occurrenceDay: DateTime(2026, 11, 24),
        cancelled: false,
        overrideContent: content(categoryId: 'work'),
        updatedAt: DateTime(2026, 11, 3),
      ),
    );
    final before = await settled();

    await repo.deleteCategory('work');

    expect((await repo.categories()).single.id, kDefaultCategoryId);
    expect((await repo.event('a'))!.content.categoryId, kDefaultCategoryId);
    final x = (await repo.exceptions())['a']!.single;
    expect(x.overrideContent!.categoryId, kDefaultCategoryId);
    expect(await settled(), before + 1);
  });

  group('applySeriesEdit', () {
    final day = DateTime(2026, 11, 24);
    const weekly = Recurrence(
      freq: RecurFreq.weekly,
      weekdays: {DateTime.tuesday},
    );
    EventException override(String id, DateTime day) => EventException(
      eventId: id,
      occurrenceDay: day,
      cancelled: false,
      overrideContent: content(),
      updatedAt: DateTime(2026, 11, 3),
    );

    test('나누기를 한 번에 — changes 는 한 번', () async {
      final series = ev('a', rule: weekly);
      await repo.save(series);
      await repo.putException(cancel('a', DateTime(2026, 12)));
      await repo.putException(override('a', DateTime(2026, 12, 8)));
      await repo.putException(cancel('other', day));
      final before = await settled();

      final ended = series.copyWith(
        rule: weekly.copyWith(until: DateTime(2026, 11, 23)),
      );
      final split = ev('new', rule: weekly);
      await repo.applySeriesEdit(
        SeriesEditResult(
          upsertEvents: [ended, split],
          upsertExceptions: [cancel('new', DateTime(2026, 12))],
          removeExceptions: [
            ('a', DateTime(2026, 12)),
            ('a', DateTime(2026, 12, 8)),
          ],
        ),
      );

      expect(await settled(), before + 1);
      expect(await repo.event('a'), ended);
      expect(await repo.event('new'), split);
      expect(await repo.exceptions(), {
        'other': [cancel('other', day)],
        'new': [cancel('new', DateTime(2026, 12))],
      });
    });

    test('따로 고친 회차를 지우면 내용이 남지 않는다', () async {
      await repo.putException(override('a', day));
      await repo.applySeriesEdit(
        SeriesEditResult(upsertExceptions: [cancel('a', day)]),
      );
      expect((await repo.exceptions())['a'], [cancel('a', day)]);
    });

    test('빼는 것이 먼저, 넣는 것이 나중 — 일정은 예외까지 뺀다', () async {
      await repo.save(ev('a', rule: weekly));
      await repo.save(ev('new', rule: weekly));
      await repo.putException(cancel('new', day));
      await repo.putException(override('a', day));
      await repo.applySeriesEdit(
        SeriesEditResult(
          upsertExceptions: [cancel('a', day)],
          removeExceptions: [('a', day)],
          removeEvents: ['new'],
        ),
      );
      expect(await repo.event('new'), isNull);
      expect(await repo.exceptions(), {
        'a': [cancel('a', day)],
      });
    });

    test('하나라도 실패하면 아무것도 쓰지 않고 알리지 않는다', () async {
      final series = ev('a', rule: weekly);
      await repo.save(series);
      await repo.putException(cancel('a', day));
      final before = await settled();
      await db.customStatement(
        'CREATE TRIGGER fail BEFORE INSERT ON exceptions '
        "BEGIN SELECT RAISE(ABORT, 'no'); END",
      );

      await expectLater(
        repo.applySeriesEdit(
          SeriesEditResult(
            upsertEvents: [ev('a'), ev('new')],
            upsertExceptions: [cancel('new', day)],
            removeExceptions: [('a', day)],
          ),
        ),
        throwsA(anything),
      );

      expect(await settled(), before);
      expect(await repo.event('a'), series);
      expect(await repo.event('new'), isNull);
      expect((await repo.exceptions())['a'], [cancel('a', day)]);
    });
  });

  group('editSeries', () {
    final day = DateTime(2026, 11, 24);
    final series = ev(
      'a',
      rule: const Recurrence(
        freq: RecurFreq.weekly,
        weekdays: {DateTime.tuesday},
      ),
    );

    test('지금 저장된 것으로 계획해 쓰고 쓴 것을 준다 — changes 는 한 번', () async {
      await repo.save(series);
      await repo.putException(cancel('a', day));
      await repo.putException(cancel('other', day));
      final before = await settled();
      final plan = SeriesEditResult(
        upsertExceptions: [cancel('a', DateTime(2026, 12))],
      );
      (ScheduleEvent, List<EventException>)? seen;
      final r = await repo.editSeries('a', (s, xs) {
        seen = (s, xs);
        return plan;
      });
      expect(r, plan);
      expect(seen!.$1, series);
      expect(seen!.$2, [cancel('a', day)]);
      expect(await settled(), before + 1);
      expect((await repo.exceptions())['a'], hasLength(2));
    });

    test('원래 일정을 치우고 새로 나눈 것을 되돌리면 행이 그대로', () async {
      await repo.save(series);
      await repo.putException(cancel('a', day));
      await repo.putException(cancel('a', DateTime(2026, 12)));
      await repo.putException(
        EventException(
          eventId: 'a',
          occurrenceDay: DateTime(2026, 12, 8),
          cancelled: false,
          overrideContent: content(),
          updatedAt: DateTime(2026, 11, 3),
        ),
      );
      Future<(List<EventRow>, List<ExceptionRow>)> rows() async => (
        await db.select(db.events).get(),
        await (db.select(
          db.exceptions,
        )..orderBy([(x) => OrderingTerm.asc(x.occurrenceDay)])).get(),
      );
      final before = await rows();
      late SeriesEditResult undo;
      await repo.editSeries('a', (s, xs) {
        final r = planSeriesEdit(
          series: s,
          exceptions: xs,
          occurrenceDay: DateTime(2026, 12, 15),
          opened: content(
            start: DateTime(2026, 12, 15, 19),
            end: DateTime(2026, 12, 15, 20),
          ),
          edited: content(
            start: DateTime(2026, 12, 16, 19),
            end: DateTime(2026, 12, 16, 20),
          ),
          openedRule: s.rule,
          editedRule: s.rule,
          scope: EditScope.following,
          newId: 'new',
          now: DateTime(2026, 11, 25, 12),
        );
        undo = undoSeriesEdit(r, series: s, exceptions: xs);
        return r;
      });
      expect(await repo.event('new'), isNotNull);
      await repo.applySeriesEdit(undo);
      final after = await rows();
      expect(after.$1, before.$1);
      expect(after.$2, before.$2);

      // 앞에 보이는 것이 없을 때(모두 지운 날)는 원래 일정을 예외까지 치운다.
      await repo.putException(cancel('a', DateTime(2026, 12, 8)));
      final hidden = await rows();
      await repo.editSeries('a', (s, xs) {
        final r = planSeriesEdit(
          series: s,
          exceptions: xs,
          occurrenceDay: DateTime(2026, 12, 15),
          opened: content(),
          edited: content().copyWith(title: '새 제목'),
          openedRule: s.rule,
          editedRule: s.rule,
          scope: EditScope.following,
          newId: 'new',
          now: DateTime(2026, 11, 25, 12),
        );
        undo = undoSeriesEdit(r, series: s, exceptions: xs);
        return r;
      });
      expect(await repo.event('a'), isNull);
      expect((await repo.exceptions())['a'], isNull);
      await repo.applySeriesEdit(undo);
      final restored = await rows();
      expect(restored.$1, hidden.$1);
      expect(restored.$2, hidden.$2);
    });

    group('undo', () {
      /// 초까지 있는 시각 — 저장하면 분까지만 남는다.
      final now = DateTime(2026, 11, 25, 12, 34, 56);
      late AppliedSeriesEdit edit;

      setUp(() async {
        await repo.save(series);
        await repo.putException(cancel('a', DateTime(2026, 12, 8)));
        await repo.editSeries('a', (s, xs) {
          final applied = planSeriesEdit(
            series: s,
            exceptions: xs,
            occurrenceDay: DateTime(2026, 12, 15),
            opened: content(
              start: DateTime(2026, 12, 15, 19),
              end: DateTime(2026, 12, 15, 20),
            ),
            edited: content(
              start: DateTime(2026, 12, 15, 21),
              end: DateTime(2026, 12, 15, 22),
            ).copyWith(title: '새 제목', reminders: [60, 0]),
            openedRule: s.rule,
            editedRule: s.rule,
            scope: EditScope.following,
            newId: 'new',
            now: now,
          );
          edit = (
            applied: applied,
            undo: undoSeriesEdit(applied, series: s, exceptions: xs),
            before: s,
          );
          return applied;
        });
      });

      test('그대로면 되돌리고 한 번 알린다', () async {
        final before = await settled();
        expect(await repo.undo(edit), isTrue);
        expect(await settled(), before + 1);
        expect(await repo.events(), [series]);
        // 두 번은 안 된다.
        expect(await repo.undo(edit), isFalse);
        expect(await repo.events(), [series]);
      });

      test('새 시리즈를 고쳤거나 회차를 지웠으면 쓰지 않는다', () async {
        await repo.putException(cancel('new', DateTime(2026, 12, 22)));
        final before = await settled();
        expect(await repo.undo(edit), isFalse);
        expect(await settled(), before);
        expect(await repo.event('new'), isNotNull);

        await repo.removeException('new', DateTime(2026, 12, 22));
        final event = (await repo.event('new'))!;
        await repo.save(
          event.copyWith(content: event.content.copyWith(title: '더 새 제목')),
        );
        expect(await repo.undo(edit), isFalse);
        expect((await repo.event('new'))!.content.title, '더 새 제목');
      });

      test('원래 시리즈가 휴지통에 들어갔으면 되살리지 않는다', () async {
        await repo.trash('a');
        expect(await repo.undo(edit), isFalse);
        expect((await repo.event('a'))!.deletedAt, isNotNull);
      });

      test('지우기도 되돌린다 — 휴지통에 들어간 시리즈까지', () async {
        await repo.undo(edit);
        for (final (scope, day) in [
          (EditScope.thisOne, DateTime(2026, 12)),
          (EditScope.following, DateTime(2026, 12)),
          (EditScope.following, DateTime(2026, 11, 24)),
        ]) {
          await repo.editSeries('a', (s, xs) {
            final applied =
                scope == EditScope.following && day == dayOf(s.content.start)
                ? SeriesEditResult(upsertEvents: [s.copyWith(deletedAt: now)])
                : planSeriesDelete(
                    series: s,
                    exceptions: xs,
                    occurrenceDay: day,
                    scope: scope,
                    now: now,
                  );
            edit = (
              applied: applied,
              undo: undoSeriesEdit(applied, series: s, exceptions: xs),
              before: s,
            );
            return applied;
          });
          expect(await repo.undo(edit), isTrue, reason: '$scope $day');
          expect(await repo.events(), [series]);
          expect((await repo.exceptions())['a'], [
            cancel('a', DateTime(2026, 12, 8)),
          ]);
        }
      });
    });

    test('일정이 없거나 휴지통이면 계획하지 않고 null', () async {
      await repo.save(series);
      await repo.trash('a');
      final before = await settled();
      for (final id in ['a', 'none']) {
        final r = await repo.editSeries(
          id,
          (s, _) => SeriesEditResult(upsertEvents: [s]),
        );
        expect(r, isNull);
      }
      expect((await repo.event('a'))!.deletedAt, isNotNull);
      expect(await settled(), before);
    });

    test('계획이 null 이거나 비었으면 쓰지 않는다', () async {
      await repo.save(series);
      final before = await settled();
      expect(await repo.editSeries('a', (_, _) => null), isNull);
      expect(
        await repo.editSeries('a', (_, _) => const SeriesEditResult()),
        const SeriesEditResult(),
      );
      expect(await settled(), before);
    });

    test('계획 중에 던지면 쓰지 않고 그대로 올린다', () async {
      await repo.save(series);
      final before = await settled();
      await expectLater(
        repo.editSeries('a', (_, _) => throw ArgumentError('scope')),
        throwsArgumentError,
      );
      expect(await settled(), before);
    });

    test('같은 때의 다른 쓰기와 섞이지 않는다 — 앞선 지우기를 보고 되살리지 않는다', () async {
      await repo.save(series);
      final trash = repo.trash('a');
      final edit = repo.editSeries(
        'a',
        (s, _) => SeriesEditResult(upsertEvents: [s]),
      );
      await trash;
      expect(await edit, isNull);
      expect((await repo.event('a'))!.deletedAt, isNotNull);
    });
  });

  test('changes 는 쓰기마다 한 번', () async {
    Future<void> expectOne(Future<void> Function() write) async {
      final before = await settled();
      await write();
      expect(await settled(), before + 1);
    }

    await expectOne(() => repo.save(ev('a')));
    await expectOne(
      () => repo.putException(cancel('a', DateTime(2026, 11, 24))),
    );
    await expectOne(() => repo.removeException('a', DateTime(2026, 11, 24)));
    await expectOne(() => repo.trash('a'));
    await expectOne(() => repo.restore('a'));
    await expectOne(
      () => repo.saveCategory(
        const EventCategory(
          id: 'c',
          name: 'c',
          color: 1,
          visible: false,
          sort: 2,
          isDefault: false,
        ),
      ),
    );
    await expectOne(() => repo.deleteCategory('c'));
  });

  test('dispose 하면 changes 가 닫힌다', () async {
    final done = Completer<void>();
    final s = repo.changes.listen((_) {}, onDone: done.complete);
    repo.dispose();
    await done.future.timeout(const Duration(seconds: 1));
    await s.cancel();
  });
}

extension on String {
  EventException cancelled(DateTime day) => cancel(this, day);
}

import 'dart:async';

import 'package:core/core.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/schedule/database/schedule_database.dart';
import 'package:walk/data/schedule/drift_schedule_repository.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';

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

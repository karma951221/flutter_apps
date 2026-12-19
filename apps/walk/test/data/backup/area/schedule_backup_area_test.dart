import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/backup/area/drift_rows.dart';
import 'package:walk/data/backup/area/schedule_backup_area.dart';
import 'package:walk/data/schedule/database/schedule_database.dart';
import 'package:walk/data/schedule/prefs_schedule_preferences.dart';
import 'package:walk/domain/backup/backup_area_id.dart';
import 'package:walk/domain/backup/backup_failure.dart';
import 'package:walk/domain/backup/restore_notice.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';

Future<BackupFailure?> _failureOf(Future<void> Function() body) async {
  try {
    await body();
  } on BackupException catch (e) {
    return e.failure;
  }
  return null;
}

Future<void> _event(
  ScheduleDatabase db,
  String id, {
  String start = '2026-11-25T09:00',
  String end = '2026-11-25T10:00',
  String? deletedAt,
}) => db
    .into(db.events)
    .insert(
      EventsCompanion.insert(
        id: id,
        categoryId: 'work',
        title: '회의 $id',
        note: '메모',
        place: '회사',
        allDay: false,
        startAt: start,
        endAt: end,
        reminders: '[10]',
        createdAt: '2026-11-20T08:00',
        updatedAt: '2026-11-20T08:00',
        lat: const Value(37.5),
        lng: const Value(127.0),
        rule: const Value('FREQ=WEEKLY'),
        deletedAt: Value(deletedAt),
      ),
    );

Future<void> _exception(
  ScheduleDatabase db,
  String eventId, {
  String day = '2026-12-02',
}) => db
    .into(db.exceptions)
    .insert(
      ExceptionsCompanion.insert(
        eventId: eventId,
        occurrenceDay: day,
        cancelled: false,
        updatedAt: '2026-11-21T08:00',
        title: const Value('옮긴 회의'),
        startAt: const Value('2026-12-02T11:00'),
        endAt: const Value('2026-12-02T12:00'),
      ),
    );

Future<void> _category(ScheduleDatabase db) => db
    .into(db.categories)
    .insert(
      CategoriesCompanion.insert(
        id: 'work',
        name: '일',
        color: 3,
        sort: 1,
        visible: const Value(false),
      ),
    );

Future<void> _todo(
  ScheduleDatabase db,
  String id, {
  String? due = '2026-12-07',
  String? doneAt,
  String createdAt = '2026-12-06T09:00',
}) => db
    .into(db.todos)
    .insert(
      TodosCompanion.insert(
        id: id,
        title: '보고서 $id',
        note: '메모',
        sort: 1,
        createdAt: createdAt,
        updatedAt: '2026-12-06T09:00',
        due: Value(due),
        doneAt: Value(doneAt),
      ),
    );

Future<void> _seed(ScheduleDatabase db) async {
  await _category(db);
  await _event(db, 'e1');
  await _event(db, 'e2', deletedAt: '2026-11-24T08:00');
  await _exception(db, 'e1');
  await _todo(db, 't1');
  await _todo(db, 't2', due: null, doneAt: '2026-12-06T10:00');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late Directory staging;
  late ScheduleDatabase a;
  late ScheduleDatabase b;
  late SharedPreferences prefsA;
  late SharedPreferences prefsB;
  late int resyncs;
  Object? resyncError;

  ScheduleBackupArea area(ScheduleDatabase db, SharedPreferences prefs) =>
      ScheduleBackupArea(db, prefs, () async {
        resyncs++;
        if (resyncError != null) throw resyncError!;
      });

  setUp(() async {
    resyncs = 0;
    resyncError = null;
    tmp = Directory.systemTemp.createTempSync('schedule_backup_area_test');
    staging = Directory('${tmp.path}/staging')..createSync();
    a = ScheduleDatabase(NativeDatabase.memory());
    b = ScheduleDatabase(NativeDatabase.memory());
    SharedPreferences.setMockInitialValues({});
    prefsA = await SharedPreferences.getInstance();
    SharedPreferences.setMockInitialValues({});
    prefsB = await SharedPreferences.getInstance();
  });

  tearDown(() async {
    await a.close();
    await b.close();
    tmp.deleteSync(recursive: true);
  });

  test(
    'identity: after location, selected by default, schema is the db version',
    () {
      final subject = area(a, prefsA);
      expect(subject.id, BackupAreaId.schedule);
      // 번역(2026-12-18)이 뒤에 붙었다.
      expect(
        BackupAreaId.values.indexOf(BackupAreaId.schedule),
        BackupAreaId.values.indexOf(BackupAreaId.location) + 1,
      );
      expect(BackupAreaId.schedule.defaultSelected, isTrue);
      expect(subject.schema, {'schedule': a.schemaVersion});
    },
  );

  test(
    'round trip: events, exceptions, categories and settings match',
    () async {
      await _seed(a);
      await prefsA.setInt(PrefsSchedulePreferences.weekStartKey, 1);
      await prefsA.setInt(
        PrefsSchedulePreferences.timedReminderKey,
        PrefsSchedulePreferences.noneValue,
      );
      await prefsA.setInt(PrefsSchedulePreferences.allDayReminderKey, 1440);
      await prefsA.setInt(PrefsSchedulePreferences.allDayMinuteKey, 480);
      await prefsA.setString(PrefsSchedulePreferences.lastViewKey, 'week');
      final areaA = area(a, prefsA);

      final counts = await areaA.export(staging);
      expect(counts, {'events': 2, 'categories': 2, 'todos': 2});
      expect(await areaA.counts(), counts);

      await _event(b, 'old');
      await prefsB.setInt(PrefsSchedulePreferences.weekStartKey, 7);
      final areaB = area(b, prefsB);
      await areaB.validate(staging);
      await areaB.replace(staging);

      for (final t in a.allTables) {
        expect(
          await dumpTable(b, t),
          await dumpTable(a, t),
          reason: t.actualTableName,
        );
      }
      for (final k in [
        PrefsSchedulePreferences.weekStartKey,
        PrefsSchedulePreferences.timedReminderKey,
        PrefsSchedulePreferences.allDayReminderKey,
        PrefsSchedulePreferences.allDayMinuteKey,
        PrefsSchedulePreferences.lastViewKey,
      ]) {
        expect(prefsB.get(k), prefsA.get(k), reason: k);
      }
    },
  );

  test('a backup without todos (schema 1) restores with no todos', () async {
    await _seed(a);
    final areaA = area(a, prefsA);
    await areaA.export(staging);
    final file = File('${staging.path}/schedule/data.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    json.remove('todos');
    file.writeAsStringSync(jsonEncode(json));
    await _todo(b, 'old');

    final areaB = area(b, prefsB);
    await areaB.validate(staging);
    await areaB.replace(staging);

    expect(await b.select(b.todos).get(), isEmpty);
    expect(await b.select(b.events).get(), hasLength(2));
  });

  test('replace keeps the default category when the backup lacks it', () async {
    await _category(a);
    await a.customStatement('DELETE FROM categories WHERE id = ?', [
      kDefaultCategoryId,
    ]);
    final areaA = area(a, prefsA);
    await areaA.export(staging);

    await area(b, prefsB).replace(staging);

    final ids = [for (final c in await b.select(b.categories).get()) c.id];
    expect(ids, containsAll([kDefaultCategoryId, 'work']));
  });

  test('replace wipes settings the backup does not have', () async {
    await area(a, prefsA).export(staging);
    await prefsB.setInt(PrefsSchedulePreferences.weekStartKey, 1);

    await area(b, prefsB).replace(staging);

    expect(prefsB.containsKey(PrefsSchedulePreferences.weekStartKey), isFalse);
  });

  group('validate rejects', () {
    Future<void> writeData(Map<String, Object?> data) => File(
      '${staging.path}/schedule/data.json',
    ).writeAsString(jsonEncode(data));

    Future<Map<String, Object?>> exported() async {
      await _seed(a);
      await area(a, prefsA).export(staging);
      return jsonDecode(
            await File('${staging.path}/schedule/data.json').readAsString(),
          )
          as Map<String, Object?>;
    }

    Future<BackupFailure?> validate() =>
        _failureOf(() => area(b, prefsB).validate(staging));

    test('a missing file', () async {
      Directory('${staging.path}/schedule').createSync();
      expect(await validate(), BackupFailure.integrity);
    });

    test('broken json', () async {
      Directory('${staging.path}/schedule').createSync();
      await File('${staging.path}/schedule/data.json').writeAsString('{');
      expect(await validate(), BackupFailure.integrity);
    });

    test('a table that is not a list', () async {
      final data = await exported();
      await writeData({...data, 'events': 3});
      expect(await validate(), BackupFailure.integrity);
    });

    test('broken settings', () async {
      await exported();
      await File(
        '${staging.path}/schedule/settings.json',
      ).writeAsString('{"walk.schedule.weekStart":{"type":"int"}}');
      expect(await validate(), BackupFailure.integrity);
    });

    for (final (column, value) in [
      ('start_at', 'tomorrow'),
      ('end_at', '2026-02-31T10:00'),
      ('start_at', null),
      ('created_at', 'yesterday'),
      ('created_at', null),
      ('updated_at', '2026-11-25 10:00'),
      ('updated_at', null),
      ('deleted_at', 'x'),
    ]) {
      test('an event whose $column is $value', () async {
        final data = await exported();
        final events = (data['events']! as List).cast<Map<String, Object?>>();
        await writeData({
          ...data,
          'events': [
            {...events.first, column: value},
            ...events.skip(1),
          ],
        });
        expect(await validate(), BackupFailure.integrity);
      });
    }

    for (final (column, value) in [
      ('due', 'next week'),
      ('done_at', '2026-13-01T10:00'),
      ('created_at', null),
    ]) {
      test('a todo whose $column is $value', () async {
        final data = await exported();
        final rows = (data['todos']! as List).cast<Map<String, Object?>>();
        await writeData({
          ...data,
          'todos': [
            {...rows.first, column: value},
            ...rows.skip(1),
          ],
        });
        expect(await validate(), BackupFailure.integrity);
      });
    }

    test('an exception whose occurrence_day cannot be read', () async {
      final data = await exported();
      final rows = (data['exceptions']! as List).cast<Map<String, Object?>>();
      await writeData({
        ...data,
        'exceptions': [
          {...rows.first, 'occurrence_day': '2026/12/02'},
        ],
      });
      expect(await validate(), BackupFailure.integrity);
    });

    test('an exception whose start_at cannot be read', () async {
      final data = await exported();
      final rows = (data['exceptions']! as List).cast<Map<String, Object?>>();
      await writeData({
        ...data,
        'exceptions': [
          {...rows.first, 'start_at': 'x'},
        ],
      });
      expect(await validate(), BackupFailure.integrity);
    });

    for (final value in ['x', null]) {
      test('an exception whose updated_at is $value', () async {
        final data = await exported();
        final rows = (data['exceptions']! as List).cast<Map<String, Object?>>();
        await writeData({
          ...data,
          'exceptions': [
            {...rows.first, 'updated_at': value},
          ],
        });
        expect(await validate(), BackupFailure.integrity);
      });
    }

    test('but accepts an event that is not in the trash', () async {
      final data = await exported();
      final events = (data['events']! as List).cast<Map<String, Object?>>();
      await writeData({
        ...data,
        'events': [
          for (final e in events) {...e, 'deleted_at': null},
        ],
      });
      expect(await validate(), isNull);
    });

    test('and accepts the untouched export', () async {
      await exported();
      expect(await validate(), isNull);
    });
  });

  group('afterRestore', () {
    test('calls the resync once and reports nothing', () async {
      expect(await area(b, prefsB).afterRestore(), isEmpty);
      expect(resyncs, 1);
    });

    test('reports a failed resync', () async {
      resyncError = StateError('channel');
      expect(await area(b, prefsB).afterRestore(), {
        RestoreNotice.scheduleReminderResyncFailed,
      });
      expect(resyncs, 1);
    });
  });
}

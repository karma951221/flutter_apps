import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/schedule/database/schedule_database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('schemaVersion 은 2', () {
    final db = ScheduleDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, 2);
  });

  test('스키마 1 → 2: 일정은 남고 빈 할 일 표가 생긴다', () async {
    final dir = Directory.systemTemp.createTempSync('schedule_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/schedule.sqlite');
    // 스키마 1 의 모양 — 지금 만든 것에서 할 일 표를 뺀다.
    final first = ScheduleDatabase(NativeDatabase(file));
    await first.customStatement('DROP TABLE todos');
    await first.customStatement(
      'INSERT INTO events (id, category_id, title, note, place, all_day, '
      'start_at, end_at, reminders, created_at, updated_at) VALUES '
      "('e1', 'default', '회의', '', '', 0, '2026-12-06T10:00', "
      "'2026-12-06T11:00', '[]', '2026-12-01T00:00', '2026-12-01T00:00')",
    );
    await first.customStatement('PRAGMA user_version = 1');
    await first.close();

    final db = ScheduleDatabase(NativeDatabase(file));
    addTearDown(db.close);

    expect(await db.select(db.events).get(), hasLength(1));
    expect(await db.select(db.todos).get(), isEmpty);
  });
}

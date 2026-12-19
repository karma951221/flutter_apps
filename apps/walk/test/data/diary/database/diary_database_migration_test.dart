import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/diary/database/diary_database.dart';
import 'package:walk/data/diary/database/diary_mapper.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final fixed = DateTime(2026, 12, 16, 9);

  test('schemaVersion 은 3', () {
    final db = DiaryDatabase(NativeDatabase.memory(), now: () => fixed);
    addTearDown(db.close);
    expect(db.schemaVersion, 3);
  });

  test('스키마 1 → 2: 스토리 · 기록은 남고 auto_created 열이 생긴다(예전 행은 자동 아님)', () async {
    final dir = Directory.systemTemp.createTempSync('diary_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/diary.sqlite');
    // 스키마 1 의 모양 — 지금 만든 것에서 auto_created 열을 뺀다.
    final first = DiaryDatabase(NativeDatabase(file), now: () => fixed);
    await first.customStatement('ALTER TABLE stories DROP COLUMN auto_created');
    await _dropSchema3(first);
    await first.customStatement(
      'INSERT INTO stories (id, title, status, started_at, created_at) VALUES '
      "('jeju', '제주 여행', 'open', '2026-10-07T00:00:00.000', "
      "'2026-10-07T00:00:00.000')",
    );
    await first.customStatement(
      'INSERT INTO entries (id, story_id, body, occurred_at, created_at, '
      "updated_at) VALUES ('e1', 'jeju', '바다', '2026-10-07T10:00:00.000', "
      "'2026-10-07T10:00:00.000', '2026-10-07T10:00:00.000')",
    );
    await first.customStatement('PRAGMA user_version = 1');
    await first.close();

    final db = DiaryDatabase(NativeDatabase(file), now: () => fixed);
    addTearDown(db.close);

    final stories = [
      for (final r in await db.select(db.stories).get()) storyFromRow(r),
    ];
    expect(stories.map((s) => s.id), containsAll(['daily', 'jeju']));
    expect(stories.every((s) => !s.autoCreated), isTrue);
    expect(await db.select(db.entries).get(), hasLength(1));
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle())
          .data
          .values
          .single,
      3,
    );
  });

  test(
    '스키마 2 → 3: 기록 · 좌표는 남고 spots 표 · spot_id · address_detail 이 생긴다(비어 있음)',
    () async {
      final dir = Directory.systemTemp.createTempSync('diary_migration_3');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/diary.sqlite');
      final first = DiaryDatabase(NativeDatabase(file), now: () => fixed);
      await _dropSchema3(first);
      await first.customStatement(
        'INSERT INTO entries (id, story_id, body, occurred_at, created_at, '
        "updated_at, lat, lng) VALUES ('e1', 'daily', '숲', "
        "'2026-10-07T10:00:00.000', '2026-10-07T10:00:00.000', "
        "'2026-10-07T10:00:00.000', 37.5444, 127.0374)",
      );
      await first.customStatement('PRAGMA user_version = 2');
      await first.close();

      final db = DiaryDatabase(NativeDatabase(file), now: () => fixed);
      addTearDown(db.close);

      final rows = await db.select(db.entries).get();
      expect(rows.single.lat, 37.5444);
      expect(rows.single.spotId, isNull);
      expect(rows.single.addressDetail, isNull);
      expect(await db.select(db.spots).get(), isEmpty);
      final indexes = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name = 'entries_spot'",
          )
          .get();
      expect(indexes, hasLength(1));
    },
  );
}

/// 지금 만든 DB 에서 스키마 3 의 것(spots 표 · 기록의 spot_id · address_detail)을 뺀다.
/// spot_id 는 외래 키라 DROP COLUMN 이 안 돼 기록 표를 스키마 2 모양으로 다시 만든다.
Future<void> _dropSchema3(DiaryDatabase db) async {
  await db.customStatement('PRAGMA foreign_keys = OFF');
  await db.customStatement('DROP INDEX entries_spot');
  await db.customStatement(
    'CREATE TABLE entries_v2 (id TEXT NOT NULL, '
    'story_id TEXT NOT NULL REFERENCES stories (id), body TEXT NOT NULL, '
    'occurred_at TEXT NOT NULL, created_at TEXT NOT NULL, '
    'updated_at TEXT NOT NULL, deleted_at TEXT NULL, '
    'place_id TEXT NULL REFERENCES places (id) ON DELETE SET NULL, '
    'lat REAL NULL, lng REAL NULL, PRIMARY KEY (id))',
  );
  await db.customStatement('DROP TABLE entries');
  await db.customStatement('ALTER TABLE entries_v2 RENAME TO entries');
  await db.customStatement(
    'CREATE INDEX entries_story_occurred ON entries (story_id, occurred_at)',
  );
  await db.customStatement(
    'CREATE INDEX entries_deleted_at ON entries (deleted_at)',
  );
  await db.customStatement('DROP TABLE spots');
  await db.customStatement('PRAGMA foreign_keys = ON');
}

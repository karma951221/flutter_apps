import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/diary/database/diary_database.dart';
import 'package:walk/data/diary/database/diary_mapper.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final fixed = DateTime(2026, 12, 16, 9);

  test('schemaVersion 은 2', () {
    final db = DiaryDatabase(NativeDatabase.memory(), now: () => fixed);
    addTearDown(db.close);
    expect(db.schemaVersion, 2);
  });

  test('스키마 1 → 2: 스토리 · 기록은 남고 auto_created 열이 생긴다(예전 행은 자동 아님)', () async {
    final dir = Directory.systemTemp.createTempSync('diary_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/diary.sqlite');
    // 스키마 1 의 모양 — 지금 만든 것에서 auto_created 열을 뺀다.
    final first = DiaryDatabase(NativeDatabase(file), now: () => fixed);
    await first.customStatement('ALTER TABLE stories DROP COLUMN auto_created');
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
      2,
    );
  });
}

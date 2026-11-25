import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/schedule/database/schedule_connection.dart';
import 'package:walk/data/schedule/database/schedule_database.dart';

/// 메인 엔진과 헤드리스 엔진이 같은 파일을 함께 연 때.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('schedule_connection'));
  tearDown(() => dir.deleteSync(recursive: true));

  ScheduleDatabase open([String name = 'schedule']) {
    final db = ScheduleDatabase(
      NativeDatabase.createInBackground(
        File('${dir.path}/$name.sqlite'),
        setup: scheduleDatabaseOptions.setup,
      ),
    );
    addTearDown(db.close);
    return db;
  }

  Future<int> categories(ScheduleDatabase db) async =>
      (await db.select(db.categories).get()).length;

  test('WAL 로 연다', () async {
    final db = open();
    final mode = await db.customSelect('PRAGMA journal_mode').getSingle();
    expect(mode.read<String>('journal_mode'), 'wal');
  });

  test('한쪽이 쓰는 중(배타 잠금)이어도 다른 쪽이 기다리지 않고 읽는다', () async {
    final main = open();
    expect(await categories(main), 1);
    final headless = open();
    expect(await categories(headless), 1);

    await main.customStatement('BEGIN EXCLUSIVE');
    await main.customStatement('DELETE FROM categories');
    final watch = Stopwatch()..start();
    expect(await categories(headless), 1);
    expect(watch.elapsed, lessThan(scheduleBusyTimeout));
    await main.customStatement('ROLLBACK');
  });

  test('두 쪽이 함께 쓰면 잠깐 기다려 쓴다', () async {
    final main = open();
    await categories(main);
    final headless = open();
    await categories(headless);

    await main.customStatement('BEGIN IMMEDIATE');
    final write = headless.customStatement("UPDATE categories SET name = 'x'");
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await main.customStatement('COMMIT');
    await write;
  });

  test('없던 DB 를 함께 처음 열어도 둘 다 열리고 기본 분류는 하나', () async {
    for (var i = 0; i < 20; i++) {
      final main = open('new$i');
      final headless = open('new$i');
      expect(await Future.wait([categories(main), categories(headless)]), [
        1,
        1,
      ], reason: '$i');
    }
  });
}

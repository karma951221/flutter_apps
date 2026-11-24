import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/schedule/database/schedule_database.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('새 DB 에는 기본 분류 하나가 생긴다', () async {
    final db = ScheduleDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final rows = await db.select(db.categories).get();
    expect(rows, hasLength(1));
    expect(rows.single.id, kDefaultCategoryId);
    expect(rows.single.isDefault, isTrue);
    expect(rows.single.color, 0);
    expect(rows.single.name, '');
    expect(rows.single.visible, isTrue);
  });

  test('다시 열어도 기본 분류는 늘지 않는다', () async {
    final dir = Directory.systemTemp.createTempSync('schedule_db');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/schedule.sqlite');
    final first = ScheduleDatabase(NativeDatabase(file));
    await first.select(first.categories).get();
    await first.close();

    final db = ScheduleDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.select(db.categories).get(), hasLength(1));
  });
}

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/location/database/location_database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('스키마 1 → 2: 점은 남고 지운 기간 테이블이 생긴다', () async {
    final dir = Directory.systemTemp.createTempSync('location_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/location.sqlite');
    // 스키마 1 의 모양 — 지금 만든 것에서 지운 기간을 뺀다.
    final first = LocationDatabase(NativeDatabase(file));
    await first.customStatement('DROP TABLE erased_ranges');
    await first.customStatement(
      'INSERT INTO location_points (recorded_at, lat, lng, mode) '
      "VALUES ('2026-11-08T00:00:00.000Z', 37.5, 127.0, 'normal')",
    );
    await first.customStatement('PRAGMA user_version = 1');
    await first.close();

    final db = LocationDatabase(NativeDatabase(file));
    addTearDown(db.close);

    expect(await db.select(db.locationPoints).get(), hasLength(1));
    expect(await db.select(db.erasedRanges).get(), isEmpty);
  });
}

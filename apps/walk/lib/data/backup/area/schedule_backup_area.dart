import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/backup/backup_area_id.dart';
import '../../../domain/backup/backup_area_source.dart';
import '../../../domain/backup/backup_failure.dart';
import '../../../domain/backup/restore_notice.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../schedule/database/schedule_database.dart';
import '../../schedule/prefs_schedule_preferences.dart';
import 'area_io.dart';
import 'drift_rows.dart';
import 'prefs_snapshot.dart';

const _dataFile = 'data.json';
const _settingsFile = 'settings.json';

/// JSON 으로 옮긴 일정 한 행의 대략 크기(제목 · 메모 · 장소 · 반복 규칙 · 알림 · 시각 글).
const _bytesPerRow = 500;

/// 일정 설정 prefs 여섯.
const _prefKeys = {
  PrefsSchedulePreferences.weekStartKey,
  PrefsSchedulePreferences.timedReminderKey,
  PrefsSchedulePreferences.allDayReminderKey,
  PrefsSchedulePreferences.allDayMinuteKey,
  PrefsSchedulePreferences.lastViewKey,
  PrefsSchedulePreferences.todoAiKey,
};

/// 일정 영역. `schedule/data.json`(분류 · 일정 · 예외 · 할 일 행) · `schedule/settings.json`(설정 prefs)을 쓴다.
///
/// 네이티브 미리 알림 예약은 담지 않는다 — 복원한 뒤 [_resyncReminders] 로 새로 건다.
class ScheduleBackupArea implements BackupAreaSource {
  /// [_resyncReminders] 는 복원한 일정으로 미리 알림을 다시 맞춘다(`ScheduleUseCase.syncReminders`).
  ScheduleBackupArea(this._db, this._prefs, this._resyncReminders);

  final ScheduleDatabase _db;
  final SharedPreferences _prefs;
  final Future<void> Function() _resyncReminders;

  /// 지울 때는 참조하는 쪽(예외)부터, 넣을 때는 반대로.
  List<TableInfo<Table, dynamic>> get _tables => [
    _db.categories,
    _db.events,
    _db.exceptions,
    _db.todos,
  ];

  Directory _areaDir(Directory root) => Directory('${root.path}/${id.name}');

  @override
  BackupAreaId get id => BackupAreaId.schedule;

  @override
  Map<String, int> get schema => {'schedule': _db.schemaVersion};

  @override
  Future<Map<String, int>> counts() async => {
    'events': await countRows(_db, _db.events),
    'categories': await countRows(_db, _db.categories),
    'todos': await countRows(_db, _db.todos),
  };

  @override
  Future<int> estimatedBytes() async =>
      (await countRows(_db, _db.events) +
          await countRows(_db, _db.exceptions) +
          await countRows(_db, _db.todos)) *
      _bytesPerRow;

  @override
  Future<Map<String, int>> export(Directory root) async {
    final out = _areaDir(root);
    await out.create(recursive: true);
    try {
      await _prefs.reload();
    } on Object {
      // 다시 읽지 못하면 가진 사본으로 쓴다.
    }
    final data = await dumpTables(_db, _tables);
    await writeAreaJson(out, _dataFile, data);
    await writeAreaJson(out, _settingsFile, await dumpPrefs(_prefs, _prefKeys));
    return {
      'events': data[_db.events.actualTableName]!.length,
      'categories': data[_db.categories.actualTableName]!.length,
      'todos': data[_db.todos.actualTableName]!.length,
    };
  }

  /// 모양을 보고, 벽시계 글을 읽을 수 있는지도 본다 — 읽을 수 없는 행은 복원해도 보이지 않는다.
  @override
  Future<void> validate(Directory root) async {
    final data = await _readData(root);
    _checkWallClocks(data);
    await readPrefsSnapshot(_areaDir(root), _settingsFile, _prefKeys);
  }

  @override
  Future<void> replace(Directory root) async {
    final data = await _readData(root);
    _checkWallClocks(data);
    final prefs = await readPrefsSnapshot(
      _areaDir(root),
      _settingsFile,
      _prefKeys,
    );
    await _db.transaction(() async {
      for (final t in _tables.reversed) {
        await deleteAllRows(_db, t);
      }
      for (final t in _tables) {
        await insertRows(_db, t, data[t.actualTableName]!);
      }
      await _db.ensureDefaultCategory();
    });
    await restorePrefs(_prefs, _prefKeys, prefs);
    // 화면에 알리지 않는다 — 복원이 끝나면 앱을 다시 시작해(백업 화면) 저장소를 새로 읽는다.
  }

  @override
  Future<Set<RestoreNotice>> afterRestore() async {
    try {
      await _resyncReminders();
    } on Object catch (e, s) {
      debugPrint('schedule reminder resync after restore failed: $e\n$s');
      return const {RestoreNotice.scheduleReminderResyncFailed};
    }
    return const {};
  }

  Future<TableRows> _readData(Directory root) => readTableRows(
    _areaDir(root),
    _dataFile,
    _tables,
    // 스키마 1 백업(2026-12-06 전)에는 할 일이 없다.
    optional: {_db.todos.actualTableName},
  );

  /// `eventFromRow` · `exceptionFromRow` 가 읽는 시각 열이 모두 벽시계 글인지.
  void _checkWallClocks(TableRows data) {
    bool readable(Object? v, {bool nullable = false}) {
      if (v == null) return nullable;
      if (v is! String) return false;
      try {
        parseWallClock(v);
        return true;
      } on FormatException {
        return false;
      }
    }

    final ok =
        data[_db.events.actualTableName]!.every(
          (r) =>
              readable(r['start_at']) &&
              readable(r['end_at']) &&
              readable(r['created_at']) &&
              readable(r['updated_at']) &&
              readable(r['deleted_at'], nullable: true),
        ) &&
        data[_db.exceptions.actualTableName]!.every(
          (r) =>
              readable(r['occurrence_day']) &&
              readable(r['start_at'], nullable: true) &&
              readable(r['end_at'], nullable: true) &&
              readable(r['updated_at']),
        ) &&
        data[_db.todos.actualTableName]!.every(
          (r) =>
              readable(r['due'], nullable: true) &&
              readable(r['done_at'], nullable: true) &&
              readable(r['created_at']) &&
              readable(r['updated_at']),
        );
    if (!ok) throw const BackupException(BackupFailure.integrity);
  }
}

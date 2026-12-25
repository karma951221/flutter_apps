import 'dart:io';

import 'package:drift/drift.dart';

import '../../../domain/backup/backup_area_id.dart';
import '../../../domain/backup/backup_area_source.dart';
import '../../../domain/backup/backup_failure.dart';
import '../../../domain/backup/restore_notice.dart';
import '../../../domain/gift/common/calendar_date.dart';
import '../../../domain/gift/note/entity/note_kind.dart';
import '../../../domain/gift/occasion/entity/occasion_kind.dart';
import '../../../domain/gift/person/entity/relation.dart';
import '../../../domain/gift/record/entity/builtin_record_types.dart';
import '../../../domain/gift/record/entity/direction.dart';
import '../../gift/database/gift_database.dart';
import 'area_io.dart';
import 'drift_rows.dart';

const _dataFile = 'data.json';

/// JSON 으로 옮긴 한 행의 대략 크기.
const _bytesPerRow = 300;

/// 선물장부 영역. `gift/data.json`(사람 · 유형 · 기록 · 메모 · 기념일 행)을 쓴다.
class GiftBackupArea implements BackupAreaSource {
  GiftBackupArea(this._db);

  final GiftDatabase _db;

  /// 가리키는 쪽이 뒤에 온다. 넣을 때는 이 순서로, 지울 때는 거꾸로.
  List<TableInfo<Table, dynamic>> get _tables => [
    _db.people,
    _db.recordTypes,
    _db.giftRecords,
    _db.notes,
    _db.occasions,
  ];

  Directory _areaDir(Directory root) => Directory('${root.path}/${id.name}');

  @override
  BackupAreaId get id => BackupAreaId.gift;

  @override
  Map<String, int> get schema => {'gift': _db.schemaVersion};

  @override
  Future<Map<String, int>> counts() async => {
    'people': await countRows(_db, _db.people),
    'records': await countRows(_db, _db.giftRecords),
  };

  @override
  Future<int> estimatedBytes() async {
    var rows = 0;
    for (final t in _tables) {
      rows += await countRows(_db, t);
    }
    return rows * _bytesPerRow;
  }

  @override
  Future<Map<String, int>> export(Directory root) async {
    final out = _areaDir(root);
    await out.create(recursive: true);
    final data = await dumpTables(_db, _tables);
    await writeAreaJson(out, _dataFile, data);
    return {
      'people': data[_db.people.actualTableName]!.length,
      'records': data[_db.giftRecords.actualTableName]!.length,
    };
  }

  @override
  Future<void> validate(Directory root) => _readData(root);

  @override
  Future<void> replace(Directory root) async {
    final data = await _readData(root);
    await _db.transaction(() async {
      for (final t in _tables.reversed) {
        await deleteAllRows(_db, t);
      }
      for (final t in _tables) {
        await insertRows(_db, t, data[t.actualTableName]!);
      }
    });
  }

  @override
  Future<Set<RestoreNotice>> afterRestore() async => const {};

  Future<TableRows> _readData(Directory root) async {
    final data = await readTableRows(_areaDir(root), _dataFile, _tables);
    if (!_isSound(data)) throw const BackupException(BackupFailure.integrity);
    return data;
  }

  /// 가리키는 행이 모두 있고, 이름으로 저장한 값과 날짜를 읽을 수 있는지.
  bool _isSound(TableRows data) {
    List<Map<String, Object?>> rows(TableInfo<Table, dynamic> table) =>
        data[table.actualTableName]!;
    Set<Object?> ids(TableInfo<Table, dynamic> table) => {
      for (final r in rows(table)) r['id'],
    };
    bool named(List<Enum> values, Object? name) =>
        values.any((v) => v.name == name);

    final people = ids(_db.people);
    final types = ids(_db.recordTypes);
    final records = ids(_db.giftRecords);
    return types.contains(BuiltinRecordTypes.gift) &&
        rows(_db.people).every((r) => named(Relation.values, r['relation'])) &&
        rows(_db.giftRecords).every(
          (r) =>
              people.contains(r['person_id']) &&
              types.contains(r['type_id']) &&
              named(Direction.values, r['direction']) &&
              _isDate(r['occurred_on']),
        ) &&
        rows(_db.notes).every(
          (r) =>
              people.contains(r['person_id']) &&
              named(NoteKind.values, r['kind']) &&
              (r['record_id'] == null || records.contains(r['record_id'])),
        ) &&
        rows(_db.occasions).every(
          (r) =>
              people.contains(r['person_id']) &&
              named(OccasionKind.values, r['kind']),
        );
  }

  static bool _isDate(Object? value) {
    if (value is! String) return false;
    try {
      CalendarDate.parse(value);
      return true;
    } on FormatException {
      return false;
    }
  }
}

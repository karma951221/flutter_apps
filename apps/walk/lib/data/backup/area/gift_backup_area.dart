import 'dart:io';

import 'package:drift/drift.dart';

import '../../../domain/backup/backup_area_id.dart';
import '../../../domain/backup/backup_area_source.dart';
import '../../../domain/backup/backup_failure.dart';
import '../../../domain/backup/restore_notice.dart';
import '../../../domain/gift/common/text.dart';
import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/entity/ledger.dart';
import '../../../domain/gift/ledger/repository/event_type_store.dart';
import '../../gift/database/gift_database.dart';
import '../../gift/database/mappers.dart';
import 'area_io.dart';
import 'drift_rows.dart';

const _dataFile = 'data.json';

/// 유형의 묶음 이름. 스키마 2 까지는 DB 표였고, 옛 백업도 그대로 읽게 같은 모양으로 쓴다.
const _typesKey = 'event_types';

/// JSON 으로 옮긴 한 행의 대략 크기.
const _bytesPerRow = 300;

/// 주고받기 영역. `gift/data.json`(사람 · 유형 · 행사 · 기록 행)을 쓴다.
class GiftBackupArea implements BackupAreaSource {
  GiftBackupArea(this._db, this._types);

  final GiftDatabase _db;
  final EventTypeStore _types;

  /// 가리키는 쪽이 뒤에 온다. 넣을 때는 이 순서로, 지울 때는 거꾸로.
  List<TableInfo<Table, dynamic>> get _tables => [
    _db.people,
    _db.giftEvents,
    _db.giftEntries,
  ];

  Directory _areaDir(Directory root) => Directory('${root.path}/${id.name}');

  @override
  BackupAreaId get id => BackupAreaId.gift;

  @override
  Map<String, int> get schema => {'gift': _db.schemaVersion};

  @override
  Future<Map<String, int>> counts() async => {
    'people': await countRows(_db, _db.people),
    'records': await countRows(_db, _db.giftEntries),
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
    await writeAreaJson(out, _dataFile, {
      ...data,
      _typesKey: [
        for (final t in typesCovering(_types.load(), [
          for (final row in data[_db.giftEvents.actualTableName]!)
            row['type_id']! as String,
        ]))
          {'id': t.id, 'name': t.name, 'sort_order': t.sortOrder},
      ],
    });
    return {
      'people': data[_db.people.actualTableName]!.length,
      'records': data[_db.giftEntries.actualTableName]!.length,
    };
  }

  @override
  Future<void> validate(Directory root) async => _readData(root);

  @override
  Future<void> replace(Directory root) async {
    final (:data, :types) = await _readData(root);
    await _db.transaction(() async {
      for (final t in _tables.reversed) {
        await deleteAllRows(_db, t);
      }
      for (final t in _tables) {
        await insertRows(_db, t, data[t.actualTableName]!);
      }
    });
    await _types.save(types);
  }

  @override
  Future<Set<RestoreNotice>> afterRestore() async => const {};

  Future<({TableRows data, List<EventType> types})> _readData(Directory root) async {
    final data = await readTableRows(_areaDir(root), _dataFile, _tables);
    final types = _typesIn(await readAreaJson(_areaDir(root), _dataFile));
    if (types == null || !_isSound(data, types)) {
      throw const BackupException(BackupFailure.integrity);
    }
    return (data: data, types: types);
  }

  /// 백업에 적힌 유형. 비었거나 모양이 다르거나 id 가 겹치면 null.
  static List<EventType>? _typesIn(Map<String, Object?> json) {
    final types = <EventType>[];
    if (json[_typesKey] case final List<Object?> rows) {
      for (final row in rows) {
        if (row case {
          'id': final String id,
          'name': final String name,
          'sort_order': final int order,
        } when blankToNull(name) != null) {
          types.add(EventType(id: id, name: name, sortOrder: order));
        } else {
          return null;
        }
      }
    }
    final ids = {for (final t in types) t.id};
    return types.isEmpty || ids.length != types.length
        ? null
        : (types..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)));
  }

  /// 앱이 읽는 그대로 읽히고, 가리키는 행이 모두 있는지.
  bool _isSound(TableRows data, List<EventType> usable) {
    final Ledger ledger;
    try {
      ledger = _read(data, usable);
    } on Object {
      // 빠진 칸 · 모르는 이름 · 없는 날짜마다 던지는 것이 다르다.
      return false;
    }
    final people = {for (final p in ledger.people) p.id};
    final types = {for (final t in ledger.types) t.id};
    final events = {for (final e in ledger.events) e.id};
    return ledger.events.every(
          (e) =>
              types.contains(e.typeId) &&
              // 남의 행사인데 비어 있으면 주인을 지운 것이다.
              (e.ownerPersonId == null || people.contains(e.ownerPersonId)),
        ) &&
        ledger.entries.every(
          (e) =>
              events.contains(e.eventId) &&
              people.contains(e.personId) &&
              (e.amount != null || blankToNull(e.item ?? '') != null) &&
              (e.amount == null || e.amount! > 0),
        );
  }

  Ledger _read(TableRows data, List<EventType> types) {
    List<Map<String, Object?>> rows(TableInfo<Table, dynamic> table) =>
        data[table.actualTableName]!;
    return Ledger(
      people: [
        for (final r in rows(_db.people)) personFromRow(_db.people.map(r)),
      ],
      types: types,
      events: [
        for (final r in rows(_db.giftEvents))
          eventFromRow(_db.giftEvents.map(r)),
      ],
      entries: [
        for (final r in rows(_db.giftEntries))
          entryFromRow(_db.giftEntries.map(r)),
      ],
    );
  }
}

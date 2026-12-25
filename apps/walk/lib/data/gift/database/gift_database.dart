import 'package:drift/drift.dart';

import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../domain/gift/note/entity/note_kind.dart';
import '../../../domain/gift/occasion/entity/occasion_kind.dart';
import '../../../domain/gift/person/entity/relation.dart';
import '../../../domain/gift/record/entity/builtin_record_types.dart';
import '../../../domain/gift/record/entity/direction.dart';
import 'tables.dart';

part 'gift_database.g.dart';

@DriftDatabase(
  tables: [
    People,
    EventTypes,
    GiftEvents,
    GiftEntries,
    RecordTypes,
    GiftRecords,
    Notes,
    Occasions,
  ],
)
class GiftDatabase extends _$GiftDatabase {
  GiftDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: _create,
    // 1 은 배포한 적 없는 시험판이고 모양이 달라 옮기지 않고 비운다.
    onUpgrade: (m, from, to) => transaction(() async {
      // 코드에서 이미 사라진 표도 남지 않게 파일에 있는 이름으로 지운다.
      final tables = await customSelect(
        "SELECT name FROM sqlite_master "
        "WHERE type = 'table' AND substr(name, 1, 7) <> 'sqlite_'",
      ).get();
      for (final table in tables) {
        await m.deleteTable(table.read<String>('name'));
      }
      await _create(m);
    }),
    // 꺼져 있으면 cascade · restrict 가 조용히 동작하지 않는다.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _create(Migrator m) async {
    await m.createAll();
    await batch((b) {
      b.insertAll(eventTypes, [
        for (final (index, seed) in BuiltinEventTypes.seeds.indexed)
          EventTypesCompanion.insert(
            id: seed.id,
            name: seed.name,
            isBuiltin: const Value(true),
            sortOrder: index,
          ),
      ]);
      b.insertAll(recordTypes, [
        for (final (index, seed) in BuiltinRecordTypes.seeds.indexed)
          RecordTypesCompanion.insert(
            id: seed.id,
            name: seed.name,
            isCash: seed.isCash,
            isBuiltin: const Value(true),
            sortOrder: index,
          ),
      ]);
    });
  }
}

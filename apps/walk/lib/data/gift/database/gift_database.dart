import 'package:drift/drift.dart';

import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../domain/gift/ledger/entity/direction.dart';
import 'tables.dart';

part 'gift_database.g.dart';

/// 스키마 2 의 `event_types` 표에서 읽은 유형을 옮겨 적을 곳.
typedef SaveLegacyTypes = Future<void> Function(List<EventType> types);

@DriftDatabase(tables: [People, GiftEvents, GiftEntries])
class GiftDatabase extends _$GiftDatabase {
  GiftDatabase(super.executor, {required this.saveLegacyTypes});

  final SaveLegacyTypes saveLegacyTypes;

  @override
  int get schemaVersion => 3;

  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // 표를 다시 만드는 동안 cascade 로 기록이 지워지지 않게 한다. 트랜잭션 안에서는 바꿀 수 없다.
      await customStatement('PRAGMA foreign_keys = OFF');
      await transaction(() => from < 2 ? _startOver(m) : _moveTypesOut(m));
    },
    // 꺼져 있으면 cascade 가 조용히 동작하지 않는다.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// 1 은 배포한 적 없는 시험판이고 모양이 달라 옮기지 않고 비운다.
  Future<void> _startOver(Migrator m) async {
    // 코드에서 이미 사라진 표도 남지 않게 파일에 있는 이름으로 지운다.
    final tables = await customSelect(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' AND substr(name, 1, 7) <> 'sqlite_'",
    ).get();
    for (final table in tables) {
      await m.deleteTable(table.read<String>('name'));
    }
    await m.createAll();
  }

  /// 2 → 3: 유형을 키-값으로 옮긴다. 옮겨 적은 뒤에만 표를 지우므로, 중간에 멈추면 다음에 다시 한다.
  Future<void> _moveTypesOut(Migrator m) async {
    final rows = await customSelect(
      'SELECT id, name FROM event_types ORDER BY sort_order, id',
    ).get();
    await saveLegacyTypes([
      for (final (index, row) in rows.indexed)
        EventType(
          id: row.read<String>('id'),
          name: row.read<String>('name'),
          sortOrder: index,
        ),
    ]);
    // 유형을 가리키던 외래 키를 뗀다. 행은 그대로 옮겨진다.
    await m.alterTable(TableMigration(giftEvents));
    await m.deleteTable('event_types');
  }
}

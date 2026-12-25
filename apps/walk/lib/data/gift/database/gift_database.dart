import 'package:drift/drift.dart';

import '../../../domain/gift/note/entity/note_kind.dart';
import '../../../domain/gift/occasion/entity/occasion_kind.dart';
import '../../../domain/gift/person/entity/relation.dart';
import '../../../domain/gift/record/entity/builtin_record_types.dart';
import '../../../domain/gift/record/entity/direction.dart';
import 'tables.dart';

part 'gift_database.g.dart';

@DriftDatabase(tables: [People, RecordTypes, GiftRecords, Notes, Occasions])
class GiftDatabase extends _$GiftDatabase {
  GiftDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await batch(
        (b) => b.insertAll(recordTypes, [
          for (final (index, seed) in BuiltinRecordTypes.seeds.indexed)
            RecordTypesCompanion.insert(
              id: seed.id,
              name: seed.name,
              isCash: seed.isCash,
              isBuiltin: const Value(true),
              sortOrder: index,
            ),
        ]),
      );
    },
    // 꺼져 있으면 cascade · restrict 가 조용히 동작하지 않는다.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

import 'package:drift/drift.dart';

import '../../../domain/schedule/entity/event_category.dart';
import 'tables.dart';

part 'schedule_database.g.dart';

@DriftDatabase(tables: [Categories, Events, Exceptions])
class ScheduleDatabase extends _$ScheduleDatabase {
  ScheduleDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      final has = await (select(
        categories,
      )..where((c) => c.id.equals(kDefaultCategoryId))).getSingleOrNull();
      if (has == null) {
        await into(categories).insert(
          CategoriesCompanion.insert(
            id: kDefaultCategoryId,
            name: '',
            color: 0,
            sort: 0,
            isDefault: const Value(true),
          ),
        );
      }
    },
  );
}

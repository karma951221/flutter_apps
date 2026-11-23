import 'package:drift/drift.dart';

import '../../../domain/location/entity/record_mode.dart';
import 'tables.dart';

part 'location_database.g.dart';

@DriftDatabase(tables: [LocationPoints, PlaceNames, ErasedRanges])
class LocationDatabase extends _$LocationDatabase {
  LocationDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(erasedRanges);
    },
  );

  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

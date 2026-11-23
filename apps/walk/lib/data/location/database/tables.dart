import 'package:drift/drift.dart';

import '../../../domain/location/entity/record_mode.dart';

@DataClassName('LocationPointRow')
@TableIndex(name: 'location_points_recorded_at', columns: {#recordedAt})
class LocationPoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get recordedAt => dateTime()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get accuracyM => real().nullable()();
  TextColumn get mode => textEnum<RecordMode>()();
  BoolColumn get stillStart => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {recordedAt, lat, lng},
  ];
}

/// 사용자가 지운 기간 `[fromAt, untilAt)`. 네이티브가 늦게 넘긴 그 기간의 점을 다시 받지 않고, 앞뒤
/// 점을 이어 지운 시간을 머문 곳으로 되살리지 않는 데 쓴다.
@DataClassName('ErasedRangeRow')
class ErasedRanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get fromAt => dateTime()();
  DateTimeColumn get untilAt => dateTime()();
}

@DataClassName('PlaceNameRow')
class PlaceNames extends Table {
  TextColumn get gridKey => text()();
  TextColumn get name => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {gridKey};
}

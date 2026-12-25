import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../domain/record/entity/direction.dart';
import '../../domain/record/entity/gift_record.dart';
import '../../domain/record/entity/record_entry.dart';
import '../../domain/record/repository/record_repository.dart';
import '../database/db_result.dart';
import '../database/gift_database.dart';
import '../database/mappers.dart';

@LazySingleton(as: RecordRepository)
class DriftRecordRepository implements RecordRepository {
  DriftRecordRepository(this._db);

  final GiftDatabase _db;

  JoinedSelectStatement<HasResultSet, dynamic> _entries({
    String? personId,
    Direction? direction,
    String? typeId,
  }) {
    final records = _db.giftRecords;
    final query = _db.select(records).join([
      innerJoin(_db.people, _db.people.id.equalsExp(records.personId)),
      innerJoin(_db.recordTypes, _db.recordTypes.id.equalsExp(records.typeId)),
    ]);
    if (personId != null) query.where(records.personId.equals(personId));
    if (direction != null) {
      query.where(records.direction.equalsValue(direction));
    }
    if (typeId != null) query.where(records.typeId.equals(typeId));
    return query..orderBy([
      OrderingTerm.desc(records.occurredOn),
      OrderingTerm.desc(records.createdAt),
      OrderingTerm.desc(records.id),
    ]);
  }

  List<RecordEntry> _toEntries(List<TypedResult> rows) => [
    for (final row in rows)
      RecordEntry(
        record: recordFromRow(row.readTable(_db.giftRecords)),
        person: personFromRow(row.readTable(_db.people)),
        type: recordTypeFromRow(row.readTable(_db.recordTypes)),
      ),
  ];

  @override
  Stream<Result<List<RecordEntry>>> watchEntries({
    String? personId,
    Direction? direction,
    String? typeId,
  }) => _entries(
    personId: personId,
    direction: direction,
    typeId: typeId,
  ).watch().toResults(_toEntries);

  @override
  Future<Result<List<RecordEntry>>> getEntries() =>
      guardDb(() async => _toEntries(await _entries().get()));

  @override
  Future<Result<GiftRecord?>> findById(String id) => guardDb(() async {
    final row = await (_db.select(
      _db.giftRecords,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : recordFromRow(row);
  });

  @override
  Future<Result<void>> insert(GiftRecord record) => guardDb(
    () => _db.into(_db.giftRecords).insert(recordToCompanion(record)),
    onError: _targetMissing,
  );

  @override
  Future<Result<void>> update(GiftRecord record) => guardDb(
    () => (_db.update(
      _db.giftRecords,
    )..where((t) => t.id.equals(record.id))).write(recordToCompanion(record)),
    onError: _targetMissing,
  );

  @override
  Future<Result<void>> delete(String id) => guardDb(
    () => (_db.delete(_db.giftRecords)..where((t) => t.id.equals(id))).go(),
  );

  /// 적는 사이에 사람이나 유형이 지워졌다.
  static Failure? _targetMissing(Object error) => isForeignKeyViolation(error)
      ? const Failure.notFound(failureCode: FailureCode.targetNotFound)
      : null;
}

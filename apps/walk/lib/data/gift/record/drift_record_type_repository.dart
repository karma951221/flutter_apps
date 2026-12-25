import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/gift/record/entity/record_type.dart';
import '../../../domain/gift/record/repository/record_type_repository.dart';
import '../database/db_result.dart';
import '../database/gift_database.dart';
import '../database/mappers.dart';

@LazySingleton(as: RecordTypeRepository)
class DriftRecordTypeRepository implements RecordTypeRepository {
  DriftRecordTypeRepository(this._db, this._clock);

  final GiftDatabase _db;
  final Clock _clock;

  static List<RecordType> _toTypes(List<RecordTypeRow> rows) => [
    for (final row in rows) recordTypeFromRow(row),
  ];

  static Failure? _nameTaken(Object error) =>
      isUniqueViolation(error, 'record_types.name')
      ? const Failure.validation(failureCode: FailureCode.recordTypeNameTaken)
      : null;

  SimpleSelectStatement<$RecordTypesTable, RecordTypeRow> _ordered() =>
      _db.select(_db.recordTypes)..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.id),
      ]);

  @override
  Stream<Result<List<RecordType>>> watchAll() =>
      _ordered().watch().toResults(_toTypes);

  @override
  Future<Result<List<RecordType>>> getAll() =>
      guardDb(() async => _toTypes(await _ordered().get()));

  @override
  Future<Result<void>> insert(RecordType type) => guardDb(() {
    final now = _clock.now();
    return _db
        .into(_db.recordTypes)
        .insert(
          RecordTypesCompanion.insert(
            id: type.id,
            name: type.name,
            isCash: type.isCash,
            sortOrder: type.sortOrder,
            hiddenAt: Value(type.hiddenAt),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }, onError: _nameTaken);

  /// 이름과 숨김만 바꾼다. 물건 · 돈은 지난 기록의 필수 항목이 어긋나므로 바꾸지 않는다.
  @override
  Future<Result<void>> update(RecordType type) => guardDb(
    () =>
        (_db.update(_db.recordTypes)..where((t) => t.id.equals(type.id))).write(
          RecordTypesCompanion(
            name: Value(type.name),
            hiddenAt: Value(type.hiddenAt),
            updatedAt: Value(_clock.now()),
          ),
        ),
    onError: _nameTaken,
  );

  @override
  Future<Result<void>> delete(String id) => guardDb(
    () => (_db.delete(_db.recordTypes)..where((t) => t.id.equals(id))).go(),
    onError: (error) => isForeignKeyViolation(error)
        ? const Failure.validation(failureCode: FailureCode.recordTypeInUse)
        : null,
  );
}

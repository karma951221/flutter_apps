import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/gift/note/entity/note_kind.dart';
import '../../../domain/gift/record/entity/direction.dart';
import '../../../domain/gift/record/entity/gift_record.dart';
import '../../../domain/gift/record/entity/record_entry.dart';
import '../../../domain/gift/record/repository/record_repository.dart';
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
  Future<Result<void>> insertFromIdea(GiftRecord record, String noteId) =>
      guardDb(
        () => _db.transaction(() async {
          await _db.into(_db.giftRecords).insert(recordToCompanion(record));
          final linked =
              await (_db.update(_db.notes)..where(
                    (t) =>
                        t.id.equals(noteId) &
                        t.personId.equals(record.personId) &
                        t.kind.equalsValue(NoteKind.idea) &
                        t.recordId.isNull(),
                  ))
                  .write(
                    NotesCompanion(
                      recordId: Value(record.id),
                      updatedAt: Value(record.updatedAt),
                    ),
                  );
          // 던져야 되돌아간다. 값으로 돌려주면 기록만 남는다.
          if (linked != 1) throw const _IdeaUnavailable();
        }),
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

  /// 적는 사이에 사람 · 유형 · 아이디어가 지워졌거나 아이디어가 이미 기록이 됐다.
  static Failure? _targetMissing(Object error) =>
      isForeignKeyViolation(error) || error is _IdeaUnavailable
      ? const Failure.notFound(failureCode: FailureCode.targetNotFound)
      : null;
}

class _IdeaUnavailable implements Exception {
  const _IdeaUnavailable();
}

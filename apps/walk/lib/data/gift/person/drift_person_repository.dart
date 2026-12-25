import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/gift/person/entity/person.dart';
import '../../../domain/gift/person/repository/person_repository.dart';
import '../database/db_result.dart';
import '../database/gift_database.dart';
import '../database/mappers.dart';

@LazySingleton(as: PersonRepository)
class DriftPersonRepository implements PersonRepository {
  DriftPersonRepository(this._db);

  final GiftDatabase _db;

  static List<Person> _toPeople(List<PersonRow> rows) => [
    for (final row in rows) personFromRow(row),
  ];

  static Person? _toPerson(PersonRow? row) =>
      row == null ? null : personFromRow(row);

  static Failure? _phoneTaken(Object error) =>
      isUniqueViolation(error, 'people.phone')
      ? const Failure.validation(failureCode: FailureCode.personPhoneTaken)
      : null;

  SimpleSelectStatement<$PeopleTable, PersonRow> _byName() =>
      _db.select(_db.people)..orderBy([
        (t) => OrderingTerm.asc(t.name),
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);

  SimpleSelectStatement<$PeopleTable, PersonRow> _byId(String id) =>
      _db.select(_db.people)..where((t) => t.id.equals(id));

  @override
  Stream<Result<List<Person>>> watchAll() =>
      _byName().watch().toResults(_toPeople);

  @override
  Stream<Result<Person?>> watchById(String id) =>
      _byId(id).watchSingleOrNull().toResults(_toPerson);

  @override
  Future<Result<List<Person>>> getAll() =>
      guardDb(() async => _toPeople(await _byName().get()));

  @override
  Future<Result<Person?>> findById(String id) =>
      guardDb(() async => _toPerson(await _byId(id).getSingleOrNull()));

  @override
  Future<Result<Person?>> findByPhone(String phone) => guardDb(
    () async => _toPerson(
      await (_db.select(
        _db.people,
      )..where((t) => t.phone.equals(phone))).getSingleOrNull(),
    ),
  );

  @override
  Future<Result<void>> insertAll(List<Person> people) => guardDb(
    () => _db.transaction(() async {
      for (final person in people) {
        await _db.into(_db.people).insert(personToCompanion(person));
      }
    }),
    onError: _phoneTaken,
  );

  /// UPDATE 문만 쓴다. insertOrReplace 는 지웠다 넣는 것이라 cascade 로 기록까지 사라진다.
  @override
  Future<Result<void>> update(Person person) => guardDb(
    () => (_db.update(
      _db.people,
    )..where((t) => t.id.equals(person.id))).write(personToCompanion(person)),
    onError: _phoneTaken,
  );

  @override
  Future<Result<void>> delete(String id) => guardDb(
    () => (_db.delete(_db.people)..where((t) => t.id.equals(id))).go(),
  );

  @override
  Future<Result<int>> recordCount(String id) => guardDb(
    () =>
        _db.giftRecords.count(where: (t) => t.personId.equals(id)).getSingle(),
  );
}

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/entity/ledger.dart';
import '../../../domain/gift/ledger/repository/ledger_repository.dart';
import '../../../domain/gift/person/entity/person.dart';
import '../database/db_result.dart';
import '../database/gift_database.dart';
import '../database/mappers.dart';

@LazySingleton(as: LedgerRepository)
class DriftLedgerRepository implements LedgerRepository {
  DriftLedgerRepository(this._db, this._clock);

  final GiftDatabase _db;
  final Clock _clock;

  /// 표마다 따로 구독하면 기록만 있고 행사가 없는 순간이 생긴다. 바뀐 것만 알아채고
  /// 네 표는 한 트랜잭션에서 읽는다. 읽는 동안 바뀌면 drift 가 다시 알려 준다.
  @override
  Stream<Result<Ledger>> watch() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.people,
          _db.eventTypes,
          _db.giftEvents,
          _db.giftEntries,
        },
      )
      .watch()
      .asyncMap((_) => get());

  @override
  Future<Result<Ledger>> get() => guardDb(
    () => _db.transaction(() async {
      final people =
          await (_db.select(_db.people)..orderBy([
                (t) => OrderingTerm.asc(t.name),
                (t) => OrderingTerm.asc(t.createdAt),
                (t) => OrderingTerm.asc(t.id),
              ]))
              .get();
      final types =
          await (_db.select(_db.eventTypes)..orderBy([
                (t) => OrderingTerm.asc(t.sortOrder),
                (t) => OrderingTerm.asc(t.id),
              ]))
              .get();
      final events =
          await (_db.select(_db.giftEvents)..orderBy([
                (t) => OrderingTerm.desc(t.occurredOn),
                (t) => OrderingTerm.desc(t.createdAt),
                (t) => OrderingTerm.desc(t.id),
              ]))
              .get();
      final entries =
          await (_db.select(_db.giftEntries)..orderBy([
                (t) => OrderingTerm.desc(t.createdAt),
                (t) => OrderingTerm.desc(t.id),
              ]))
              .get();
      return Ledger(
        people: [for (final row in people) personFromRow(row)],
        types: [for (final row in types) eventTypeFromRow(row)],
        events: [for (final row in events) eventFromRow(row)],
        entries: [for (final row in entries) entryFromRow(row)],
      );
    }),
  );

  @override
  Future<Result<void>> saveEntry(EntryWrite write) => _write(() async {
    await _savePerson(write.newPerson, write.updatedPerson);
    if (write.newEvent case final event?) {
      await _db.into(_db.giftEvents).insert(eventToCompanion(event));
    }
    await _db
        .into(_db.giftEntries)
        .insertOnConflictUpdate(entryToCompanion(write.entry));
    await _deleteEmptyEvents();
  });

  @override
  Future<Result<void>> deleteEntry(String id) => _write(() async {
    await (_db.delete(_db.giftEntries)..where((t) => t.id.equals(id))).go();
    await _deleteEmptyEvents();
  });

  @override
  Future<Result<void>> saveEvent(EventWrite write) => _write(() async {
    await _savePerson(write.newPerson, write.updatedPerson);
    // insertOrReplace 는 지웠다 넣는 것이라 cascade 로 기록까지 사라진다.
    await _db
        .into(_db.giftEvents)
        .insertOnConflictUpdate(eventToCompanion(write.event));
  });

  @override
  Future<Result<void>> deleteEvent(String id) => _write(
    () => (_db.delete(_db.giftEvents)..where((t) => t.id.equals(id))).go(),
  );

  @override
  Future<Result<void>> deletePerson(PersonRemoval removal) => _write(() async {
    for (final event in removal.keptEvents) {
      await (_db.update(
        _db.giftEvents,
      )..where((t) => t.id.equals(event.id))).write(eventToCompanion(event));
    }
    await (_db.delete(
      _db.giftEvents,
    )..where((t) => t.id.isIn(removal.deletedEventIds))).go();
    await (_db.delete(
      _db.people,
    )..where((t) => t.id.equals(removal.personId))).go();
    await _deleteEmptyEvents();
  });

  @override
  Future<Result<void>> insertType(EventType type) => _write(() {
    final now = _clock.now();
    return _db
        .into(_db.eventTypes)
        .insert(
          EventTypesCompanion.insert(
            id: type.id,
            name: type.name,
            isBuiltin: Value(type.isBuiltin),
            sortOrder: type.sortOrder,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  });

  @override
  Future<Result<void>> renameType(String id, String name) => _write(
    () => (_db.update(_db.eventTypes)..where((t) => t.id.equals(id))).write(
      EventTypesCompanion(name: Value(name), updatedAt: Value(_clock.now())),
    ),
  );

  @override
  Future<Result<void>> deleteType(String id) => guardDb(
    () => (_db.delete(_db.eventTypes)..where((t) => t.id.equals(id))).go(),
    onError: (error) => isForeignKeyViolation(error)
        ? const Failure.validation(failureCode: FailureCode.recordTypeInUse)
        : null,
  );

  Future<void> _savePerson(Person? created, Person? updated) async {
    if (created != null) {
      await _db.into(_db.people).insert(personToCompanion(created));
    }
    if (updated != null) {
      await (_db.update(_db.people)..where((t) => t.id.equals(updated.id)))
          .write(personToCompanion(updated));
    }
  }

  /// 이름을 붙인 행사는 사용자가 만든 것이라 비어도 남긴다.
  Future<void> _deleteEmptyEvents() {
    final entries = _db.giftEntries;
    return (_db.delete(_db.giftEvents)..where(
          (t) =>
              t.title.isNull() &
              notExistsQuery(
                _db.select(entries)..where((e) => e.eventId.equalsExp(t.id)),
              ),
        ))
        .go();
  }

  /// 되돌아가려면 [body] 가 던져야 한다. `Err` 를 돌려주면 커밋된다.
  Future<Result<void>> _write(Future<void> Function() body) =>
      guardDb(() => _db.transaction(body), onError: _failureOf);

  /// 읽고 쓰는 사이에 번호 · 이름이 겹쳤거나 가리키던 것이 지워졌다.
  static Failure? _failureOf(Object error) {
    if (isUniqueViolation(error, 'people.phone')) {
      return const Failure.validation(
        failureCode: FailureCode.personPhoneTaken,
      );
    }
    if (isUniqueViolation(error, 'event_types.name')) {
      return const Failure.validation(
        failureCode: FailureCode.recordTypeNameTaken,
      );
    }
    return isForeignKeyViolation(error)
        ? const Failure.notFound(failureCode: FailureCode.targetNotFound)
        : null;
  }
}

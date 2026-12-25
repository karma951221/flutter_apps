import 'package:core/core.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/gift/database/gift_database.dart';
import 'package:walk/data/gift/ledger/drift_ledger_repository.dart';
import 'package:walk/data/gift/note/drift_note_repository.dart';
import 'package:walk/data/gift/person/drift_person_repository.dart';
import 'package:walk/data/gift/record/drift_record_repository.dart';
import 'package:walk/data/gift/record/drift_record_type_repository.dart';
import 'package:walk/domain/gift/ledger/repository/last_event_type_store.dart';
import 'package:walk/domain/gift/ledger/usecase/ledger_use_case.dart';
import 'package:walk/domain/gift/note/usecase/note_use_case.dart';
import 'package:walk/domain/gift/person/entity/device_contact.dart';
import 'package:walk/domain/gift/person/repository/contact_source.dart';
import 'package:walk/domain/gift/person/usecase/person_use_case.dart';
import 'package:walk/domain/gift/record/usecase/record_use_case.dart';
import 'package:permission/permission.dart';
import 'package:uuid/uuid.dart';

class FakeClock extends Clock {
  FakeClock([DateTime? now]) : value = now ?? DateTime(2026, 12, 25, 10);

  DateTime value;

  @override
  DateTime now() => value;
}

/// `id-1`, `id-2` … 를 준다.
class SequentialIds extends IdGenerator {
  SequentialIds() : super(const Uuid());

  int _next = 0;

  @override
  String newId() => 'id-${++_next}';
}

class FakeContactSource implements ContactSource {
  Result<List<DeviceContact>> result = const Ok([]);
  int loads = 0;

  @override
  Future<Result<List<DeviceContact>>> load() async {
    loads++;
    return result;
  }
}

class FakePermissionSource implements PermissionSource {
  FakePermissionSource([this.status = PermissionStatus.granted]);

  PermissionStatus status;
  int requests = 0;
  int openedSettings = 0;

  @override
  Future<PermissionStatus> check() async => status;

  @override
  Future<PermissionStatus> request() async {
    requests++;
    return status;
  }

  @override
  Future<void> openSettings() async => openedSettings++;
}

class FakeLastEventTypeStore implements LastEventTypeStore {
  @override
  String? lastTypeId;

  @override
  Future<void> setLastTypeId(String typeId) async => lastTypeId = typeId;
}

/// 메모리 DB 위에 진짜 저장소와 유스케이스를 얹은 것.
class TestApp {
  TestApp()
    : db = GiftDatabase(
        // 위젯 테스트가 끝날 때 스트림 정리 타이머가 남지 않게 한다.
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      ) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  final GiftDatabase db;
  final clock = FakeClock();
  final ids = SequentialIds();
  final contacts = FakeContactSource();
  final lastEventType = FakeLastEventTypeStore();

  late final personRepository = DriftPersonRepository(db);
  late final recordRepository = DriftRecordRepository(db);
  late final typeRepository = DriftRecordTypeRepository(db, clock);
  late final people = PersonUseCase(personRepository, contacts, ids, clock);
  late final notes = NoteUseCase(DriftNoteRepository(db), ids, clock);
  late final records = RecordUseCase(
    recordRepository,
    typeRepository,
    ids,
    clock,
  );

  late final ledgerRepository = DriftLedgerRepository(db, clock);
  late final ledger = LedgerUseCase(ledgerRepository, ids, clock);

  Future<void> close() => db.close();
}

T okOf<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw TestFailure('Err: $failure'),
};

FailureCode? codeOf(Result<Object?> result) => switch (result) {
  Ok() => throw TestFailure('Ok 였다'),
  Err(:final failure) => failure.failureCode,
};

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/gift/database/gift_database.dart';
import 'package:walk/domain/gift/note/entity/note_kind.dart';
import 'package:walk/domain/gift/occasion/entity/occasion_kind.dart';
import 'package:walk/domain/gift/person/entity/relation.dart';
import 'package:walk/domain/gift/record/entity/builtin_record_types.dart';
import 'package:walk/domain/gift/record/entity/direction.dart';

import '../../../support/gift_fakes.dart';

void main() {
  late TestApp app;
  late GiftDatabase db;
  final now = DateTime(2026, 12, 25);

  setUp(() {
    app = TestApp();
    db = app.db;
  });
  tearDown(() => app.close());

  Future<void> person(String id) => db
      .into(db.people)
      .insert(
        PeopleCompanion.insert(
          id: id,
          name: id,
          relation: Relation.other,
          createdAt: now,
          updatedAt: now,
        ),
      );
  Future<void> record(String id, String personId, {int? amount}) => db
      .into(db.giftRecords)
      .insert(
        GiftRecordsCompanion.insert(
          id: id,
          personId: personId,
          direction: Direction.given,
          typeId: BuiltinRecordTypes.gift,
          amount: Value(amount),
          occurredOn: '2026-12-25',
          createdAt: now,
          updatedAt: now,
        ),
      );
  Future<void> note(String id, NoteKind kind, {String? recordId}) => db
      .into(db.notes)
      .insert(
        NotesCompanion.insert(
          id: id,
          personId: 'p',
          kind: kind,
          body: id,
          recordId: Value(recordId),
          createdAt: now,
          updatedAt: now,
        ),
      );
  Future<void> occasion(String id, OccasionKind kind, {int month = 3}) => db
      .into(db.occasions)
      .insert(
        OccasionsCompanion.insert(
          id: id,
          personId: 'p',
          kind: kind,
          month: month,
          day: 1,
          createdAt: now,
          updatedAt: now,
        ),
      );

  test('기본 유형 넷으로 시작한다', () async {
    final types = okOf(await app.typeRepository.getAll());
    expect(types.map((t) => (t.name, t.isCash)), [
      ('선물', false),
      ('축의금', true),
      ('부의금', true),
      ('용돈', true),
    ]);
    expect(types.every((t) => t.isBuiltin), isTrue);
  });

  test('사람을 지우면 기록 · 메모 · 기념일도 지워진다', () async {
    await person('p');
    await record('r', 'p');
    await note('n', NoteKind.idea, recordId: 'r');
    await occasion('o', OccasionKind.birthday);

    await (db.delete(db.people)..where((t) => t.id.equals('p'))).go();

    expect(await db.select(db.giftRecords).get(), isEmpty);
    expect(await db.select(db.notes).get(), isEmpty);
    expect(await db.select(db.occasions).get(), isEmpty);
  });

  test('기록을 지우면 연결된 아이디어가 돌아온다', () async {
    await person('p');
    await record('r', 'p');
    await note('n', NoteKind.idea, recordId: 'r');

    await db.delete(db.giftRecords).go();

    expect((await db.select(db.notes).getSingle()).recordId, isNull);
  });

  test('기록은 아이디어 하나에만, 아이디어 메모에만 붙는다', () async {
    await person('p');
    await record('r', 'p');
    await expectLater(
      note('like', NoteKind.like, recordId: 'r'),
      throwsA(anything),
    );
    await note('n1', NoteKind.idea, recordId: 'r');
    await expectLater(
      note('n2', NoteKind.idea, recordId: 'r'),
      throwsA(anything),
    );
  });

  test('금액은 비었거나 1원 이상이다', () async {
    await person('p');
    await record('r1', 'p');
    await record('r2', 'p', amount: 1);
    await expectLater(record('r3', 'p', amount: 0), throwsA(anything));
  });

  test('생일은 한 사람에 하나, 다른 기념일은 여럿', () async {
    await person('p');
    await occasion('b1', OccasionKind.birthday);
    await expectLater(occasion('b2', OccasionKind.birthday), throwsA(anything));
    await occasion('a1', OccasionKind.anniversary);
    await occasion('a2', OccasionKind.anniversary);
    await expectLater(
      occasion('a3', OccasionKind.anniversary, month: 13),
      throwsA(anything),
    );
  });
}

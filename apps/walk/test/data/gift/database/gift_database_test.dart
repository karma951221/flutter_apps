import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/gift/database/gift_database.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';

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
          createdAt: now,
          updatedAt: now,
        ),
      );
  group('주고받기 표', () {
    Future<void> event(
      String id, {
      EventOwner owner = EventOwner.me,
      String? ownerPersonId,
      String typeId = BuiltinEventTypes.wedding,
    }) => db
        .into(db.giftEvents)
        .insert(
          GiftEventsCompanion.insert(
            id: id,
            typeId: typeId,
            owner: owner,
            ownerPersonId: Value(ownerPersonId),
            occurredOn: '2026-12-25',
            createdAt: now,
            updatedAt: now,
          ),
        );
    Future<void> entry(String id, {int? amount, String? item}) => db
        .into(db.giftEntries)
        .insert(
          GiftEntriesCompanion.insert(
            id: id,
            eventId: 'e',
            personId: 'p',
            direction: Direction.received,
            amount: Value(amount),
            item: Value(item),
            createdAt: now,
            updatedAt: now,
          ),
        );

    test('기본 유형 여섯으로 시작한다', () async {
      final types = await (db.select(
        db.eventTypes,
      )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
      expect(types.map((t) => t.name), ['결혼', '장례', '생일', '돌잔치', '명절', '기타']);
      expect(types.every((t) => t.isBuiltin), isTrue);
    });

    test('SQL 이름은 events · entries 다', () {
      expect(db.giftEvents.actualTableName, 'events');
      expect(db.giftEntries.actualTableName, 'entries');
    });

    test('금액이나 물건 가운데 하나는 있어야 하고 금액은 1원 이상이다', () async {
      await person('p');
      await event('e');
      await entry('1', amount: 1);
      await entry('2', item: '커피');
      await expectLater(entry('3'), throwsA(anything));
      await expectLater(entry('4', amount: 0), throwsA(anything));
    });

    test('행사가 있는 유형은 지워지지 않는다', () async {
      await event('e');
      Future<int> remove(String id) =>
          (db.delete(db.eventTypes)..where((t) => t.id.equals(id))).go();
      await expectLater(remove(BuiltinEventTypes.wedding), throwsA(anything));
      expect(await remove(BuiltinEventTypes.funeral), 1);
    });

    test('주인을 지워도 내 행사가 되지 않고, 행사를 지우면 기록도 지워진다', () async {
      await person('p');
      await person('q');
      await event('e', owner: EventOwner.person, ownerPersonId: 'q');
      await entry('1', amount: 1);

      await (db.delete(db.people)..where((t) => t.id.equals('q'))).go();
      final left = await db.select(db.giftEvents).getSingle();
      expect((left.owner, left.ownerPersonId), (EventOwner.person, null));

      await db.delete(db.giftEvents).go();
      expect(await db.select(db.giftEntries).get(), isEmpty);
    });
  });

  test('스키마 1 → 2: 옛 데이터를 비우고 새 표와 기본 유형으로 시작한다', () async {
    final dir = Directory.systemTemp.createTempSync('gift_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/gift.sqlite');
    // 스키마 1 의 모양 — 새 표가 없고 people 에 필수인 relation 이 있다.
    final v1 = NativeDatabase(
      file,
      setup: (raw) => raw.execute('''
        CREATE TABLE people (
          id TEXT NOT NULL PRIMARY KEY, name TEXT NOT NULL,
          phone TEXT UNIQUE, relation TEXT NOT NULL, memo TEXT,
          created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
        CREATE TABLE gift_records (
          id TEXT NOT NULL PRIMARY KEY,
          person_id TEXT NOT NULL REFERENCES people (id) ON DELETE CASCADE);
        CREATE INDEX gift_records_person_id ON gift_records (person_id);
        INSERT INTO people VALUES
          ('p', '민수', NULL, 'friend', NULL, '2026-12-01', '2026-12-01');
        INSERT INTO gift_records VALUES ('r', 'p');
        PRAGMA user_version = 1;
      '''),
    );
    await v1.ensureOpen(_NoMigration());
    await v1.close();

    final upgraded = GiftDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);

    expect(await upgraded.select(upgraded.people).get(), isEmpty);
    expect(await upgraded.select(upgraded.eventTypes).get(), hasLength(6));
    final tables = await upgraded
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    expect(tables.map((t) => t.read<String>('name')).toSet(), {
      'people',
      'event_types',
      'events',
      'entries',
    });
    // 새 모양으로 다시 만들어 옛 필수 칸(relation)이 없다.
    await upgraded
        .into(upgraded.people)
        .insert(
          PeopleCompanion.insert(
            id: 'q',
            name: 'q',
            createdAt: now,
            updatedAt: now,
          ),
        );
  });
}

/// 만든 파일에 버전 1 을 그대로 둔다.
class _NoMigration extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

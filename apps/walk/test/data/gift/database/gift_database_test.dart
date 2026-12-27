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

  test('스키마 1 → 3: 옛 데이터를 비우고 새 표로 시작한다', () async {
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
    await v1.ensureOpen(_NoMigration(1));
    await v1.close();

    final upgraded = GiftDatabase(
      NativeDatabase(file),
      saveLegacyTypes: (_) async => fail('옮길 유형이 없다'),
    );
    addTearDown(upgraded.close);

    expect(await upgraded.select(upgraded.people).get(), isEmpty);
    final tables = await upgraded
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    expect(tables.map((t) => t.read<String>('name')).toSet(), {
      'people',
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

  group('스키마 2 → 3', () {
    late File file;

    setUp(() async {
      final dir = Directory.systemTemp.createTempSync('gift_migration');
      addTearDown(() => dir.deleteSync(recursive: true));
      file = File('${dir.path}/gift.sqlite');
      final v2 = NativeDatabase(
        file,
        setup: (raw) => raw.execute('''
          CREATE TABLE people (id TEXT NOT NULL, name TEXT NOT NULL,
            phone TEXT NULL UNIQUE, created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL, PRIMARY KEY (id));
          CREATE TABLE event_types (id TEXT NOT NULL, name TEXT NOT NULL UNIQUE,
            is_builtin INTEGER NOT NULL DEFAULT 0, sort_order INTEGER NOT NULL,
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id));
          CREATE TABLE events (id TEXT NOT NULL,
            type_id TEXT NOT NULL REFERENCES event_types (id) ON DELETE RESTRICT,
            owner TEXT NOT NULL,
            owner_person_id TEXT NULL REFERENCES people (id) ON DELETE SET NULL,
            title TEXT NULL, occurred_on TEXT NOT NULL,
            created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
            PRIMARY KEY (id));
          CREATE TABLE entries (id TEXT NOT NULL,
            event_id TEXT NOT NULL REFERENCES events (id) ON DELETE CASCADE,
            person_id TEXT NOT NULL REFERENCES people (id) ON DELETE CASCADE,
            direction TEXT NOT NULL, amount INTEGER NULL CHECK (amount > 0),
            item TEXT NULL, memo TEXT NULL, created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL, PRIMARY KEY (id),
            CHECK (amount IS NOT NULL OR item IS NOT NULL));
          CREATE INDEX events_type_id ON events (type_id);
          CREATE INDEX events_occurred_on ON events (occurred_on);
          CREATE INDEX entries_event_id ON entries (event_id);
          CREATE INDEX entries_person_id ON entries (person_id);
          INSERT INTO people VALUES ('p', '민수', NULL,
            '2026-12-01T00:00:00.000Z', '2026-12-01T00:00:00.000Z');
          INSERT INTO event_types (id, name, is_builtin, sort_order) VALUES
            ('mine', '집들이', 0, 6), ('builtin.wedding', '결혼', 1, 0);
          INSERT INTO events VALUES ('e', 'mine', 'person', 'p', '새집',
            '2026-12-01', '2026-12-01T00:00:00.000Z',
            '2026-12-01T00:00:00.000Z');
          INSERT INTO entries VALUES ('r', 'e', 'p', 'given', 50000, NULL, '메모',
            '2026-12-01T00:00:00.000Z', '2026-12-01T00:00:00.000Z');
          PRAGMA user_version = 2;
        '''),
      );
      await v2.ensureOpen(_NoMigration(2));
      await v2.close();
    });

    test('유형은 순서대로 옮겨 적고, 사람 · 행사 · 기록은 그대로다', () async {
      var moved = <EventType>[];
      final upgraded = GiftDatabase(
        NativeDatabase(file),
        saveLegacyTypes: (types) async => moved = types,
      );
      addTearDown(upgraded.close);

      final event = await upgraded.select(upgraded.giftEvents).getSingle();
      expect(moved.map((t) => (t.id, t.name)), [
        ('builtin.wedding', '결혼'),
        ('mine', '집들이'),
      ]);
      expect((event.typeId, event.ownerPersonId, event.title), (
        'mine',
        'p',
        '새집',
      ));
      final entry = await upgraded.select(upgraded.giftEntries).getSingle();
      expect((entry.amount, entry.memo), (50000, '메모'));
      final names = {
        for (final r
            in await upgraded
                .customSelect('SELECT name FROM sqlite_master')
                .get())
          r.read<String>('name'),
      };
      expect(names, isNot(contains('event_types')));
      expect(names, containsAll(['events_type_id', 'events_occurred_on']));

      // 남은 외래 키는 그대로 동작한다.
      await upgraded.delete(upgraded.giftEvents).go();
      expect(await upgraded.select(upgraded.giftEntries).get(), isEmpty);
    });

    test('옮겨 적지 못하면 아무것도 지우지 않고, 다음에 다시 한다', () async {
      final failing = GiftDatabase(
        NativeDatabase(file),
        saveLegacyTypes: (_) async => throw StateError('쓰기 실패'),
      );
      await expectLater(
        failing.select(failing.giftEvents).get(),
        throwsA(anything),
      );
      await failing.close();

      var moved = 0;
      final again = GiftDatabase(
        NativeDatabase(file),
        saveLegacyTypes: (types) async => moved = types.length,
      );
      addTearDown(again.close);
      expect(await again.select(again.giftEntries).get(), hasLength(1));
      expect(moved, 2);
    });
  });
}

/// 만든 파일에 버전을 그대로 둔다.
class _NoMigration extends QueryExecutorUser {
  _NoMigration(this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/chat/database/chat_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

/// drift_dev 의 SchemaVerifier(api/migrations_native.dart)는 저장소의 drift 2.34.4 와
/// 컴파일되지 않는다(chat_database.dart 의 schemaVersion 주석). 그래서 같은 생성 도우미
/// (generated/, drift_schemas/chat/ 에서 만듦)로 v1 DB 를 파일에 만들고, ChatDatabase 로
/// 열어 올린 뒤 sqlite_master 를 도우미의 최신(v6) DB 와 비교한다.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final helper = GeneratedHelper();
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('chat_migration');
    file = File('${dir.path}/chat.sqlite');
  });
  tearDown(() => dir.delete(recursive: true));

  /// 테이블마다 열(이름 · 타입 · NOT NULL · 기본값 · PK) · 외래 키 · 인덱스(열 · unique).
  /// CREATE 문 글자는 도우미와 띄어쓰기가 달라 SchemaVerifier 처럼 PRAGMA 로 비교한다.
  Future<Map<String, Object>> schemaOf(GeneratedDatabase db) async {
    Future<List<Map<String, Object?>>> rows(String sql) async => [
      for (final r in await db.customSelect(sql).get()) r.data,
    ];

    final tables = await rows(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    return {
      for (final t in tables)
        t['name']! as String: {
          'columns': [
            for (final c in await rows("PRAGMA table_info('${t['name']}')"))
              [c['name'], c['type'], c['notnull'], c['dflt_value'], c['pk']],
          ],
          'foreignKeys': [
            for (final f in await rows(
              "PRAGMA foreign_key_list('${t['name']}')",
            ))
              [f['table'], f['from'], f['to'], f['on_update'], f['on_delete']],
          ],
          'indexes': {
            for (final i in await rows("PRAGMA index_list('${t['name']}')"))
              if (!(i['name']! as String).startsWith('sqlite_'))
                i['name']: [
                  i['unique'],
                  for (final c in await rows(
                    "PRAGMA index_info('${i['name']}')",
                  ))
                    c['name'],
                ],
          },
        },
    };
  }

  Future<Map<String, Object>> expectedLatest() async {
    final db = helper.databaseForVersion(NativeDatabase.memory(), 6);
    try {
      return await schemaOf(db);
    } finally {
      await db.close();
    }
  }

  Future<void> createV1(Future<void> Function(v1.DatabaseAtV1 db)? fill) async {
    final db =
        helper.databaseForVersion(NativeDatabase(file), 1) as v1.DatabaseAtV1;
    await db.customSelect('SELECT 1').get(); // onCreate 를 돌린다.
    await fill?.call(db);
    await db.close();
  }

  test('v1 → v6 이 스키마 v6 과 같다', () async {
    await createV1(null);

    final db = ChatDatabase(NativeDatabase(file));
    final migrated = await schemaOf(db);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    await db.close();

    final expected = await expectedLatest();
    expect(expected.keys, contains('wiki_notes'));
    expect((expected['wiki_notes']! as Map)['indexes'], {
      'wiki_notes_updated_at': [0, 'updated_at'],
    });
    expect(migrated, expected);
    expect(version.data.values.single, 6);
  });

  test('새로 만든 v6 도 스키마 v6 과 같다', () async {
    final db = ChatDatabase(NativeDatabase.memory());
    final created = await schemaOf(db);
    await db.close();

    expect(created, await expectedLatest());
  });

  test('v1 의 대화 · 턴 · 사용량 행이 v6 에 그대로 남는다', () async {
    final askedAt = DateTime(2026, 11, 1, 9);
    // v1 이 저장하던 모양(로컬 시각 + 오프셋 글).
    final mapper = ChatDatabase(NativeDatabase.memory());
    final at = mapper.typeMapping.mapToSqlVariable(askedAt)! as String;
    await mapper.close();
    expect(at, isNot(endsWith('Z')));
    await createV1((db) async {
      await db
          .into(db.conversations)
          .insert(
            v1.ConversationsCompanion.insert(
              id: 'c1',
              title: '제목',
              createdAt: at,
              updatedAt: at,
            ),
          );
      await db
          .into(db.chatTurns)
          .insert(
            v1.ChatTurnsCompanion.insert(
              conversationId: 'c1',
              seq: 1,
              question: 'q',
              answer: 'a',
              citedEntryIds: '["e1"]',
              vendor: 'anthropic',
              model: 'm',
              askedAt: at,
            ),
          );
      await db
          .into(db.chatUsage)
          .insert(
            v1.ChatUsageCompanion.insert(
              at: at,
              questionKey: 'k',
              vendor: 'anthropic',
              model: 'm',
              purpose: 'chat',
              round: 1,
              temporary: 0,
              inputTokens: 10,
              outputTokens: 5,
              cacheReadTokens: 2,
              cacheWriteTokens: 1,
            ),
          );
    });

    final db = ChatDatabase(NativeDatabase(file));
    final conversations = await db.select(db.conversations).get();
    final turns = await db.select(db.chatTurns).get();
    final usage = await db.select(db.chatUsageRows).get();
    final notes = await db.select(db.wikiNotes).get();
    await db.close();

    expect(conversations.single.id, 'c1');
    expect(conversations.single.title, '제목');
    expect(conversations.single.createdAt, askedAt);
    expect(turns.single.askedAt, askedAt);
    expect(turns.single.citedEntryIds, ['e1']);
    expect(turns.single.question, 'q');
    expect(usage.single.inputTokens, 10);
    expect(usage.single.questionKey, 'k');
    expect(notes, isEmpty);
  });

  test('v2 의 턴이 v6 으로 올라도 남고 attachments 는 빈 목록이다', () async {
    final askedAt = DateTime(2026, 11, 1, 9);
    final mapper = ChatDatabase(NativeDatabase.memory());
    final at = mapper.typeMapping.mapToSqlVariable(askedAt)! as String;
    await mapper.close();
    final old =
        helper.databaseForVersion(NativeDatabase(file), 2) as v2.DatabaseAtV2;
    await old.customSelect('SELECT 1').get();
    await old
        .into(old.conversations)
        .insert(
          v2.ConversationsCompanion.insert(
            id: 'c1',
            title: '제목',
            createdAt: at,
            updatedAt: at,
          ),
        );
    await old
        .into(old.chatTurns)
        .insert(
          v2.ChatTurnsCompanion.insert(
            conversationId: 'c1',
            seq: 1,
            question: 'q',
            answer: 'a',
            citedEntryIds: '[]',
            vendor: 'anthropic',
            model: 'm',
            askedAt: at,
          ),
        );
    await old.close();

    final db = ChatDatabase(NativeDatabase(file));
    final turns = await db.select(db.chatTurns).get();
    final schema = await schemaOf(db);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    await db.close();

    expect(turns.single.question, 'q');
    expect(turns.single.attachments, '[]');
    expect(schema, await expectedLatest());
    expect(version.data.values.single, 6);
  });

  test('v3 의 대화 · 메모가 v6 으로 올라도 남고 새 열은 null 이다', () async {
    final mapper = ChatDatabase(NativeDatabase.memory());
    final at =
        mapper.typeMapping.mapToSqlVariable(DateTime(2026, 11, 1, 9))!
            as String;
    await mapper.close();
    final old =
        helper.databaseForVersion(NativeDatabase(file), 3) as v3.DatabaseAtV3;
    await old.customSelect('SELECT 1').get();
    await old
        .into(old.conversations)
        .insert(
          v3.ConversationsCompanion.insert(
            id: 'c1',
            title: '제목',
            createdAt: at,
            updatedAt: at,
          ),
        );
    await old
        .into(old.wikiNotes)
        .insert(
          v3.WikiNotesCompanion.insert(
            title: 't',
            summary: 's',
            body: 'b',
            createdAt: at,
            updatedAt: at,
          ),
        );
    await old.close();

    final db = ChatDatabase(NativeDatabase(file));
    final conversation = await db.select(db.conversations).getSingle();
    final note = await db.select(db.wikiNotes).getSingle();
    final schema = await schemaOf(db);
    await db.close();

    // 예전 대화는 자동 기억이 돌아보지 않는다(null), 예전 메모는 직접 만든 것.
    expect(conversation.memorizedSeq, isNull);
    expect(note.autoMemory, isNull);
    expect(note.kind, isNull);
    expect(schema, await expectedLatest());
  });

  test('v4 의 메모가 v6 으로 올라도 남고 kind 는 null(보통 메모)이다', () async {
    final mapper = ChatDatabase(NativeDatabase.memory());
    final at =
        mapper.typeMapping.mapToSqlVariable(DateTime(2026, 12, 1, 9))!
            as String;
    await mapper.close();
    final old =
        helper.databaseForVersion(NativeDatabase(file), 4) as v4.DatabaseAtV4;
    await old.customSelect('SELECT 1').get();
    await old
        .into(old.wikiNotes)
        .insert(
          v4.WikiNotesCompanion.insert(
            title: 't',
            summary: 's',
            body: 'b',
            createdAt: at,
            updatedAt: at,
            autoMemory: const Value(1),
          ),
        );
    await old.close();

    final db = ChatDatabase(NativeDatabase(file));
    final note = await db.select(db.wikiNotes).getSingle();
    final schema = await schemaOf(db);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    await db.close();

    expect(note.title, 't');
    expect(note.autoMemory, isTrue);
    expect(note.kind, isNull);
    expect(schema, await expectedLatest());
    expect(version.data.values.single, 6);
  });

  test('v5 의 대화 · 턴이 v6 으로 오르면 persona_seq 는 0, 평가 열은 null 이다', () async {
    final mapper = ChatDatabase(NativeDatabase.memory());
    final at =
        mapper.typeMapping.mapToSqlVariable(DateTime(2026, 12, 1, 9))!
            as String;
    await mapper.close();
    final old =
        helper.databaseForVersion(NativeDatabase(file), 5) as v5.DatabaseAtV5;
    await old.customSelect('SELECT 1').get();
    await old
        .into(old.conversations)
        .insert(
          v5.ConversationsCompanion.insert(
            id: 'c1',
            title: '제목',
            createdAt: at,
            updatedAt: at,
          ),
        );
    await old
        .into(old.chatTurns)
        .insert(
          v5.ChatTurnsCompanion.insert(
            conversationId: 'c1',
            seq: 1,
            question: 'q',
            answer: 'a',
            citedEntryIds: '[]',
            vendor: 'anthropic',
            model: 'm',
            askedAt: at,
          ),
        );
    await old.close();

    final db = ChatDatabase(NativeDatabase(file));
    final conversation = await db.select(db.conversations).getSingle();
    final turn = await db.select(db.chatTurns).getSingle();
    final traits = await db.select(db.personaTraits).get();
    final schema = await schemaOf(db);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    await db.close();

    // 있던 대화도 성향 배우기가 돌아본다(0), 평가는 없다.
    expect(conversation.personaSeq, 0);
    expect(turn.rating, isNull);
    expect(turn.learnedRating, isNull);
    expect(turn.ratedAt, isNull);
    expect(traits, isEmpty);
    expect(schema, await expectedLatest());
    expect(version.data.values.single, 6);
  });
}

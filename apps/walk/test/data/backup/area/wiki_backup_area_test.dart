import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart'
    show OrderingTerm, Table, TableInfo, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/backup/area/drift_rows.dart';
import 'package:walk/data/backup/area/wiki_backup_area.dart';
import 'package:walk/data/chat/database/chat_database.dart';
import 'package:walk/domain/backup/backup_area_id.dart';
import 'package:walk/domain/backup/backup_failure.dart';
import 'package:walk/domain/chat/persona/persona_trait.dart';
import 'package:walk/domain/chat/entity/wiki_note_kind.dart';

import '../../../support/chat_db_seed.dart';

Future<BackupFailure?> _failureOf(Future<void> Function() body) async {
  try {
    await body();
  } on BackupException catch (e) {
    return e.failure;
  }
  return null;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late Directory staging;
  late ChatDatabase a;
  late ChatDatabase b;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('wiki_backup_area_test');
    staging = Directory('${tmp.path}/staging')..createSync();
    a = ChatDatabase(NativeDatabase.memory());
    b = ChatDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await a.close();
    await b.close();
    tmp.deleteSync(recursive: true);
  });

  Future<List<WikiNoteRow>> notesOf(ChatDatabase db) =>
      (db.select(db.wikiNotes)..orderBy([(n) => OrderingTerm.asc(n.id)])).get();

  test('wiki round trip keeps integer ids and autoincrement continues after '
      'max id', () async {
    SharedPreferences.setMockInitialValues({
      'walk.chat.wikiIndexSize': 'large',
      'walk.chat.retention': 'days30',
    });
    final prefsA = await SharedPreferences.getInstance();
    await insertConversation(a, 'c1');
    await insertWikiNote(a, 3, source: 'c1', title: '셋');
    await insertWikiNote(a, 12, title: '열둘');
    final areaA = WikiBackupArea(a, prefsA);

    final counts = await areaA.export(staging);
    expect(counts, {'notes': 2, 'persona': 0});
    expect(await areaA.counts(), counts);

    SharedPreferences.setMockInitialValues({'walk.chat.retention': 'days7'});
    final prefsB = await SharedPreferences.getInstance();
    await insertConversation(b, 'c1');
    // B 의 시퀀스가 백업보다 높아도 복원 뒤에는 백업의 최대 id 다음부터 이어진다.
    for (var i = 0; i < 20; i++) {
      await insertWikiNote(b, null);
    }
    final areaB = WikiBackupArea(b, prefsB);
    await areaB.validate(staging);
    await areaB.replace(staging);

    expect(await dumpTable(b, b.wikiNotes), await dumpTable(a, a.wikiNotes));
    expect((await notesOf(b)).map((n) => n.id), [3, 12]);
    expect(await insertWikiNote(b, null), 13);

    expect(prefsB.get('walk.chat.wikiIndexSize'), 'large');
    // 대화 설정은 위키 영역이 아니다.
    expect(prefsB.get('walk.chat.retention'), 'days7');
  });

  test('wiki restore nulls sourceConversationId whose conversation is '
      'absent', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await insertConversation(a, 'kept');
    await insertConversation(a, 'only-a');
    await insertWikiNote(a, 1, source: 'kept');
    await insertWikiNote(a, 2, source: 'only-a');
    await WikiBackupArea(a, prefs).export(staging);

    await insertConversation(b, 'kept');
    await WikiBackupArea(b, prefs).replace(staging);

    expect((await notesOf(b)).map((n) => n.sourceConversationId), [
      'kept',
      null,
    ]);
  });

  test('wiki round trip keeps the pinned kind and an old backup without '
      'kind restores as plain notes (2026-12-16)', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await insertWikiNote(a, 1, title: '내 취향');
    await insertWikiNote(a, 2);
    await (a.update(a.wikiNotes)..where((n) => n.id.equals(1))).write(
      const WikiNotesCompanion(kind: Value(WikiNoteKind.tasteProfile)),
    );
    await WikiBackupArea(a, prefs).export(staging);
    await WikiBackupArea(b, prefs).replace(staging);
    expect((await notesOf(b)).map((n) => n.kind), [
      WikiNoteKind.tasteProfile,
      null,
    ]);

    // v4 백업에는 kind 키가 없다 — 없는 컬럼은 null(보통 메모)로 들어간다.
    final rows = await dumpTable(a, a.wikiNotes);
    await deleteAllRows(b, b.wikiNotes);
    await insertRows(b, b.wikiNotes, [
      for (final r in rows) Map.of(r)..remove('kind'),
    ]);
    expect((await notesOf(b)).map((n) => n.kind), [null, null]);
  });

  test('wiki replace leaves conversations untouched', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await insertWikiNote(a, 1);
    await WikiBackupArea(a, prefs).export(staging);

    await insertConversation(b, 'c1');
    await insertTurn(b, 'c1', 1);
    await insertUsage(b);
    await insertWikiNote(b, 5, source: 'c1');
    final before = {
      for (final t in <TableInfo<Table, dynamic>>[
        b.conversations,
        b.chatTurns,
        b.chatUsageRows,
      ])
        t.actualTableName: await dumpTable(b, t),
    };

    await WikiBackupArea(b, prefs).replace(staging);

    expect({
      for (final t in <TableInfo<Table, dynamic>>[
        b.conversations,
        b.chatTurns,
        b.chatUsageRows,
      ])
        t.actualTableName: await dumpTable(b, t),
    }, before);
    expect((await notesOf(b)).map((n) => n.id), [1]);
  });

  test('replace into empty wiki then autoincrement starts after max', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await WikiBackupArea(a, prefs).export(staging);
    await insertWikiNote(b, 4);
    await WikiBackupArea(b, prefs).replace(staging);

    expect(await notesOf(b), isEmpty);
    expect(await insertWikiNote(b, null), 1);
  });

  test('replace removes wiki prefs the backup does not have', () async {
    SharedPreferences.setMockInitialValues({});
    final empty = await SharedPreferences.getInstance();
    await WikiBackupArea(a, empty).export(staging);

    SharedPreferences.setMockInitialValues({
      'walk.chat.wikiIndexSize': 'large',
    });
    final prefsB = await SharedPreferences.getInstance();
    await WikiBackupArea(b, prefsB).replace(staging);

    expect(prefsB.containsKey('walk.chat.wikiIndexSize'), isFalse);
  });

  Future<int> insertTrait(ChatDatabase db, String text, {int? id}) => db
      .into(db.personaTraits)
      .insert(
        PersonaTraitsCompanion.insert(
          id: id == null ? const Value.absent() : Value(id),
          category: PersonaCategory.style,
          body: text,
          strength: 3,
          createdAt: DateTime(2026, 12, 1),
          lastSeenAt: DateTime(2026, 12, 10),
        ),
      );

  test(
    'persona traits and prefs round trip, autoincrement continues',
    () async {
      SharedPreferences.setMockInitialValues({
        'walk.chat.personaLearn': false,
        'walk.chat.personaForgotten': ['장황한 서론'],
      });
      final prefsA = await SharedPreferences.getInstance();
      await insertTrait(a, '핵심부터 짧게', id: 4);
      await insertTrait(a, '표보다 문장', id: 9);
      final counts = await WikiBackupArea(a, prefsA).export(staging);
      expect(counts, {'notes': 0, 'persona': 2});

      SharedPreferences.setMockInitialValues({});
      final prefsB = await SharedPreferences.getInstance();
      for (var i = 0; i < 12; i++) {
        await insertTrait(b, 'b$i');
      }
      final areaB = WikiBackupArea(b, prefsB);
      await areaB.validate(staging);
      await areaB.replace(staging);

      expect(
        await dumpTable(b, b.personaTraits),
        await dumpTable(a, a.personaTraits),
      );
      expect(await insertTrait(b, '새 항목'), 10);
      expect(prefsB.getBool('walk.chat.personaLearn'), isFalse);
      expect(prefsB.getStringList('walk.chat.personaForgotten'), ['장황한 서론']);
    },
  );

  test(
    'backup without persona_traits (before v5) restores an empty profile',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await insertWikiNote(a, 1);
      await WikiBackupArea(a, prefs).export(staging);
      final file = File('${staging.path}/wiki/notes.json');
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      data.remove('persona_traits');
      file.writeAsStringSync(jsonEncode(data));

      await insertTrait(b, '지워질 항목');
      final areaB = WikiBackupArea(b, prefs);
      await areaB.validate(staging);
      await areaB.replace(staging);

      expect((await notesOf(b)).map((n) => n.id), [1]);
      expect(await b.select(b.personaTraits).get(), isEmpty);
    },
  );

  group('validate', () {
    late WikiBackupArea areaB;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await insertWikiNote(a, 1);
      await WikiBackupArea(a, prefs).export(staging);
      areaB = WikiBackupArea(b, prefs);
    });

    test('accepts a fresh export', () async {
      expect(await _failureOf(() => areaB.validate(staging)), isNull);
    });

    test('rejects note without integer id', () async {
      final file = File('${staging.path}/wiki/notes.json');
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      (data['wiki_notes'] as List).first['id'] = 'x';
      file.writeAsStringSync(jsonEncode(data));

      expect(
        await _failureOf(() => areaB.validate(staging)),
        BackupFailure.integrity,
      );
    });

    test('rejects missing or malformed notes.json', () async {
      final file = File('${staging.path}/wiki/notes.json');
      file.writeAsStringSync('[]');
      expect(
        await _failureOf(() => areaB.validate(staging)),
        BackupFailure.integrity,
      );

      file.deleteSync();
      expect(
        await _failureOf(() => areaB.validate(staging)),
        BackupFailure.integrity,
      );
    });
  });

  test('id and schema', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final area = WikiBackupArea(a, prefs);
    expect(area.id, BackupAreaId.wiki);
    expect(area.schema, {'chat': 6});
    expect(await area.estimatedBytes(), greaterThanOrEqualTo(0));
  });
}

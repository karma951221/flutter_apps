import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/backup/area/gift_backup_area.dart';
import 'package:walk/domain/backup/backup_area_id.dart';
import 'package:walk/domain/backup/backup_failure.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/note/entity/note_draft.dart';
import 'package:walk/domain/gift/note/entity/note_kind.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/record/entity/builtin_record_types.dart';
import 'package:walk/domain/gift/record/entity/record_draft.dart';

import '../../../support/gift_fakes.dart';

Future<BackupFailure?> _failureOf(Future<void> Function() body) async {
  try {
    await body();
  } on BackupException catch (e) {
    return e.failure;
  }
  return null;
}

void main() {
  late Directory root;
  late TestApp from;
  late TestApp to;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('gift_backup_area_test');
    from = TestApp();
    to = TestApp();

    // 사람 하나, 직접 만든 유형, 기록이 된 아이디어와 취향.
    final person = okOf(
      await from.people.save(
        const PersonDraft(name: '민수', phone: '010-1234-5678'),
      ),
    );
    final type = okOf(await from.records.addType('병문안', isCash: true));
    Future<String> note(NoteKind kind, String body) async => okOf(
      await from.notes.save(
        NoteDraft(personId: person.id, kind: kind, body: body),
      ),
    ).id;
    final idea = await note(NoteKind.idea, '이어폰');
    await note(NoteKind.like, '커피');
    RecordDraft draft(String typeId, {String title = '', int? amount}) =>
        RecordDraft(
          personId: person.id,
          typeId: typeId,
          title: title,
          amount: amount,
          occurredOn: CalendarDate(2026, 5, 2),
        );
    okOf(await from.records.save(draft(type.id, amount: 50000)));
    okOf(
      await from.records.saveFromIdea(
        idea,
        draft(BuiltinRecordTypes.gift, title: '이어폰'),
      ),
    );
    okOf(
      await from.records.setTypeHidden(
        BuiltinRecordTypes.allowance,
        hidden: true,
      ),
    );
  });

  tearDown(() async {
    await from.close();
    await to.close();
    root.deleteSync(recursive: true);
  });

  test('다른 기기로 복원하면 지금 것을 바꿔 넣고 연결까지 그대로다', () async {
    okOf(await to.people.save(const PersonDraft(name: '옛 사람')));
    final area = GiftBackupArea(from.db);
    expect(area.id, BackupAreaId.gift);
    expect(await area.counts(), {'people': 1, 'records': 2});
    expect(await area.export(root), {'people': 1, 'records': 2});

    final restore = GiftBackupArea(to.db);
    await restore.validate(root);
    await restore.replace(root);

    expect(
      okOf(await to.personRepository.getAll()),
      okOf(await from.personRepository.getAll()),
    );
    expect(
      okOf(await to.records.getEntries()),
      okOf(await from.records.getEntries()),
    );
    expect(
      okOf(await to.records.getTypes()),
      okOf(await from.records.getTypes()),
    );
    expect(okOf(await to.notes.getAll()), okOf(await from.notes.getAll()));
    expect(await restore.afterRestore(), isEmpty);
  });

  test('가리키는 것이 없거나 읽을 수 없는 값이면 integrity, 지금 것은 그대로', () async {
    okOf(await to.people.save(const PersonDraft(name: '옛 사람')));
    await GiftBackupArea(from.db).export(root);
    final file = File('${root.path}/gift/data.json');
    final original = file.readAsStringSync();
    final area = GiftBackupArea(to.db);

    Future<void> broken(
      String table,
      void Function(List<Map<String, Object?>> rows) change,
    ) async {
      final data = jsonDecode(original) as Map<String, Object?>;
      change((data[table]! as List).cast<Map<String, Object?>>());
      file.writeAsStringSync(jsonEncode(data));
      for (final body in [area.validate, area.replace]) {
        expect(
          await _failureOf(() => body(root)),
          BackupFailure.integrity,
          reason: table,
        );
      }
    }

    await broken('gift_records', (r) => r.first['person_id'] = 'nope');
    await broken('gift_records', (r) => r.first['type_id'] = 'nope');
    await broken('gift_records', (r) => r.first['direction'] = 'nope');
    await broken('gift_records', (r) => r.first['occurred_on'] = '2026-02-30');
    await broken('notes', (r) => r.first['kind'] = 'nope');
    await broken('notes', (r) => r.first['record_id'] = 'nope');
    await broken('people', (r) => r.first['relation'] = 'nope');
    // "선물했어요"가 기대는 유형이다.
    await broken(
      'record_types',
      (r) => r.removeWhere((t) => t['id'] == BuiltinRecordTypes.gift),
    );

    expect(okOf(await to.personRepository.getAll()).single.name, '옛 사람');
  });
}

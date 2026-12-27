import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/backup/area/gift_backup_area.dart';
import 'package:walk/domain/backup/backup_area_id.dart';
import 'package:walk/domain/backup/backup_failure.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/ledger_seed.dart';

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
  late GiftBackupArea area;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('gift_backup_area_test');
    from = TestApp();
    to = TestApp();
    area = GiftBackupArea(to.db, to.eventTypes);

    // 번호 있는 사람 · 직접 만든 유형 · 이름 붙인 행사 · 금액과 물건.
    okOf(
      await from.people.save(
        const PersonDraft(name: '민수', phone: '010-1234-5678'),
      ),
    );
    final type = okOf(await from.ledger.addType('집들이', shownNames: []));
    await from.addEntry('민수', type: type.id, item: '휴지');
    await from.addEntry(
      '지연',
      direction: Direction.received,
      amount: 80000,
      event: EventChoice.create(
        title: '우리 결혼식',
        date: CalendarDate(2025, 10, 18),
      ),
    );
  });

  tearDown(() async {
    await from.close();
    await to.close();
    root.deleteSync(recursive: true);
  });

  test('다른 기기로 복원하면 지금 것을 바꿔 넣고 연결까지 그대로다', () async {
    await to.addEntry('옛 사람', amount: 1);
    final source = GiftBackupArea(from.db, from.eventTypes);
    expect(source.id, BackupAreaId.gift);
    expect(source.schema, {'gift': 3});
    expect(await source.counts(), {'people': 2, 'records': 2});
    expect(await source.export(root), {'people': 2, 'records': 2});

    await area.validate(root);
    await area.replace(root);

    expect(await to.readLedger(), await from.readLedger());
    expect(await area.afterRestore(), isEmpty);
  });

  test('스키마 2 의 유형 행(시각 · is_builtin 이 있던 모양)도 읽는다', () async {
    await GiftBackupArea(from.db, from.eventTypes).export(root);
    final file = File('${root.path}/gift/data.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    for (final row in data['event_types']! as List) {
      (row as Map)
        ..['is_builtin'] = 1
        ..['created_at'] = '2026-12-25T00:00:00.000Z'
        ..['updated_at'] = '2026-12-25T00:00:00.000Z';
    }
    file.writeAsStringSync(jsonEncode(data));

    await area.replace(root);

    expect(await to.readLedger(), await from.readLedger());
  });

  test('지운 기본 유형은 복원해도 없고, 목록을 잃은 유형도 백업은 복원된다', () async {
    okOf(await from.ledger.deleteType(BuiltinEventTypes.holiday));
    from.eventTypes.types = [
      for (final t in from.eventTypes.load())
        if (t.isBuiltin) t,
    ];
    await GiftBackupArea(from.db, from.eventTypes).export(root);
    await area.replace(root);

    final types = (await to.readLedger()).types;
    expect(types.map((t) => t.id), isNot(contains(BuiltinEventTypes.holiday)));
    expect(types.last.name, '?');
  });

  test('주인을 지운 남의 행사도 복원된다', () async {
    final id = (await from.addEntry('민수', amount: 1)).eventId;
    await from.addEntry('지연', amount: 1, event: EventChoice.existing(id));
    final owner = await from.personNamed('민수');
    okOf(await from.ledger.deletePerson(owner.id, titleOf: (_) => '민수 결혼'));
    await GiftBackupArea(from.db, from.eventTypes).export(root);

    await area.validate(root);
    await area.replace(root);

    final event = (await to.readLedger()).events.firstWhere((e) => e.id == id);
    expect((event.owner, event.ownerPersonId), (EventOwner.person, null));
  });

  group('integrity 로 막고 지금 것은 그대로 둔다', () {
    Object? Function(List<Map<String, Object?>>) set(
      String column,
      Object? value,
    ) =>
        (rows) => rows.first[column] = value;

    for (final (what, table, change) in [
      ('없는 사람의 기록', 'entries', set('person_id', 'nope')),
      ('없는 행사의 기록', 'entries', set('event_id', 'nope')),
      ('모르는 방향', 'entries', set('direction', 'nope')),
      (
        '금액과 물건이 둘 다 빈 기록',
        'entries',
        (List<Map<String, Object?>> rows) => rows.first
          ..['amount'] = null
          ..['item'] = null,
      ),
      (
        '금액 없이 물건이 빈 글인 기록',
        'entries',
        (List<Map<String, Object?>> rows) => rows.first
          ..['amount'] = null
          ..['item'] = ' ',
      ),
      ('0원', 'entries', set('amount', 0)),
      ('숫자가 아닌 금액', 'entries', set('amount', '많이')),
      ('읽을 수 없는 시각', 'entries', set('created_at', '언젠가')),
      ('없는 유형의 행사', 'events', set('type_id', 'nope')),
      ('모르는 주인', 'events', set('owner', 'nope')),
      ('없는 사람이 주인인 행사', 'events', set('owner_person_id', 'nope')),
      ('없는 날짜', 'events', set('occurred_on', '2026-02-30')),
      ('이름 없는 사람', 'people', set('name', null)),
      ('이름 없는 유형', 'event_types', set('name', ' ')),
      (
        '유형이 하나도 없음',
        'event_types',
        (List<Map<String, Object?>> rows) => rows.clear(),
      ),
      (
        '겹친 유형',
        'event_types',
        (List<Map<String, Object?>> rows) => rows[1]['id'] = rows[0]['id'],
      ),
    ]) {
      test(what, () async {
        await to.addEntry('옛 사람', amount: 1);
        final before = await to.readLedger();
        await GiftBackupArea(from.db, from.eventTypes).export(root);
        final file = File('${root.path}/gift/data.json');
        final data =
            jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
        change((data[table]! as List).cast<Map<String, Object?>>());
        file.writeAsStringSync(jsonEncode(data));

        for (final body in [area.validate, area.replace]) {
          expect(await _failureOf(() => body(root)), BackupFailure.integrity);
        }
        expect(await to.readLedger(), before);
      });
    }
  });
}

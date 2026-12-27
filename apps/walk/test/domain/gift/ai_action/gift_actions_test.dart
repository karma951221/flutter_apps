import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/gift/ai_action/gift_actions.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';
import 'package:walk/domain/gift/ledger/entity/entry_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/person_ref.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/ledger_seed.dart';

void main() {
  late TestApp app;
  late GiftActions actions;

  setUp(() {
    app = TestApp();
    actions = GiftActions(app.ledger, app.clock);
  });

  tearDown(() => app.close());

  Future<AiActionOutcome> run(String name, Map<String, Object?> input) =>
      actions.actions.firstWhere((a) => a.name == name).perform(input);

  Future<AiActionDone> done(String name, Map<String, Object?> input) async {
    final out = await run(name, input);
    expect(out, isA<AiActionDone>(), reason: '$out');
    return out as AiActionDone;
  }

  Future<List<GiftEntry>> entries() async => (await app.readLedger()).entries;

  test('도구 이름은 gift_ 접두사 · 진행 줄 종류는 appAction', () {
    expect(actions.actions.map((a) => a.name), [
      'gift_list',
      'gift_create',
      'gift_update',
      'gift_delete',
    ]);
    for (final a in actions.actions) {
      expect(chatToolKindOf(a.name), ChatToolKind.appAction);
    }
  });

  group('gift_list', () {
    setUp(() async {
      await app.addEntry('김민수', amount: 100000, on: CalendarDate(2026, 5, 2));
      await app.addEntry(
        '김민수',
        direction: Direction.received,
        type: BuiltinEventTypes.birthday,
        item: '핸드크림',
        on: CalendarDate(2026, 8, 1),
      );
      await app.addEntry('이영희', amount: 50000, on: CalendarDate(2025, 3, 1));
    });

    test('새것부터 주고, 합계는 준 것 · 받은 것을 나눠 센다', () async {
      final echo = (await done('gift_list', {})).echo;
      expect((echo['entries']! as List).map((e) => (e as Map)['date']), [
        '2026-08-01',
        '2026-05-02',
        '2025-03-01',
      ]);
      expect(echo['totals'], {
        'given': {'amount': 150000, 'entries': 2, 'amountless': 0},
        'received': {'amount': 0, 'entries': 1, 'amountless': 1},
      });
    });

    test('사람 · 방향 · 유형 · 기간 · 말로 거른다', () async {
      Future<int> count(Map<String, Object?> input) async =>
          ((await done('gift_list', input)).echo['entries']! as List).length;
      expect(await count({'person': '민수'}), 2);
      expect(await count({'person': '민수', 'direction': 'given'}), 1);
      expect(await count({'type': 'wedding'}), 2);
      expect(await count({'type': '생일'}), 1);
      expect(await count({'from': '2026-01-01', 'to': '2026-05-02'}), 1);
      expect(await count({'query': '핸드'}), 1);
    });

    test('더 긴 이름으로 찾아도 비슷한 사람을 알려 준다', () async {
      final echo = (await done('gift_list', {'person': '이영희 부장'})).echo;
      expect(echo['entries'], isEmpty);
      expect((echo['people']! as List).single, containsPair('name', '이영희'));
    });

    test('전화번호는 싣지 않는다', () async {
      await app.people.save(
        const PersonDraft(name: '박철수', phone: '010-1234-5678'),
      );
      final echo = (await done('gift_list', {'person': '박철수'})).echo;
      expect(echo['people'], hasLength(1));
      expect(jsonEncode(echo), isNot(contains('5678')));
    });

    test('틀린 값은 까닭을 준다', () async {
      expect(
        await run('gift_list', {'type': '없는 유형'}),
        const AiActionOutcome.rejected('unknown_type'),
      );
      expect(
        await run('gift_list', {'from': '어제'}),
        const AiActionOutcome.rejected('invalid_date'),
      );
      expect(
        await run('gift_list', {'direction': '줌'}),
        const AiActionOutcome.rejected('invalid_direction'),
      );
    });
  });

  group('gift_create', () {
    const wedding = {
      'person': '민수',
      'direction': 'given',
      'type': 'wedding',
      'amount': 100000,
    };

    test('새 사람 · 행사와 함께 적고, 되돌리면 아무것도 남지 않는다', () async {
      final out = await done('gift_create', wedding);
      final receipt = out.receipt!;
      expect(receipt.area, AiActionArea.gift);
      expect(receipt.verb, AiActionVerb.given);
      expect(receipt.title, '민수 · ₩100,000');
      expect(receipt.when, DateTime(2026, 12, 25));
      expect(out.echo, containsPair('type', 'wedding'));
      expect(await entries(), hasLength(1));

      expect(await receipt.undo!(), isTrue);
      final ledger = await app.readLedger();
      expect(ledger.entries, isEmpty);
      expect(ledger.events, isEmpty);
      expect(ledger.people, isEmpty);
    });

    test('있던 사람은 되돌려도 남는다', () async {
      await app.personNamed('민수');
      final receipt = (await done('gift_create', wedding)).receipt!;
      expect(await receipt.undo!(), isTrue);
      expect((await app.readLedger()).people, hasLength(1));
    });

    test('그사이 고쳤으면 되돌리지 않는다', () async {
      final receipt = (await done('gift_create', wedding)).receipt!;
      final entry = (await entries()).single;
      app.clock.value = app.clock.value.add(const Duration(minutes: 1));
      await done('gift_update', {'entry_id': entry.id, 'amount': 70000});
      expect(await receipt.undo!(), isFalse);
      expect((await entries()).single.amount, 70000);
    });

    test('같은 이름이면 그 사람, 비슷하거나 겹치면 만들지 않는다', () async {
      final person = await app.personNamed('김민수');
      expect(
        await run('gift_create', wedding),
        const AiActionOutcome.rejected('similar_person'),
      );
      await done('gift_create', {...wedding, 'person': '김민수'});
      expect((await entries()).single.personId, person.id);

      await done('gift_create', {...wedding, 'new_person': true});
      expect((await app.readLedger()).people, hasLength(2));

      await app.people.save(const PersonDraft(name: '김민수'));
      expect(
        await run('gift_create', {...wedding, 'person': '김민수'}),
        const AiActionOutcome.rejected('ambiguous_person'),
      );
      await done('gift_create', {
        'person_id': person.id,
        'direction': 'received',
        'type': 'birthday',
        'item': '신발',
      });
      expect(
        (await entries()).where((e) => e.personId == person.id),
        hasLength(2),
      );
    });

    test('만든 유형은 이름으로 쓴다', () async {
      await app.ledger.addType('집들이', shownNames: const []);
      final out = await done('gift_create', {...wedding, 'type': '집들이'});
      expect(out.echo['type'], '집들이');
      expect((await done('gift_list', {})).echo['types'], [
        'wedding',
        'funeral',
        'birthday',
        'first_birthday',
        'holiday',
        'other',
        '집들이',
      ]);
    });

    test('빠지거나 틀린 값은 저장하지 않는다', () async {
      final cases = <String, Map<String, Object?>>{
        'person_required': {...wedding, 'person': ' '},
        'person_not_found': {...wedding, 'person_id': 'x'},
        'invalid_direction': {...wedding, 'direction': null},
        'unknown_type': {...wedding, 'type': null},
        'amount_or_item_required': {...wedding, 'amount': 0},
        'invalid_date': {...wedding, 'date': '2026-02-30'},
        'invalid_person': {...wedding, 'person': '가' * 31},
      };
      for (final MapEntry(key: code, value: input) in cases.entries) {
        expect(
          await run('gift_create', input),
          AiActionOutcome.rejected(code),
        );
      }
      for (final amount in [-1, 1.5, '5만', 1000000000000]) {
        expect(
          await run('gift_create', {...wedding, 'amount': amount}),
          const AiActionOutcome.rejected('invalid_amount'),
        );
      }
      expect((await app.readLedger()).people, isEmpty);
    });
  });

  group('gift_update', () {
    test('준 값만 바꾸고, 되돌리면 그대로', () async {
      final before = await app.addEntry('민수', amount: 100000, item: '화환');
      final stored = (await entries()).single;
      final receipt = (await done('gift_update', {
        'entry_id': before.id,
        'amount': 150000,
      })).receipt!;
      expect(receipt.verb, AiActionVerb.updated);
      expect((await entries()).single.amount, 150000);
      expect((await entries()).single.item, '화환');

      expect(await receipt.undo!(), isTrue);
      expect((await entries()).single, stored);
    });

    test('방향 · 유형을 바꾸면 행사를 다시 찾고, 되돌리면 지워진 행사도 돌아온다', () async {
      await app.addEntry('민수', amount: 100000);
      final before = await app.readLedger();
      final receipt = (await done('gift_update', {
        'entry_id': before.entries.single.id,
        'direction': 'received',
        'type': 'birthday',
      })).receipt!;
      final after = await app.readLedger();
      expect(after.events.single.typeId, BuiltinEventTypes.birthday);
      expect(after.entries.single.direction, Direction.received);

      expect(await receipt.undo!(), isTrue);
      final back = await app.readLedger();
      expect(back.events, before.events);
      expect(back.entries, before.entries);
    });

    test('없는 기록 · 바뀐 것 없음 · 둘 다 비움', () async {
      final entry = await app.addEntry('민수', amount: 100000);
      expect(
        await run('gift_update', {'entry_id': 'x', 'amount': 1}),
        const AiActionOutcome.rejected('not_found'),
      );
      expect(
        await run('gift_update', {'entry_id': entry.id, 'amount': 100000}),
        const AiActionOutcome.rejected('no_change'),
      );
      expect(
        await run('gift_update', {'entry_id': entry.id, 'amount': 0}),
        const AiActionOutcome.rejected('amount_or_item_required'),
      );
    });
  });

  group('gift_delete', () {
    test('확인해야 지우고, 되돌리면 행사까지 그대로', () async {
      final a = await app.addEntry('민수', amount: 100000);
      final b = await app.addEntry('영희', amount: 50000);
      final before = await app.readLedger();

      final out =
          await run('gift_delete', {
                'entry_ids': [a.id, b.id],
              })
              as AiActionNeedsConfirm;
      expect(out.preview.count, 2);
      expect(
        out.preview.titles,
        unorderedEquals([
          '민수 · ₩100,000 · 2026-12-25',
          '영희 · ₩50,000 · 2026-12-25',
        ]),
      );
      expect(await entries(), hasLength(2));

      final receipt = ((await out.apply()) as AiActionDone).receipt!;
      expect(receipt.verb, AiActionVerb.deleted);
      expect(receipt.count, 2);
      expect((await app.readLedger()).events, isEmpty);

      expect(await receipt.undo!(), isTrue);
      final back = await app.readLedger();
      expect(back.entries, unorderedEquals(before.entries));
      expect(back.events, unorderedEquals(before.events));
    });

    test('한 행사의 여러 기록도 되돌리고, 사람이 지워졌으면 false', () async {
      final person = await app.personNamed('민수');
      Future<GiftEntry> received(String name) => app.addEntry(
        name,
        direction: Direction.received,
        type: BuiltinEventTypes.birthday,
        amount: 10000,
      );
      final a = await received('민수');
      final b = await received('영희');
      expect(a.eventId, b.eventId);
      final out =
          await run('gift_delete', {
                'entry_ids': [a.id, b.id],
              })
              as AiActionNeedsConfirm;
      final receipt = ((await out.apply()) as AiActionDone).receipt!;
      await app.ledger.deletePerson(person.id, titleOf: (_) => '');
      expect(await receipt.undo!(), isFalse);
      expect((await entries()).single.id, b.id);
    });

    test('틀린 id', () async {
      expect(
        await run('gift_delete', {'entry_ids': <String>[]}),
        const AiActionOutcome.rejected('invalid_ids'),
      );
      expect(
        await run('gift_delete', {
          'entry_ids': ['x'],
        }),
        const AiActionOutcome.rejected('not_found'),
      );
    });
  });

  test('이름 붙인 행사의 기록은 금액만 고쳐도 그 행사에 남는다', () async {
    final person = await app.personNamed('민수');
    final entry = okOf(
      await app.ledger.saveEntry(
        EntryDraft(
          person: PersonRef.existing(person),
          typeId: BuiltinEventTypes.wedding,
          amount: 100000,
          event: EventChoice.create(
            date: CalendarDate(2026, 5, 2),
            title: '민수네 둘째 결혼',
          ),
        ),
      ),
    );
    final out = await done('gift_update', {
      'entry_id': entry.id,
      'amount': 200000,
    });
    expect(out.echo['event_title'], '민수네 둘째 결혼');
    expect(out.echo['date'], '2026-05-02');
  });
}

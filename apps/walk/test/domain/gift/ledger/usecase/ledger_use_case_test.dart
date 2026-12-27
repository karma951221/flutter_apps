import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/entry_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/entity/ledger.dart';
import 'package:walk/domain/gift/ledger/entity/person_ref.dart';
import 'package:walk/domain/gift/person/entity/person.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';

import '../../../../support/gift_fakes.dart';

void main() {
  late TestApp app;
  final today = CalendarDate(2026, 12, 25);

  setUp(() => app = TestApp());
  tearDown(() => app.close());

  PersonRef contact(String name, String? phone, {String? fill}) =>
      PersonRef.contact(name: name, phone: phone, fillPersonId: fill);

  EntryDraft draft({
    String? id,
    PersonRef? person = const PersonRef.named('민수'),
    Direction direction = Direction.given,
    String typeId = BuiltinEventTypes.wedding,
    int? amount,
    String item = '',
    String memo = '',
    EventChoice? event,
  }) => EntryDraft(
    id: id,
    person: person,
    direction: direction,
    typeId: typeId,
    amount: amount,
    item: item,
    memo: memo,
    event: event ?? EventChoice.auto(today),
  );

  Future<Ledger> ledger() async => okOf(await app.ledger.get());
  Future<(int, int, int)> sizes() async {
    final l = await ledger();
    return (l.people.length, l.events.length, l.entries.length);
  }

  Future<Person> person(String name, {String phone = ''}) async =>
      okOf(await app.people.save(PersonDraft(name: name, phone: phone)));
  Future<GiftEntry> saved(EntryDraft d) async =>
      okOf(await app.ledger.saveEntry(d));

  group('기록 저장', () {
    test('새 연락처 · 새 행사 · 기록이 함께 저장된다', () async {
      final e = await saved(
        draft(
          person: contact('민수', '010-1234-5678'),
          amount: 100000,
          item: ' 화환 ',
          memo: ' ',
        ),
      );
      final l = await ledger();
      expect(await sizes(), (1, 1, 1));
      expect(l.entries.single, e);
      expect((e.amount, e.item, e.memo), (100000, '화환', null));
      final who = l.people.single;
      expect((who.name, who.phone), ('민수', '01012345678'));
      final event = l.eventOf(e);
      expect(
        (event.owner, event.ownerPersonId, event.title, event.occurredOn),
        (EventOwner.person, who.id, null, today),
      );
    });

    test('받으면 내 행사, 명절이면 주인 없는 행사가 생긴다', () async {
      final mine = await saved(draft(direction: Direction.received, amount: 1));
      final holiday = await saved(
        draft(typeId: BuiltinEventTypes.holiday, amount: 1),
      );
      final l = await ledger();
      expect(
        [mine, holiday].map(l.eventOf).map((e) => (e.owner, e.ownerPersonId)),
        [(EventOwner.me, null), (EventOwner.none, null)],
      );
    });

    test('맞는 행사가 있으면 붙이고 날짜는 그대로 둔다', () async {
      final p = PersonRef.existing(await person('민수'));
      final first = await saved(draft(person: p, amount: 1));
      final second = await saved(
        draft(
          person: p,
          item: '화환',
          event: EventChoice.auto(CalendarDate(2026, 1, 1)),
        ),
      );
      expect(second.eventId, first.eventId);
      expect((await ledger()).events.single.occurredOn, today);
    });

    test('새 행사로 만들기는 비슷한 행사가 있어도 붙이지 않는다', () async {
      final p = PersonRef.existing(await person('민수'));
      await saved(draft(person: p, amount: 1));
      final e = await saved(
        draft(
          person: p,
          amount: 1,
          event: EventChoice.create(date: today, title: ' 두 번째 결혼식 '),
        ),
      );
      final l = await ledger();
      expect(l.events, hasLength(2));
      expect(l.eventOf(e).title, '두 번째 결혼식');
    });

    test('새 행사로 만들 때 이름이 비거나 길면 giveEventTitleLength', () async {
      for (final title in [' ', '가' * 51]) {
        final result = await app.ledger.saveEntry(
          draft(
            amount: 1,
            event: EventChoice.create(date: today, title: title),
          ),
        );
        expect(codeOf(result), FailureCode.giveEventTitleLength);
      }
      expect(await sizes(), (0, 0, 0));
    });

    test('없는 유형이면 사람도 행사도 남지 않는다', () async {
      final result = await app.ledger.saveEntry(
        draft(typeId: 'gone', amount: 1),
      );
      expect(codeOf(result), FailureCode.targetNotFound);
      expect(await sizes(), (0, 0, 0));
    });

    test('기록 쓰기가 실패하면 사람도 행사도 남지 않는다', () async {
      final now = app.clock.now();
      final result = await app.ledgerRepository.saveEntry((
        newPerson: Person(id: 'p', name: '민수', createdAt: now, updatedAt: now),
        updatedPerson: null,
        newEvent: GiftEvent(
          id: 'e',
          typeId: BuiltinEventTypes.wedding,
          owner: EventOwner.me,
          occurredOn: today,
          createdAt: now,
          updatedAt: now,
        ),
        // 금액도 물건도 없어 표가 거부한다. 사람과 행사는 이미 들어간 뒤다.
        entry: GiftEntry(
          id: 'g',
          eventId: 'e',
          personId: 'p',
          direction: Direction.given,
          createdAt: now,
          updatedAt: now,
        ),
      ));
      expect(result, isA<Err<void>>());
      expect(await sizes(), (0, 0, 0));
    });

    test('고른 행사가 그사이 지워졌으면 targetNotFound, 아무것도 쓰지 않는다', () async {
      final result = await app.ledger.saveEntry(
        draft(amount: 1, event: const EventChoice.existing('gone')),
      );
      expect(codeOf(result), FailureCode.targetNotFound);
      expect(await sizes(), (0, 0, 0));
    });

    test('고른 사람이나 고치던 기록이 그사이 지워졌으면 targetNotFound', () async {
      final gone = await person('민수');
      okOf(await app.ledger.deletePerson(gone.id, titleOf: (_) => ''));
      for (final d in [
        draft(person: PersonRef.existing(gone), amount: 1),
        draft(person: contact('민수', '01012345678', fill: gone.id), amount: 1),
        draft(id: 'gone', amount: 1),
      ]) {
        expect(
          codeOf(await app.ledger.saveEntry(d)),
          FailureCode.targetNotFound,
        );
      }
      expect(await sizes(), (0, 0, 0));
    });

    test('금액도 물건도 없으면 giveEntryEmpty', () async {
      for (final d in [draft(), draft(item: '  '), draft(amount: 0)]) {
        expect(
          codeOf(await app.ledger.saveEntry(d)),
          FailureCode.giveEntryEmpty,
        );
      }
    });

    test('물건이 있으면 0원은 비운 것으로 본다', () async {
      expect((await saved(draft(amount: 0, item: '커피'))).amount, isNull);
    });

    test('사람을 고르지 않거나 이름이 비면 막는다', () async {
      expect(
        codeOf(await app.ledger.saveEntry(draft(person: null, amount: 1))),
        FailureCode.recordPersonRequired,
      );
      expect(
        codeOf(
          await app.ledger.saveEntry(
            draft(person: const PersonRef.named(' '), amount: 1),
          ),
        ),
        FailureCode.personNameLength,
      );
    });
  });

  group('연락처 맞추기', () {
    test('그사이 등록된 번호면 그 사람에게 적는다', () async {
      final known = await person('김민수', phone: '01012345678');
      final nameOnly = await person('민수');
      final e = await saved(
        draft(
          // 다른 사람과 같다고 답했어도 번호가 이미 있는 쪽이 이긴다.
          person: contact('민수', '+82 10-1234-5678', fill: nameOnly.id),
          amount: 1,
        ),
      );
      final l = await ledger();
      expect(e.personId, known.id);
      expect(l.people, unorderedEquals([known, nameOnly]));
    });

    test('같은 사람이라고 답하면 번호를 채운다', () async {
      final known = await person('민수');
      app.clock.value = app.clock.value.add(const Duration(days: 1));
      final e = await saved(
        draft(
          person: contact('민수', '010-1234-5678', fill: known.id),
          amount: 1,
        ),
      );
      final who = (await ledger()).people.single;
      expect((e.personId, who.phone), (known.id, '01012345678'));
      expect(
        (who.createdAt, who.updatedAt),
        (known.createdAt, app.clock.value),
      );
    });

    test('그사이 다른 번호가 적힌 사람의 번호는 덮지 않는다', () async {
      final known = await person('민수', phone: '01099998888');
      final e = await saved(
        draft(person: contact('민수', '01012345678', fill: known.id), amount: 1),
      );
      expect(e.personId, known.id);
      expect((await ledger()).people.single, known);
    });

    test('번호로 볼 수 없으면 이름만 저장한다', () async {
      await saved(draft(person: contact('민수', '-'), amount: 1));
      expect((await ledger()).people.single.phone, isNull);
    });
  });

  group('기록 고치기 · 지우기', () {
    test('사람을 바꾸면 빈 자동 행사는 지워진다', () async {
      final first = await saved(draft(amount: 1));
      app.clock.value = app.clock.value.add(const Duration(hours: 1));
      final moved = await saved(
        draft(id: first.id, person: const PersonRef.named('지연'), amount: 2),
      );
      final l = await ledger();
      expect((l.people.length, l.events.length, l.entries.length), (2, 1, 1));
      expect(l.ownerOf(l.events.single)?.name, '지연');
      expect(moved.id, first.id);
      expect(
        (moved.createdAt, moved.updatedAt),
        (first.createdAt, app.clock.value),
      );
      expect(l.entries.single, moved);
    });

    test('마지막 기록을 지우면 자동 행사도 지워진다', () async {
      final p = PersonRef.existing(await person('민수'));
      final a = await saved(draft(person: p, amount: 1));
      final b = await saved(draft(person: p, amount: 2));
      okOf(await app.ledger.deleteEntry(a.id));
      expect(await sizes(), (1, 1, 1));
      okOf(await app.ledger.deleteEntry(b.id));
      expect(await sizes(), (1, 0, 0));
    });

    test('이름을 붙인 행사는 비어도 남는다', () async {
      final event = okOf(
        await app.ledger.saveEvent(
          EventDraft(
            typeId: BuiltinEventTypes.wedding,
            owner: EventOwner.me,
            title: '내 결혼',
            date: today,
          ),
        ),
      );
      final e = await saved(
        draft(
          direction: Direction.received,
          amount: 1,
          event: EventChoice.existing(event.id),
        ),
      );
      okOf(await app.ledger.deleteEntry(e.id));
      expect((await ledger()).events, [event]);
    });
  });

  group('행사', () {
    EventDraft eventDraft({
      String? id,
      String title = '',
      EventOwner owner = EventOwner.me,
      PersonRef? ownerPerson,
      String typeId = BuiltinEventTypes.wedding,
      CalendarDate? date,
    }) => EventDraft(
      id: id,
      typeId: typeId,
      owner: owner,
      ownerPerson: ownerPerson,
      title: title,
      date: date ?? today,
    );

    test('새 행사는 1~50자 이름이 있어야 한다', () async {
      for (final title in ['', ' ', '가' * 51]) {
        expect(
          codeOf(await app.ledger.saveEvent(eventDraft(title: title))),
          FailureCode.giveEventTitleLength,
        );
      }
      okOf(await app.ledger.saveEvent(eventDraft(title: '가' * 50)));
    });

    test('남의 행사는 주인이 있어야 하고 새 주인도 함께 저장된다', () async {
      expect(
        codeOf(
          await app.ledger.saveEvent(
            eventDraft(title: '결혼', owner: EventOwner.person),
          ),
        ),
        FailureCode.recordPersonRequired,
      );
      final event = okOf(
        await app.ledger.saveEvent(
          eventDraft(
            title: '결혼',
            owner: EventOwner.person,
            ownerPerson: const PersonRef.named('민수'),
          ),
        ),
      );
      expect((await ledger()).ownerOf(event)?.name, '민수');
    });

    test('저장이 실패하면 새 주인도 남지 않는다', () async {
      final result = await app.ledger.saveEvent(
        eventDraft(
          title: '결혼',
          typeId: 'gone',
          owner: EventOwner.person,
          ownerPerson: const PersonRef.named('민수'),
        ),
      );
      expect(codeOf(result), FailureCode.targetNotFound);
      expect(await sizes(), (0, 0, 0));
    });

    test('명절은 누구의 것으로 적어도 주인이 없다', () async {
      final event = okOf(
        await app.ledger.saveEvent(
          eventDraft(title: '추석', typeId: BuiltinEventTypes.holiday),
        ),
      );
      expect(event.owner, EventOwner.none);
    });

    test('고칠 때 이름을 비우면 자동 이름, 기록이 없으면 비울 수 없다', () async {
      final event = okOf(await app.ledger.saveEvent(eventDraft(title: '내 결혼')));
      expect(
        codeOf(await app.ledger.saveEvent(eventDraft(id: event.id))),
        FailureCode.giveEventTitleLength,
      );
      final e = await saved(
        draft(
          direction: Direction.received,
          amount: 1,
          event: EventChoice.existing(event.id),
        ),
      );
      final moved = CalendarDate(2025, 10, 18);
      final edited = okOf(
        await app.ledger.saveEvent(eventDraft(id: event.id, date: moved)),
      );
      expect((edited.title, edited.occurredOn), (null, moved));
      // 행사를 지웠다 넣으면 기록이 함께 사라진다.
      expect((await ledger()).entries, [e]);
      expect((await ledger()).events, [edited]);
    });

    test('없는 행사를 고치면 targetNotFound', () async {
      expect(
        codeOf(await app.ledger.saveEvent(eventDraft(id: 'x', title: 'x'))),
        FailureCode.targetNotFound,
      );
    });

    test('행사를 지우면 기록도 지워진다', () async {
      final e = await saved(draft(amount: 1));
      okOf(await app.ledger.deleteEvent(e.eventId));
      expect(await sizes(), (1, 0, 0));
    });

    test('주인을 지운 행사는 주인 없이도 고치지만 이름은 비울 수 없다', () async {
      final e = await saved(draft(amount: 1));
      final owner = (await ledger()).people.single;
      await saved(
        draft(
          person: const PersonRef.named('지연'),
          amount: 1,
          event: EventChoice.existing(e.eventId),
        ),
      );
      okOf(await app.ledger.deletePerson(owner.id, titleOf: (_) => '민수 결혼'));

      expect(
        codeOf(
          await app.ledger.saveEvent(
            eventDraft(id: e.eventId, owner: EventOwner.person),
          ),
        ),
        FailureCode.giveEventTitleLength,
      );
      final edited = okOf(
        await app.ledger.saveEvent(
          eventDraft(id: e.eventId, owner: EventOwner.person, title: '민수네 결혼'),
        ),
      );
      expect((edited.owner, edited.ownerPersonId), (EventOwner.person, null));
      // 유형을 바꾸면 다른 일이므로 주인을 다시 고른다.
      expect(
        codeOf(
          await app.ledger.saveEvent(
            eventDraft(
              id: e.eventId,
              typeId: BuiltinEventTypes.birthday,
              owner: EventOwner.person,
              title: '민수네 잔치',
            ),
          ),
        ),
        FailureCode.recordPersonRequired,
      );
    });

    test('명절이 아닌 행사는 주인 없이 저장할 수 없다', () async {
      expect(
        codeOf(
          await app.ledger.saveEvent(
            eventDraft(title: '결혼', owner: EventOwner.none),
          ),
        ),
        FailureCode.recordPersonRequired,
      );
    });
  });

  group('사람 지우기', () {
    test('주인을 지우면 다른 기록이 있는 행사는 이름을 굳혀 남긴다', () async {
      final mine = await saved(draft(amount: 1));
      final owner = (await ledger()).people.single;
      final other = await saved(
        draft(
          person: const PersonRef.named('지연'),
          amount: 1,
          event: EventChoice.existing(mine.eventId),
        ),
      );

      okOf(
        await app.ledger.deletePerson(
          owner.id,
          titleOf: (event) => event.ownerPersonId == owner.id ? '민수 결혼' : '?',
        ),
      );

      final l = await ledger();
      final event = l.events.single;
      expect(
        (event.title, event.owner, event.ownerPersonId),
        ('민수 결혼', EventOwner.person, null),
      );
      expect(l.entries, [other]);
      expect(l.people.single.name, '지연');
    });

    test('이름을 붙인 행사는 그 이름 그대로 남긴다', () async {
      final mine = await saved(
        draft(
          amount: 1,
          event: EventChoice.create(date: today, title: '민수의 날'),
        ),
      );
      await saved(
        draft(
          person: const PersonRef.named('지연'),
          amount: 1,
          event: EventChoice.existing(mine.eventId),
        ),
      );
      okOf(await app.ledger.deletePerson(mine.personId, titleOf: (_) => '?'));
      expect((await ledger()).events.single.title, '민수의 날');
    });

    test('주인을 지우면 다른 기록이 없는 행사는 이름이 있어도 지운다', () async {
      final e = await saved(
        draft(
          amount: 1,
          event: EventChoice.create(date: today, title: '민수의 날'),
        ),
      );
      okOf(await app.ledger.deletePerson(e.personId, titleOf: (_) => '?'));
      expect(await sizes(), (0, 0, 0));
    });

    test('지운 사람만 있던 내 자동 행사는 지우고, 이름을 붙인 내 행사는 남긴다', () async {
      final auto = await saved(draft(direction: Direction.received, amount: 1));
      final who = PersonRef.existing((await ledger()).people.single);
      final named = await saved(
        draft(
          person: who,
          direction: Direction.received,
          amount: 1,
          event: EventChoice.create(date: today, title: '내 결혼'),
        ),
      );
      okOf(await app.ledger.deletePerson(auto.personId, titleOf: (_) => '?'));
      expect((await ledger()).events.map((e) => e.id), [named.eventId]);
    });
  });

  group('유형', () {
    const shown = ['Wedding', 'Funeral'];

    test('더하면 맨 뒤에 붙는다', () async {
      final type = okOf(await app.ledger.addType(' 병문안 ', shownNames: shown));
      expect(type.name, '병문안');
      expect((await ledger()).types.last, type);
    });

    test('영어 화면에서 Wedding 은 겹치는 유형 이름이다', () async {
      okOf(await app.ledger.addType('Hospital', shownNames: shown));
      for (final name in ['Wedding', ' wedding ', 'HOSPITAL', '결혼']) {
        expect(
          codeOf(await app.ledger.addType(name, shownNames: shown)),
          FailureCode.recordTypeNameTaken,
        );
      }
    });

    test('이름은 1~12자다', () async {
      for (final name in [' ', '가' * 13]) {
        expect(
          codeOf(await app.ledger.addType(name, shownNames: shown)),
          FailureCode.recordTypeNameLength,
        );
      }
    });

    test('이름을 바꾼다. 자기 이름은 겹친 것이 아니다', () async {
      final type = okOf(await app.ledger.addType('gym', shownNames: shown));
      okOf(await app.ledger.renameType(type.id, 'Gym', shownNames: shown));
      expect((await ledger()).types.last.name, 'Gym');
      expect(
        codeOf(
          await app.ledger.renameType(type.id, 'funeral', shownNames: shown),
        ),
        FailureCode.recordTypeNameTaken,
      );
    });

    test('기본 유형은 이름을 바꿀 수 없지만 지울 수 있다', () async {
      const id = BuiltinEventTypes.other;
      expect(
        codeOf(await app.ledger.renameType(id, '그 밖', shownNames: shown)),
        FailureCode.recordTypeBuiltin,
      );
      okOf(await app.ledger.deleteType(id));
      expect((await ledger()).types, hasLength(5));
    });

    test('지운 기본 유형은 한국어 · 지금 언어 이름으로 되살아난다', () async {
      for (final name in ['장례', 'funeral']) {
        okOf(await app.ledger.deleteType(BuiltinEventTypes.funeral));
        final type = okOf(await app.ledger.addType(name, shownNames: shown));
        expect((type.id, type.name), (BuiltinEventTypes.funeral, '장례'));
      }
      expect((await ledger()).types, hasLength(6));
    });

    test('마지막 하나는 지울 수 없다', () async {
      final ids = [for (final t in (await ledger()).types) t.id];
      for (final id in ids.skip(1)) {
        okOf(await app.ledger.deleteType(id));
      }
      expect(
        codeOf(await app.ledger.deleteType(ids.first)),
        FailureCode.recordTypeLast,
      );
    });

    test('목록을 잃어도 행사가 쓰는 유형은 되살려 읽고, 이름을 바꾸면 저장된다', () async {
      final type = okOf(await app.ledger.addType('병문안', shownNames: shown));
      await saved(draft(typeId: type.id, amount: 1));
      app.eventTypes.types = null;
      final lost = (await ledger()).types.last;
      expect((lost.id, lost.name), (type.id, '?'));
      okOf(await app.ledger.renameType(type.id, '병문안', shownNames: shown));
      expect(app.eventTypes.load().last.name, '병문안');
    });

    test('행사가 있는 유형은 지울 수 없다', () async {
      final type = okOf(await app.ledger.addType('병문안', shownNames: shown));
      final e = await saved(draft(typeId: type.id, amount: 1));
      expect(
        codeOf(await app.ledger.deleteType(type.id)),
        FailureCode.recordTypeInUse,
      );
      okOf(await app.ledger.deleteEvent(e.eventId));
      okOf(await app.ledger.deleteType(type.id));
      expect((await ledger()).types, hasLength(6));
    });
  });

  test('watch 는 유형만 바꿔도 알린다', () async {
    final seen = <int>[];
    final sub = app.ledger.watch().listen((r) => seen.add(okOf(r).types.length));
    addTearDown(sub.cancel);
    await pumpEventQueue();
    okOf(await app.ledger.addType('병문안', shownNames: const []));
    await pumpEventQueue();
    expect(seen, [6, 7]);
  });

  test('watch 는 쓰기마다 짝이 맞는 스냅샷을 낸다', () async {
    final seen = <Ledger>[];
    final sub = app.ledger.watch().listen((r) => seen.add(okOf(r)));
    addTearDown(sub.cancel);
    await pumpEventQueue();
    expect(seen.single.entries, isEmpty);

    final e = await saved(draft(amount: 1));
    await pumpEventQueue();
    okOf(await app.ledger.deletePerson(e.personId, titleOf: (_) => '?'));
    await pumpEventQueue();

    // 기록만 있고 행사나 사람이 없는 순간이 있으면 여기서 던진다.
    for (final l in seen) {
      for (final entry in l.entries) {
        l.typeOf(l.eventOf(entry));
        l.personOf(entry);
      }
    }
    expect(seen.map((l) => l.entries.length), containsAllInOrder([0, 1, 0]));
    expect(seen.last.people, isEmpty);
  });

  test('목록은 사람 이름순, 행사는 새 날짜부터', () async {
    for (final (name, day) in [('지연', 1), ('민수', 3), ('하나', 2)]) {
      await saved(
        draft(
          person: PersonRef.named(name),
          amount: 1,
          event: EventChoice.auto(CalendarDate(2026, 5, day)),
        ),
      );
    }
    final l = await ledger();
    expect(l.people.map((p) => p.name), ['민수', '지연', '하나']);
    expect(l.events.map((e) => e.occurredOn.day), [3, 2, 1]);
  });
}

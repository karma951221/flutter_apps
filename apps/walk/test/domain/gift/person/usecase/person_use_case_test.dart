import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/person/entity/contact_candidate.dart';
import 'package:walk/domain/gift/person/entity/device_contact.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';

import '../../../../support/gift_fakes.dart';
import '../../../../support/ledger_seed.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());
  tearDown(() => app.close());

  group('저장', () {
    test('이름 · 번호를 다듬는다', () async {
      final person = okOf(
        await app.people.save(
          const PersonDraft(name: ' 민수 ', phone: '+82 10-1234-5678'),
        ),
      );
      expect(person.name, '민수');
      expect(person.phone, '01012345678');
      expect(okOf(await app.people.get(person.id)), person);
    });

    test('이름은 1~30자', () async {
      for (final name in ['', '  ', 'ㄱ' * 31]) {
        expect(
          codeOf(await app.people.save(PersonDraft(name: name))),
          FailureCode.personNameLength,
        );
      }
      okOf(await app.people.save(PersonDraft(name: '👨‍👩‍👧' * 30)));
    });

    test('적은 모양이 달라도 같은 번호는 두 번 등록되지 않는다', () async {
      final first = okOf(
        await app.people.save(
          const PersonDraft(name: '민수', phone: '010-1234-5678'),
        ),
      );
      const again = PersonDraft(name: '김민수', phone: '+82 10-1234-5678');
      expect(
        codeOf(await app.people.save(again)),
        FailureCode.personPhoneTaken,
      );
      expect(okOf(await app.people.findByPhone(again.phone))?.id, first.id);
    });

    test('번호로 볼 수 없으면 거부한다', () async {
      expect(
        codeOf(
          await app.people.save(const PersonDraft(name: '민수', phone: '없음')),
        ),
        FailureCode.personPhoneInvalid,
      );
    });

    test('번호 없는 사람은 여럿 둘 수 있다', () async {
      okOf(await app.people.save(const PersonDraft(name: '이모')));
      okOf(await app.people.save(const PersonDraft(name: '고모')));
      expect(okOf(await app.people.watchAll().first).map((p) => p.name), [
        '고모',
        '이모',
      ]);
    });

    test('번호를 그대로 두고 고칠 수 있고, 기록은 남는다', () async {
      final person = okOf(
        await app.people.save(
          const PersonDraft(name: '민수', phone: '010-1234-5678'),
        ),
      );
      await app.addEntry('민수', amount: 100000);
      app.clock.value = app.clock.value.add(const Duration(days: 1));

      final edited = okOf(
        await app.people.save(
          PersonDraft(id: person.id, name: '김민수', phone: '010-1234-5678'),
        ),
      );

      expect(edited.createdAt, person.createdAt);
      expect(edited.updatedAt, isNot(person.updatedAt));
      expect((await app.readLedger()).entries.single.personId, person.id);
    });

    test('번호를 지우면 null 이 된다', () async {
      final person = okOf(
        await app.people.save(
          const PersonDraft(name: '민수', phone: '010-1234-5678'),
        ),
      );
      okOf(await app.people.save(PersonDraft(id: person.id, name: '민수')));
      expect(okOf(await app.people.get(person.id))?.phone, isNull);
    });

    test('지워진 사람은 고칠 수 없다', () async {
      expect(
        codeOf(
          await app.people.save(const PersonDraft(id: 'gone', name: '민수')),
        ),
        FailureCode.targetNotFound,
      );
    });
  });

  group('연락처 목록', () {
    DeviceContact contact(String name, List<ContactPhone> phones) =>
        DeviceContact(id: name, name: name, phones: phones);
    ContactPhone phone(String raw, {bool mobile = false}) =>
        (raw: raw, isMobileLabel: mobile);

    Future<List<ContactCandidate>> load(List<DeviceContact> contacts) async {
      app.contacts.result = Ok(contacts);
      return okOf(await app.people.contactCandidates());
    }

    test('휴대폰 번호 → 휴대폰 라벨 → 첫 번호 순으로 고른다', () async {
      final list = await load([
        contact('가', [
          phone('02-123-4567', mobile: true),
          phone('010-1111-2222'),
        ]),
        contact('나', [
          phone('02-123-4568'),
          phone('+1 415 555 0100', mobile: true),
        ]),
        contact('다', [phone('02-123-4569'), phone('031-123-4567')]),
        contact('라', [phone('없음')]),
      ]);
      expect(list.map((c) => c.phone), [
        '01011112222',
        '+14155550100',
        '021234569',
        null,
      ]);
    });

    test('번호 하나라도 등록돼 있으면 등록된 사람이다', () async {
      okOf(
        await app.people.save(
          const PersonDraft(name: '집', phone: '02-123-4567'),
        ),
      );
      final list = await load([
        contact('민수', [phone('010-1111-2222'), phone('+82 2 123 4567')]),
        contact('영희', [phone('010-3333-4444')]),
      ]);
      expect(list.map((c) => c.isRegistered), [true, false]);
    });

    test('번호 없는 연락처는 번호 없이 등록된 같은 이름과 견준다', () async {
      okOf(await app.people.save(const PersonDraft(name: '이모')));
      okOf(
        await app.people.save(
          const PersonDraft(name: '고모', phone: '010-1111-2222'),
        ),
      );
      final list = await load([contact('고모', []), contact('이모', [])]);
      expect(list.map((c) => c.isRegistered), [false, true]);
    });

    test('이름 없는 연락처는 빼고 긴 이름은 자른다', () async {
      final list = await load([contact(' ', []), contact('긴' * 40, [])]);
      expect(list.single.name, '긴' * 30);
    });
  });
}

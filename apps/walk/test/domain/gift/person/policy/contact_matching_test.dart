import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/person/entity/contact_candidate.dart';
import 'package:walk/domain/gift/person/entity/device_contact.dart';
import 'package:walk/domain/gift/person/entity/person.dart';
import 'package:walk/domain/gift/person/entity/relation.dart';
import 'package:walk/domain/gift/person/policy/contact_matching.dart';

Person person(String id, String name, [String? phone]) => Person(
  id: id,
  name: name,
  phone: phone,
  relation: Relation.other,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

DeviceContact contact(String name, [List<String> phones = const []]) =>
    DeviceContact(
      id: name,
      name: name,
      phones: [for (final p in phones) (raw: p, isMobileLabel: true)],
    );

ContactCandidate match(DeviceContact c, List<Person> people) =>
    matchContacts([c], people).single;

void main() {
  group('registeredPersonId', () {
    test('번호가 같은 사람이다 — 이름이 달라도', () {
      final result = match(contact('김민수', ['+82 10-1234-5678']), [
        person('p1', '민수', '01012345678'),
      ]);
      expect(result.registeredPersonId, 'p1');
      expect(result.isRegistered, isTrue);
    });

    test('저장할 번호의 주인을 다른 번호의 주인보다 앞세운다', () {
      final result = match(contact('가', ['02-123-4567', '010-1111-2222']), [
        person('home', '집', '021234567'),
        person('mobile', '폰', '01011112222'),
      ]);
      expect(result.registeredPersonId, 'mobile');
    });

    test('번호 없는 연락처는 번호 없는 같은 이름이다', () {
      final people = [
        person('a', '고모', '01011112222'),
        person('b', '이모'),
      ];
      expect(match(contact('고모'), people).registeredPersonId, isNull);
      expect(match(contact('이모'), people).registeredPersonId, 'b');
    });

    test('같은 이름은 30자로 자른 뒤에 견준다', () {
      final result = match(contact(' ${'긴' * 40} '), [person('a', '긴' * 30)]);
      expect(result.registeredPersonId, 'a');
    });
  });

  group('sameNamePersonId', () {
    test('번호 있는 연락처와 같은 이름의 번호 없는 사람이 하나면 그 사람이다', () {
      final result = match(contact('민수', ['010-1234-5678']), [
        person('a', '민수'),
        person('b', '민수', '01099998888'),
      ]);
      expect(result.sameNamePersonId, 'a');
      expect(result.isRegistered, isFalse);
    });

    test('둘 이상이면 가릴 수 없어 비운다', () {
      final result = match(contact('민수', ['010-1234-5678']), [
        person('a', '민수'),
        person('b', '민수'),
      ]);
      expect(result.sameNamePersonId, isNull);
    });

    test('등록된 연락처와 번호 없는 연락처에는 없다', () {
      final people = [person('a', '민수'), person('b', '김', '01012345678')];
      expect(
        match(contact('민수', ['010-1234-5678']), people).sameNamePersonId,
        isNull,
      );
      expect(match(contact('민수'), people).sameNamePersonId, isNull);
    });
  });
}

import 'package:core/core.dart';

import '../../common/text.dart';
import '../../person/entity/person.dart';
import '../../person/entity/relation.dart';
import '../../person/policy/person_validator.dart';
import '../../person/policy/phone_number.dart';
import '../entity/person_ref.dart';

/// 고른 사람을 저장할 모습으로 바꾼 것. 새로 만들거나 고칠 때만 그 칸이 있다.
typedef ResolvedPerson = ({
  Person person,
  Person? newPerson,
  Person? updatedPerson,
});

/// [people] 은 지금 저장된 사람이다. 고르는 사이 지워졌으면 `targetNotFound`.
///
/// 번호가 같으면 이름이 달라도 그 사람이다 — 새로 만들면 준 것과 받은 것이 둘로 갈린다.
Result<ResolvedPerson> resolvePerson(
  PersonRef ref,
  List<Person> people, {
  required IdGenerator ids,
  required DateTime now,
}) {
  Person? byId(String id) => people.where((p) => p.id == id).firstOrNull;

  Result<ResolvedPerson> existing(Person? person) => person == null
      ? const Err(Failure.notFound(failureCode: FailureCode.targetNotFound))
      : Ok((person: person, newPerson: null, updatedPerson: null));

  Result<ResolvedPerson> create(String rawName, String? phone) {
    final name = rawName.trim();
    final length = textLength(name);
    if (length < 1 || length > PersonLimits.name) {
      return const Err(
        Failure.validation(failureCode: FailureCode.personNameLength),
      );
    }
    final person = Person(
      id: ids.newId(),
      name: name,
      phone: phone,
      relation: Relation.other,
      createdAt: now,
      updatedAt: now,
    );
    return Ok((person: person, newPerson: person, updatedPerson: null));
  }

  switch (ref) {
    case ExistingPerson(:final person):
      return existing(byId(person.id));
    case NamedPerson(:final name):
      return create(name, null);
    case ContactPerson(:final name, phone: final raw, :final fillPersonId):
      final phone = raw == null ? null : normalizePhone(raw);
      if (phone != null) {
        final owner = people.where((p) => p.phone == phone).firstOrNull;
        if (owner != null) return existing(owner);
      }
      if (fillPersonId == null) return create(name, phone);
      final known = byId(fillPersonId);
      // 그사이 다른 번호를 적었으면 덮지 않는다.
      if (known == null || known.phone != null || phone == null) {
        return existing(known);
      }
      final filled = known.copyWith(phone: phone, updatedAt: now);
      return Ok((person: filled, newPerson: null, updatedPerson: filled));
  }
}

import 'package:core/core.dart';

import '../../entity/contact_candidate.dart';
import '../../entity/import_result.dart';
import '../../entity/person.dart';
import '../../entity/relation.dart';
import '../../repository/person_repository.dart';

/// 고른 연락처를 고른 순서대로 등록한다. 겹치는 번호는 앞 사람만 갖고 뒤 사람은 건너뛴다.
class ImportContactsScenario {
  const ImportContactsScenario(this._people, this._ids, this._clock);

  final PersonRepository _people;
  final IdGenerator _ids;
  final Clock _clock;

  Future<Result<ImportResult>> call(List<ContactCandidate> selected) async {
    // 목록을 띄워 둔 사이에 등록됐을 수 있어 다시 읽는다.
    final current = await _people.getAll();
    if (current case Err(:final failure)) return Err(failure);
    final registered = (current as Ok<List<Person>>).value;
    final phones = {for (final p in registered) ?p.phone};
    final phoneless = {
      for (final p in registered)
        if (p.phone == null) p.name,
    };

    final now = _clock.now();
    final people = <Person>[];
    for (final contact in selected) {
      final phone = contact.phone;
      final isNew = phone == null
          ? phoneless.add(contact.name)
          : phones.add(phone);
      if (!isNew) continue;
      people.add(
        Person(
          id: _ids.newId(),
          name: contact.name,
          phone: phone,
          relation: Relation.other,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    if (people.isNotEmpty) {
      final saved = await _people.insertAll(people);
      if (saved case Err(:final failure)) return Err(failure);
    }
    return Ok(
      ImportResult(people: people, skipped: selected.length - people.length),
    );
  }
}

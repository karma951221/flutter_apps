import 'package:core/core.dart';

import '../../../common/text.dart';
import '../../entity/person.dart';
import '../../entity/person_draft.dart';
import '../../policy/person_validator.dart';
import '../../policy/phone_number.dart';
import '../../repository/person_repository.dart';

class SavePersonScenario {
  const SavePersonScenario(this._people, this._ids, this._clock);

  final PersonRepository _people;
  final IdGenerator _ids;
  final Clock _clock;

  Future<Result<Person>> call(PersonDraft draft) async {
    if (validatePerson(draft) case final failure?) return Err(failure);

    Person? previous;
    if (draft.id case final id?) {
      switch (await _people.findById(id)) {
        case Err(:final failure):
          return Err(failure);
        case Ok(value: null):
          return const Err(
            Failure.notFound(failureCode: FailureCode.targetNotFound),
          );
        case Ok(:final value?):
          previous = value;
      }
    }

    final phone = normalizePhone(draft.phone);
    if (phone != null) {
      switch (await _people.findByPhone(phone)) {
        case Err(:final failure):
          return Err(failure);
        // 자기 번호를 그대로 두고 저장하는 것은 겹친 것이 아니다.
        case Ok(:final value?) when value.id != previous?.id:
          return const Err(
            Failure.validation(failureCode: FailureCode.personPhoneTaken),
          );
        case Ok():
          break;
      }
    }

    final now = _clock.now();
    final person = Person(
      id: previous?.id ?? _ids.newId(),
      name: draft.name.trim(),
      phone: phone,
      relation: draft.relation,
      memo: blankToNull(draft.memo),
      createdAt: previous?.createdAt ?? now,
      updatedAt: now,
    );
    final saved = previous == null
        ? await _people.insertAll([person])
        : await _people.update(person);
    return switch (saved) {
      Ok() => Ok(person),
      Err(:final failure) => Err(failure),
    };
  }
}

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/contact_candidate.dart';
import '../entity/device_contact.dart';
import '../entity/import_result.dart';
import '../entity/person.dart';
import '../entity/person_draft.dart';
import '../policy/contact_matching.dart';
import '../policy/phone_number.dart';
import '../repository/contact_source.dart';
import '../repository/person_repository.dart';
import 'scenario/import_contacts_scenario.dart';
import 'scenario/save_person_scenario.dart';

@lazySingleton
class PersonUseCase {
  PersonUseCase(this._people, this._contacts, IdGenerator ids, Clock clock)
    : _save = SavePersonScenario(_people, ids, clock),
      _import = ImportContactsScenario(_people, ids, clock);

  final PersonRepository _people;
  final ContactSource _contacts;
  final SavePersonScenario _save;
  final ImportContactsScenario _import;

  Stream<Result<List<Person>>> watchAll() => _people.watchAll();
  Stream<Result<Person?>> watchById(String id) => _people.watchById(id);
  Future<Result<Person?>> get(String id) => _people.findById(id);

  /// 적은 그대로의 번호로 찾는다. 번호로 볼 수 없으면 없음.
  Future<Result<Person?>> findByPhone(String raw) async {
    final phone = normalizePhone(raw);
    return phone == null ? const Ok(null) : _people.findByPhone(phone);
  }

  Future<Result<Person>> save(PersonDraft draft) => _save(draft);
  Future<Result<void>> delete(String id) => _people.delete(id);
  Future<Result<int>> recordCount(String id) => _people.recordCount(id);

  Future<Result<List<ContactCandidate>>> contactCandidates() async {
    final contacts = await _contacts.load();
    if (contacts case Err(:final failure)) return Err(failure);
    return switch (await _people.getAll()) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok(
        matchContacts((contacts as Ok<List<DeviceContact>>).value, value),
      ),
    };
  }

  Future<Result<ImportResult>> importContacts(
    List<ContactCandidate> selected,
  ) => _import(selected);
}

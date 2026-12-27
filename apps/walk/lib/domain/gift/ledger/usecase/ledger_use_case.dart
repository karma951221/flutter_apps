import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/entry_draft.dart';
import '../entity/event_draft.dart';
import '../entity/event_type.dart';
import '../entity/gift_entry.dart';
import '../entity/gift_event.dart';
import '../entity/ledger.dart';
import '../repository/ledger_repository.dart';
import 'scenario/delete_person_scenario.dart';
import 'scenario/manage_event_types_scenario.dart';
import 'scenario/save_entry_scenario.dart';
import 'scenario/save_event_scenario.dart';

@lazySingleton
class LedgerUseCase {
  LedgerUseCase(this._repository, IdGenerator ids, Clock clock)
    : _saveEntry = SaveEntryScenario(_repository, ids, clock),
      _saveEvent = SaveEventScenario(_repository, ids, clock),
      _deletePerson = DeletePersonScenario(_repository, clock),
      _types = ManageEventTypesScenario(_repository, ids);

  final LedgerRepository _repository;
  final SaveEntryScenario _saveEntry;
  final SaveEventScenario _saveEvent;
  final DeletePersonScenario _deletePerson;
  final ManageEventTypesScenario _types;

  Stream<Result<Ledger>> watch() => _repository.watch();
  Future<Result<Ledger>> get() => _repository.get();

  /// 새 사람과 새 행사도 함께 저장한다.
  Future<Result<GiftEntry>> saveEntry(EntryDraft draft) => _saveEntry(draft);
  Future<Result<void>> deleteEntry(String id) => _repository.deleteEntry(id);

  /// 고치거나 지운 기록을 [entry] 그대로 되돌린다. 함께 지워진 [event] 도 되살린다.
  /// 그사이 사람이 지워졌으면 `targetNotFound`.
  Future<Result<void>> restoreEntry(GiftEntry entry, GiftEvent event) async =>
      switch (await _repository.get()) {
        Err(:final failure) => Err(failure),
        Ok(value: final ledger) => _repository.saveEntry((
          newPerson: null,
          updatedPerson: null,
          newEvent: ledger.events.any((e) => e.id == event.id) ? null : event,
          entry: entry,
        )),
      };
  Future<Result<GiftEvent>> saveEvent(EventDraft draft) => _saveEvent(draft);

  /// 기록도 함께 지운다.
  Future<Result<void>> deleteEvent(String id) => _repository.deleteEvent(id);

  /// 기록도 함께 지운다. [titleOf] 는 남길 행사에 굳힐, 지금 보이는 이름이다.
  Future<Result<void>> deletePerson(
    String id, {
    required String Function(GiftEvent event) titleOf,
  }) => _deletePerson(id, titleOf: titleOf);

  /// [shownNames] 는 기본 유형의 지금 언어 이름.
  Future<Result<EventType>> addType(
    String name, {
    required List<String> shownNames,
  }) => _types.add(name, shownNames: shownNames);
  Future<Result<void>> renameType(
    String id,
    String name, {
    required List<String> shownNames,
  }) => _types.rename(id, name, shownNames: shownNames);
  Future<Result<void>> deleteType(String id) => _types.delete(id);
}

import 'package:core/core.dart';

import '../../../common/calendar_date.dart';
import '../../../common/text.dart';
import '../../entity/entry_draft.dart';
import '../../entity/event_choice.dart';
import '../../entity/gift_entry.dart';
import '../../entity/gift_event.dart';
import '../../entity/ledger.dart';
import '../../policy/event_matching.dart';
import '../../policy/ledger_validator.dart';
import '../../policy/person_resolution.dart';
import '../../repository/ledger_repository.dart';

/// 사람과 행사를 정하고 기록과 함께 한 번에 쓴다.
class SaveEntryScenario {
  const SaveEntryScenario(this._repository, this._ids, this._clock);

  final LedgerRepository _repository;
  final IdGenerator _ids;
  final Clock _clock;

  static const _notFound = Failure.notFound(
    failureCode: FailureCode.targetNotFound,
  );

  Future<Result<GiftEntry>> call(EntryDraft draft) async {
    if (validateEntry(draft) case final failure?) return Err(failure);
    // 화면이 들고 있는 것은 옛것일 수 있어 지금 것으로 정한다.
    final Ledger ledger;
    switch (await _repository.get()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        ledger = value;
    }

    final previous = ledger.entries.where((e) => e.id == draft.id).firstOrNull;
    if (draft.id != null && previous == null) return const Err(_notFound);

    final now = _clock.now();
    final ResolvedPerson who;
    switch (resolvePerson(draft.person!, ledger.people, ids: _ids, now: now)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        who = value;
    }

    final found = _findEvent(draft, ledger, who.person.id);
    if (found == null && draft.event is ExistingEvent) {
      return const Err(_notFound);
    }
    final newEvent = found == null
        ? _newEvent(draft, who.person.id, now)
        : null;

    final entry = GiftEntry(
      id: previous?.id ?? _ids.newId(),
      eventId: (found ?? newEvent!).id,
      personId: who.person.id,
      direction: draft.direction,
      amount: writtenAmount(draft.amount),
      item: blankToNull(draft.item),
      memo: blankToNull(draft.memo),
      createdAt: previous?.createdAt ?? now,
      updatedAt: now,
    );
    final saved = await _repository.saveEntry((
      newPerson: who.newPerson,
      updatedPerson: who.updatedPerson,
      newEvent: newEvent,
      entry: entry,
    ));
    return switch (saved) {
      Ok() => Ok(entry),
      Err(:final failure) => Err(failure),
    };
  }

  static GiftEvent? _findEvent(
    EntryDraft draft,
    Ledger ledger,
    String personId,
  ) => switch (draft.event) {
    AutoEvent(:final date) => findMatchingEvent(
      ledger.events,
      direction: draft.direction,
      personId: personId,
      typeId: draft.typeId,
      date: date,
    ),
    ExistingEvent(:final eventId) =>
      ledger.events.where((e) => e.id == eventId).firstOrNull,
    NewEvent() => null,
  };

  GiftEvent _newEvent(EntryDraft draft, String personId, DateTime now) {
    final (CalendarDate date, String? title) = switch (draft.event) {
      AutoEvent(:final date) => (date, null),
      NewEvent(:final date, :final title) => (date, title.trim()),
      ExistingEvent() => throw StateError('고른 행사는 새로 만들지 않는다'),
    };
    final owner = ownerFor(draft.direction, draft.typeId);
    return GiftEvent(
      id: _ids.newId(),
      typeId: draft.typeId,
      owner: owner,
      ownerPersonId: owner == EventOwner.person ? personId : null,
      title: title,
      occurredOn: date,
      createdAt: now,
      updatedAt: now,
    );
  }
}

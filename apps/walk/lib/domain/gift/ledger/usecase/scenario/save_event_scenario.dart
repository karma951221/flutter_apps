import 'package:core/core.dart';

import '../../../common/text.dart';
import '../../entity/event_draft.dart';
import '../../entity/event_type.dart';
import '../../entity/gift_event.dart';
import '../../entity/ledger.dart';
import '../../policy/ledger_validator.dart';
import '../../policy/person_resolution.dart';
import '../../repository/ledger_repository.dart';

class SaveEventScenario {
  const SaveEventScenario(this._repository, this._ids, this._clock);

  final LedgerRepository _repository;
  final IdGenerator _ids;
  final Clock _clock;

  Future<Result<GiftEvent>> call(EventDraft draft) async {
    final Ledger ledger;
    switch (await _repository.get()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        ledger = value;
    }

    final previous = ledger.events.where((e) => e.id == draft.id).firstOrNull;
    if (draft.id != null && previous == null) {
      return const Err(
        Failure.notFound(failureCode: FailureCode.targetNotFound),
      );
    }

    final owner = BuiltinEventTypes.isOwnerless(draft.typeId)
        ? EventOwner.none
        : draft.owner;
    final ownerPerson = owner == EventOwner.person ? draft.ownerPerson : null;
    final hasNoOwnerPerson = owner == EventOwner.person && ownerPerson == null;
    // 주인을 지운 행사는 주인 없이도 고칠 수 있다. 그 밖에는 주인을 골라야 한다.
    final ownerWasDeleted =
        previous?.owner == EventOwner.person && previous?.ownerPersonId == null;
    if (hasNoOwnerPerson && !ownerWasDeleted) {
      return const Err(
        Failure.validation(failureCode: FailureCode.recordPersonRequired),
      );
    }

    // 이름 없는 빈 행사는 자동 행사로 보여 곧 지워지고, 주인이 없으면 자동 이름을 만들 수 없다.
    final canBeBlank =
        previous != null &&
        ledger.entriesOf(previous.id).isNotEmpty &&
        !hasNoOwnerPerson;
    if (validateEventTitle(draft.title, canBeBlank: canBeBlank)
        case final failure?) {
      return Err(failure);
    }

    final now = _clock.now();
    ResolvedPerson? who;
    if (ownerPerson != null) {
      switch (resolvePerson(ownerPerson, ledger.people, ids: _ids, now: now)) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          who = value;
      }
    }

    final event = GiftEvent(
      id: previous?.id ?? _ids.newId(),
      typeId: draft.typeId,
      owner: owner,
      ownerPersonId: who?.person.id,
      title: blankToNull(draft.title),
      occurredOn: draft.date,
      createdAt: previous?.createdAt ?? now,
      updatedAt: now,
    );
    final saved = await _repository.saveEvent((
      newPerson: who?.newPerson,
      updatedPerson: who?.updatedPerson,
      event: event,
    ));
    return switch (saved) {
      Ok() => Ok(event),
      Err(:final failure) => Err(failure),
    };
  }
}

import 'package:core/core.dart';

import '../../entity/gift_event.dart';
import '../../entity/ledger.dart';
import '../../repository/ledger_repository.dart';

/// 사람과 그 기록을 지운다. 그 사람의 행사는 다른 사람의 기록이 있을 때만 남긴다.
class DeletePersonScenario {
  const DeletePersonScenario(this._repository, this._clock);

  final LedgerRepository _repository;
  final Clock _clock;

  /// [titleOf] 는 지금 화면에 보이는 이름. 주인이 사라지면 자동 이름을 만들 수 없어 굳힌다.
  Future<Result<void>> call(
    String id, {
    required String Function(GiftEvent event) titleOf,
  }) async {
    final Ledger ledger;
    switch (await _repository.get()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        ledger = value;
    }

    final now = _clock.now();
    final kept = <GiftEvent>[];
    final deleted = <String>[];
    for (final event in ledger.events) {
      if (event.ownerPersonId != id) continue;
      if (ledger.entriesOf(event.id).any((e) => e.personId != id)) {
        kept.add(
          event.copyWith(
            ownerPersonId: null,
            title: event.title ?? titleOf(event),
            updatedAt: now,
          ),
        );
      } else {
        deleted.add(event.id);
      }
    }
    return _repository.deletePerson((
      personId: id,
      keptEvents: kept,
      deletedEventIds: deleted,
    ));
  }
}

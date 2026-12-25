import 'package:core/core.dart';

import '../../../common/text.dart';
import '../../entity/gift_record.dart';
import '../../entity/record_draft.dart';
import '../../entity/record_type.dart';
import '../../policy/record_validator.dart';
import '../../repository/record_repository.dart';
import '../../repository/record_type_repository.dart';

class SaveRecordScenario {
  const SaveRecordScenario(this._records, this._types, this._ids, this._clock);

  final RecordRepository _records;
  final RecordTypeRepository _types;
  final IdGenerator _ids;
  final Clock _clock;

  static const _notFound = Failure.notFound(
    failureCode: FailureCode.targetNotFound,
  );

  /// [ideaId] 를 주면 새 기록을 그 아이디어와 잇는다.
  Future<Result<GiftRecord>> call(RecordDraft draft, {String? ideaId}) async {
    assert(ideaId == null || draft.id == null, '아이디어는 새 기록에만 잇는다');
    final types = await _types.getAll();
    if (types case Err(:final failure)) return Err(failure);
    final type = (types as Ok<List<RecordType>>).value
        .where((t) => t.id == draft.typeId)
        .firstOrNull;
    if (type == null) return const Err(_notFound);

    GiftRecord? previous;
    if (draft.id case final id?) {
      final found = await _records.findById(id);
      if (found case Err(:final failure)) return Err(failure);
      previous = (found as Ok<GiftRecord?>).value;
      if (previous == null) return const Err(_notFound);
    }

    // 기록의 사람은 만든 뒤 바꾸지 않는다.
    final personId = previous?.personId ?? draft.personId;
    final failure = validateRecord(draft.copyWith(personId: personId), type);
    if (failure != null) return Err(failure);

    final now = _clock.now();
    final amount = draft.amount;
    final record = GiftRecord(
      id: previous?.id ?? _ids.newId(),
      personId: personId!,
      direction: draft.direction,
      typeId: type.id,
      title: blankToNull(draft.title),
      amount: amount == 0 ? null : amount,
      occurredOn: draft.occurredOn,
      reason: blankToNull(draft.reason),
      memo: blankToNull(draft.memo),
      createdAt: previous?.createdAt ?? now,
      updatedAt: now,
    );
    final saved = await switch ((previous, ideaId)) {
      (null, null) => _records.insert(record),
      (null, final id?) => _records.insertFromIdea(record, id),
      _ => _records.update(record),
    };
    return switch (saved) {
      Ok() => Ok(record),
      Err(:final failure) => Err(failure),
    };
  }
}

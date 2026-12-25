import 'package:freezed_annotation/freezed_annotation.dart';

import '../../record/entity/direction.dart';
import 'event_choice.dart';
import 'person_ref.dart';

part 'entry_draft.freezed.dart';

@freezed
class EntryDraft with _$EntryDraft {
  /// null 이면 새 기록.
  @override
  final String? id;
  @override
  final PersonRef? person;
  @override
  final Direction direction;
  @override
  final String typeId;
  @override
  final int? amount;
  @override
  final String item;
  @override
  final String memo;
  @override
  final EventChoice event;

  const EntryDraft({
    this.id,
    this.person,
    this.direction = Direction.given,
    required this.typeId,
    this.amount,
    this.item = '',
    this.memo = '',
    required this.event,
  });
}

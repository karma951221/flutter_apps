import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/calendar_date.dart';
import 'direction.dart';

part 'record_draft.freezed.dart';

@freezed
class RecordDraft with _$RecordDraft {
  /// null 이면 새 기록.
  @override
  final String? id;
  @override
  final String? personId;
  @override
  final Direction direction;
  @override
  final String typeId;
  @override
  final String title;
  @override
  final int? amount;
  @override
  final CalendarDate occurredOn;
  @override
  final String reason;
  @override
  final String memo;

  const RecordDraft({
    this.id,
    this.personId,
    this.direction = Direction.given,
    required this.typeId,
    this.title = '',
    this.amount,
    required this.occurredOn,
    this.reason = '',
    this.memo = '',
  });
}

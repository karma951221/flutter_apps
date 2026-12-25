import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/calendar_date.dart';
import 'direction.dart';

part 'gift_record.freezed.dart';

@freezed
class GiftRecord with _$GiftRecord {
  @override
  final String id;
  @override
  final String personId;
  @override
  final Direction direction;
  @override
  final String typeId;
  @override
  final String? title;

  /// 원.
  @override
  final int? amount;
  @override
  final CalendarDate occurredOn;
  @override
  final String? reason;
  @override
  final String? memo;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  const GiftRecord({
    required this.id,
    required this.personId,
    required this.direction,
    required this.typeId,
    this.title,
    this.amount,
    required this.occurredOn,
    this.reason,
    this.memo,
    required this.createdAt,
    required this.updatedAt,
  });
}

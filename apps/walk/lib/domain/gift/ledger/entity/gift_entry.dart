import 'package:freezed_annotation/freezed_annotation.dart';

import '../../record/entity/direction.dart';

part 'gift_entry.freezed.dart';

/// 한 행사에서 한 사람과 주거나 받은 한 건. 날짜는 행사만 갖는다.
@freezed
class GiftEntry with _$GiftEntry {
  @override
  final String id;
  @override
  final String eventId;
  @override
  final String personId;
  @override
  final Direction direction;

  /// 원. [amount] 와 [item] 가운데 하나는 있다.
  @override
  final int? amount;
  @override
  final String? item;
  @override
  final String? memo;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  const GiftEntry({
    required this.id,
    required this.eventId,
    required this.personId,
    required this.direction,
    this.amount,
    this.item,
    this.memo,
    required this.createdAt,
    required this.updatedAt,
  });
}

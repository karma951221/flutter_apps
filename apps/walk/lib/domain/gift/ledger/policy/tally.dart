import 'package:freezed_annotation/freezed_annotation.dart';

import '../../record/entity/direction.dart';
import '../entity/gift_entry.dart';

part 'tally.freezed.dart';

/// 준 쪽이나 받은 쪽의 합계.
@freezed
class Side with _$Side {
  /// 적힌 금액의 합. 금액 없는 물건은 0원으로 보지 않고 [items] 로 센다.
  @override
  final int amount;
  @override
  final int items;
  @override
  final int entries;

  /// 서로 다른 사람 수.
  @override
  final int people;

  /// 금액 없는 물건 한 건뿐일 때 그 이름. 개수보다 이름이 알려 주는 것이 많다.
  @override
  final String? singleItem;

  const Side({
    required this.amount,
    required this.items,
    required this.entries,
    required this.people,
    this.singleItem,
  });

  bool get isEmpty => entries == 0;
}

/// 준 것과 받은 것. 차액은 내지 않는다.
@freezed
class Tally with _$Tally {
  @override
  final Side given;
  @override
  final Side received;

  const Tally({required this.given, required this.received});
}

/// 행사 · 사람 · 유형처럼 [keyOf] 로 묶은 합계. 기록이 없는 것은 들어 있지 않다.
Map<String, Tally> talliesBy(
  Iterable<GiftEntry> entries,
  String Function(GiftEntry entry) keyOf,
) {
  final groups = <String, List<GiftEntry>>{};
  for (final e in entries) {
    (groups[keyOf(e)] ??= []).add(e);
  }
  return groups.map((key, list) => MapEntry(key, tallyOf(list)));
}

Tally tallyOf(Iterable<GiftEntry> entries) {
  Side side(Direction direction) {
    final list = [
      for (final e in entries)
        if (e.direction == direction) e,
    ];
    final only = list.length == 1 ? list.single : null;
    return Side(
      amount: list.fold(0, (sum, e) => sum + (e.amount ?? 0)),
      items: list.where((e) => e.amount == null).length,
      entries: list.length,
      people: {for (final e in list) e.personId}.length,
      singleItem: only?.amount == null ? only?.item : null,
    );
  }

  return Tally(
    given: side(Direction.given),
    received: side(Direction.received),
  );
}

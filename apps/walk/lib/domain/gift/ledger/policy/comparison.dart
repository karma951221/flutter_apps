import 'package:freezed_annotation/freezed_annotation.dart';

import '../../record/entity/direction.dart';
import '../entity/event_type.dart';
import '../entity/gift_entry.dart';
import '../entity/ledger.dart';

part 'comparison.freezed.dart';

/// 반대쪽 기록을 몇 건까지 보이는지.
const _recentCount = 2;

/// 한 사람 비교의 한 줄. 같은 유형이면 행사와 날짜가 달라도 짝이다.
@freezed
class ComparisonRow with _$ComparisonRow {
  @override
  final EventType type;

  /// 해마다 오는 유형만 있다.
  @override
  final int? year;
  @override
  final List<GiftEntry> given;
  @override
  final List<GiftEntry> received;

  const ComparisonRow({
    required this.type,
    this.year,
    required this.given,
    required this.received,
  });
}

/// 반대쪽에서 보일 기록과 생략한 건수.
@freezed
class Counterpart with _$Counterpart {
  @override
  final List<GiftEntry> recent;
  @override
  final int more;

  const Counterpart({required this.recent, required this.more});
}

/// 유형 순, 유형 안에서는 새 해가 위.
List<ComparisonRow> compareWith(Ledger ledger, String personId) {
  final groups = <(String, int?), List<GiftEntry>>{};
  for (final e in _newestFirst(ledger, personId)) {
    final event = ledger.eventOf(e);
    final year = BuiltinEventTypes.isYearly(event.typeId)
        ? event.occurredOn.year
        : null;
    groups.putIfAbsent((event.typeId, year), () => []).add(e);
  }
  final rows = [
    for (final MapEntry(key: (typeId, year), value: list) in groups.entries)
      ComparisonRow(
        type: ledger.types.firstWhere((t) => t.id == typeId),
        year: year,
        given: [
          for (final e in list)
            if (e.direction == Direction.given) e,
        ],
        received: [
          for (final e in list)
            if (e.direction == Direction.received) e,
        ],
      ),
  ];
  return rows..sort((a, b) {
    final byType = a.type.sortOrder.compareTo(b.type.sortOrder);
    return byType != 0 ? byType : (b.year ?? 0).compareTo(a.year ?? 0);
  });
}

/// [direction] 의 반대쪽에서 같은 사람 · 같은 유형의 기록을 찾는다.
///
/// [excludeEntryId] 는 고치는 중인 기록이다.
Counterpart counterpartOf(
  Ledger ledger, {
  required String personId,
  required Direction direction,
  required String typeId,
  String? excludeEntryId,
}) {
  final found = [
    for (final e in _newestFirst(ledger, personId))
      if (e.direction != direction &&
          e.id != excludeEntryId &&
          ledger.eventOf(e).typeId == typeId)
        e,
  ];
  final recent = found.take(_recentCount).toList();
  return Counterpart(recent: recent, more: found.length - recent.length);
}

/// 그 사람의 기록을 행사 날짜, 만든 시각이 새로운 순으로.
List<GiftEntry> _newestFirst(Ledger ledger, String personId) =>
    [
      for (final e in ledger.entries)
        if (e.personId == personId) e,
    ]..sort((a, b) {
      final byDate = ledger
          .eventOf(b)
          .occurredOn
          .compareTo(ledger.eventOf(a).occurredOn);
      return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
    });

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/policy/comparison.dart';
import '../../../../domain/gift/record/entity/direction.dart';
import '../../common/event_label.dart';

/// 같은 유형으로 반대쪽에서 오간 지난 기록. 차액이나 갚으라는 말은 하지 않는다.
class CounterpartBanner extends StatelessWidget {
  const CounterpartBanner({
    required this.ledger,
    required this.counterpart,
    required this.type,
    required this.direction,
    required this.personName,
    super.key,
  });

  final Ledger ledger;

  /// 비어 있지 않다.
  final Counterpart counterpart;
  final EventType type;

  /// 지금 적는 방향. 띠는 그 반대쪽을 보인다.
  final Direction direction;
  final String personName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typeName = type.label(l10n);
    return AppBanner(
      icon: Icons.history,
      margin: EdgeInsets.zero,
      title: switch (direction) {
        Direction.given => l10n.walkGiveReceivedFrom(personName, typeName),
        Direction.received => l10n.walkGiveGivenTo(personName, typeName),
      },
      message: [
        for (final entry in counterpart.recent) _line(l10n, entry),
        if (counterpart.more > 0) l10n.walkGiveMoreEntries(counterpart.more),
      ].join('\n'),
    );
  }

  String _line(AppLocalizations l10n, GiftEntry entry) {
    final event = ledger.eventOf(entry);
    final what = entryLabel(l10n, entry);
    final name = eventLabel(l10n, event, type, ledger.ownerOf(event)?.name);
    // 이름 없는 명절은 "2026년 2월 명절"이라 연도가 이미 보인다.
    final showsYear = event.title == null && event.owner == EventOwner.none;
    return BuiltinEventTypes.isYearly(type.id) && !showsYear
        ? '${event.occurredOn.year} $what · $name'
        : '$what · $name';
  }
}

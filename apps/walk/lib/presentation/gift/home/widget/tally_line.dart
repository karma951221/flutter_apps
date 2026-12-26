import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/policy/tally.dart';
import '../../common/event_label.dart';

/// 준 것과 받은 것을 부르는 말.
enum TallyWording {
  /// 나간 것 · 들어온 것
  total,

  /// 나감 · 들어옴
  flow,

  /// 준 것 · 받은 것
  person,
}

/// 준 것과 받은 것을 나란히. 차액은 내지 않고 색으로 가르지 않는다.
///
/// 좁으면 다음 줄로 내려간다 — 금액은 줄이지 않는다.
class TallyLine extends StatelessWidget {
  const TallyLine({
    required this.tally,
    required this.wording,
    this.onlyPresent = false,
    this.showPeople = false,
    this.leading,
    super.key,
  });

  final Tally tally;
  final TallyWording wording;

  /// 오간 것이 없는 쪽은 뺀다. 아니면 "–" 로 보인다.
  final bool onlyPresent;

  /// 여럿이 오간 쪽에 사람 수를 붙인다.
  final bool showPeople;

  /// 같은 줄 앞에 둘 것(날짜).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (out, in_) = switch (wording) {
      TallyWording.total => (l10n.walkGiveTotalOut, l10n.walkGiveTotalIn),
      TallyWording.flow => (l10n.walkGiveOut, l10n.walkGiveIn),
      TallyWording.person => (l10n.walkGiveGiven, l10n.walkGiveReceived),
    };
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        ?leading,
        for (final (label, side) in [(out, tally.given), (in_, tally.received)])
          if (!onlyPresent || !side.isEmpty)
            Text(
              label(
                [
                  sideLabel(l10n, side),
                  if (showPeople && side.people > 1)
                    l10n.walkGivePeopleCount(side.people),
                ].join(' · '),
              ),
            ),
      ],
    );
  }
}

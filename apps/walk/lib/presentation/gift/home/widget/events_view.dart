import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/policy/tally.dart';
import '../../common/event_label.dart';
import '../../common/format.dart';
import 'tally_line.dart';

/// 행사를 연도별로 묶어 보인다. 첫 화면과 유형별 화면이 함께 쓴다.
class EventsView extends StatelessWidget {
  const EventsView({
    required this.ledger,
    required this.events,
    this.showTotal = false,
    this.onTap,
    super.key,
  });

  final Ledger ledger;

  /// 새 날짜순([Ledger.events] 의 순서). 비어 있지 않다.
  final List<GiftEvent> events;

  /// 맨 위에 모든 기록의 합계를 둔다.
  final bool showTotal;

  /// 없으면 행을 누를 수 없다.
  final void Function(GiftEvent event)? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = <String, List<GiftEntry>>{};
    for (final e in ledger.entries) {
      (entries[e.eventId] ??= []).add(e);
    }
    // 연도 머리(int)와 행사가 한 줄씩이다.
    final rows = <Object>[];
    int? year;
    for (final event in events) {
      if (event.occurredOn.year != year) {
        rows.add(year = event.occurredOn.year);
      }
      rows.add(event);
    }
    final total = showTotal ? 1 : 0;
    return ListView.builder(
      itemCount: rows.length + total,
      itemBuilder: (context, index) {
        if (index < total) return _total(context);
        return switch (rows[index - total]) {
          final GiftEvent event => _row(l10n, event, entries[event.id]),
          final year => AppSectionHeader(
            DateFormat.y(l10n.localeName).format(DateTime(year as int)),
          ),
        };
      },
    );
  }

  Widget _total(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      0,
    ),
    child: DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.titleSmall,
      child: TallyLine(
        tally: tallyOf(ledger.entries),
        wording: TallyWording.total,
      ),
    ),
  );

  Widget _row(
    AppLocalizations l10n,
    GiftEvent event,
    List<GiftEntry>? entries,
  ) => AppListTile(
    key: ValueKey(event.id),
    title: Text(
      eventLabel(
        l10n,
        event,
        ledger.typeOf(event),
        ledger.ownerOf(event)?.name,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    subtitle: TallyLine(
      tally: tallyOf(entries ?? const []),
      wording: TallyWording.flow,
      onlyPresent: true,
      showPeople: true,
      leading: Text(formatMonthDay(l10n, event.occurredOn)),
    ),
    onTap: onTap == null ? null : () => onTap!(event),
  );
}

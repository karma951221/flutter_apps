import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/policy/tally.dart';
import '../../common/event_label.dart';
import '../../event/page/type_events_page.dart';
import 'tally_line.dart';
import 'type_icon.dart';
import 'type_manage_sheet.dart';

/// 유형마다의 합계. 행사가 있는 유형만 보이고, 더하기 · 지우기는 머리 줄의 설정 버튼이 여는
/// 시트([showTypeManageSheet])에서 한다.
class TypesView extends StatelessWidget {
  const TypesView({required this.ledger, super.key});

  final Ledger ledger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typeOfEvent = {for (final e in ledger.events) e.id: e.typeId};
    final used = typeOfEvent.values.toSet();
    final tallies = talliesBy(ledger.entries, (e) => typeOfEvent[e.eventId]!);
    return ListView(
      children: [
        AppSectionHeader(
          l10n.walkGiveTypesHeader,
          trailing: IconButton(
            tooltip: l10n.walkGiveTypeManage,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => unawaited(showTypeManageSheet(context)),
          ),
        ),
        if (used.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xl),
            child: AppPlaceholder(
              icon: Icons.label_outline,
              message: l10n.walkGiveTypesEmpty,
            ),
          ),
        for (final type in ledger.types)
          if (used.contains(type.id))
            AppListTile(
              key: ValueKey(type.id),
              leading: Icon(eventTypeIcon(type)),
              title: Text(
                type.label(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: TallyLine(
                tally: tallies[type.id] ?? tallyOf(const []),
                wording: TallyWording.flow,
              ),
              onTap: () => unawaited(TypeEventsPage.open(context, type.id)),
            ),
      ],
    );
  }
}

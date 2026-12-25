import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/common/calendar_date.dart';
import '../../../../domain/gift/ledger/entity/direction.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/export/ledger_csv.dart';
import '../../../shell/widget/feature_menu.dart';
import '../../common/event_label.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../event/page/event_edit_page.dart';
import '../cubit/ledger_cubit.dart';

/// 주고받기 화면의 ⋮.
///
/// 앱바는 화면의 [LedgerCubit] 밖이라 여기서 하나 더 둔다. 내보낼 기록이 있는지 알아야 한다.
class GiftMenu extends StatelessWidget {
  const GiftMenu({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LedgerCubit(getIt()),
    child: BlocBuilder<LedgerCubit, Loadable<Ledger>>(
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        final ledger = state.valueOrNull;
        return FeatureMenu(
          entries: [
            FeatureMenuEntry(
              key: const Key('menu-gift-event'),
              label: l10n.walkGiveEventNew,
              icon: Icons.event_outlined,
              onTap: () => unawaited(EventEditPage.open(context)),
            ),
            if (ledger != null && ledger.entries.isNotEmpty)
              FeatureMenuEntry(
                key: const Key('menu-gift-export'),
                label: l10n.walkGiveExport,
                icon: Icons.ios_share,
                onTap: () => unawaited(_export(context, ledger)),
              ),
          ],
        );
      },
    ),
  );

  Future<void> _export(BuildContext context, Ledger ledger) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiveExportTitle,
      content: l10n.walkGiveExportBody,
      confirmLabel: l10n.walkGiveExport,
      isDestructive: false,
      scrollable: true,
    );
    if (!confirmed) return;
    final result = await getIt<LedgerExporter>().share(
      buildLedgerCsv(ledger, _labels(l10n, ledger)),
      ledgerCsvFileName(
        l10n.walkGiveName,
        CalendarDate.fromDateTime(getIt<Clock>().now()),
      ),
    );
    if (!context.mounted) return;
    if (result case Err(:final failure)) {
      AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }

  CsvLabels _labels(AppLocalizations l10n, Ledger ledger) => (
    headers: [
      l10n.walkGiveCsvDate,
      l10n.walkGiveCsvEvent,
      l10n.walkGiveCsvType,
      l10n.walkGiveCsvPerson,
      l10n.walkGiveCsvPhone,
      l10n.walkGiveCsvDirection,
      l10n.walkGiveCsvAmount,
      l10n.walkGiveCsvItem,
      l10n.walkGiveCsvMemo,
    ],
    given: Direction.given.label(l10n),
    received: Direction.received.label(l10n),
    eventTitle: (event) => eventLabel(
      l10n,
      event,
      ledger.typeOf(event),
      ledger.ownerOf(event)?.name,
    ),
    typeName: (type) => type.label(l10n),
  );
}

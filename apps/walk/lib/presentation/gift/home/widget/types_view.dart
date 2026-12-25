import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/policy/tally.dart';
import '../../../common/row_actions_sheet.dart';
import '../../common/event_label.dart';
import '../../entry/widget/event_type_sheet.dart';
import '../../event/page/type_events_page.dart';
import '../cubit/ledger_cubit.dart';
import 'tally_line.dart';

enum _TypeAction { rename, delete }

/// 유형마다의 합계. 직접 만든 유형은 길게 눌러 이름을 바꾸거나 지운다. 위의 [LedgerCubit] 을 쓴다.
class TypesView extends StatefulWidget {
  const TypesView({required this.ledger, super.key});

  final Ledger ledger;

  @override
  State<TypesView> createState() => _TypesViewState();
}

class _TypesViewState extends State<TypesView> {
  LedgerCubit get _cubit => context.read<LedgerCubit>();

  Future<void> _showActions(EventType type) async {
    final l10n = AppLocalizations.of(context);
    final action = await showRowActions(
      context,
      title: type.label(l10n),
      actions: [
        RowAction(
          value: _TypeAction.rename,
          label: l10n.walkGiveTypeRename,
          icon: Icons.edit_outlined,
        ),
        RowAction(
          value: _TypeAction.delete,
          label: l10n.walkGiftDelete,
          icon: Icons.delete_outline,
          isDestructive: true,
        ),
      ],
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _TypeAction.rename:
        await showEventTypeSheet(
          context,
          name: type.name,
          onSubmit: (name) => _cubit.renameType(
            type.id,
            name,
            shownNames: shownBuiltinTypeNames(l10n),
          ),
        );
      case _TypeAction.delete:
        await _delete(type);
    }
  }

  Future<void> _delete(EventType type) async {
    final l10n = AppLocalizations.of(context);
    // 행사가 있으면 어차피 거절되니 되묻지 않고 바로 까닭을 받는다.
    if (widget.ledger.events.every((e) => e.typeId != type.id)) {
      final confirmed = await AppConfirmDialog.show(
        context,
        title: l10n.walkGiveTypeDeleteTitle(type.name),
        content: l10n.walkGiftIrreversible,
        confirmLabel: l10n.walkGiftDelete,
      );
      if (!confirmed || !mounted) return;
    }
    final result = await _cubit.deleteType(type.id);
    if (!mounted) return;
    if (result case Err(:final failure)) {
      AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ledger = widget.ledger;
    final typeOfEvent = {for (final e in ledger.events) e.id: e.typeId};
    final entries = <String, List<GiftEntry>>{};
    for (final e in ledger.entries) {
      (entries[typeOfEvent[e.eventId]!] ??= []).add(e);
    }
    return ListView(
      children: [
        for (final type in ledger.types)
          AppListTile(
            key: ValueKey(type.id),
            title: Text(
              type.label(l10n),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: TallyLine(
              tally: tallyOf(entries[type.id] ?? const []),
              wording: TallyWording.flow,
            ),
            onTap: () => unawaited(TypeEventsPage.open(context, type.id)),
            // 기본 유형도 빈 동작을 둔다. 없으면 길게 누른 것이 누르기로 처리돼 화면이 열린다.
            onLongPress: type.isBuiltin
                ? () {}
                : () => unawaited(_showActions(type)),
          ),
        if (ledger.types.any((t) => !t.isBuiltin))
          AppFootnote(l10n.walkGiveTypeActionsHint),
      ],
    );
  }
}

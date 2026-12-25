import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/policy/comparison.dart';
import '../../../../domain/gift/ledger/policy/person_removal.dart';
import '../../../../domain/gift/person/entity/person.dart';
import '../../common/event_label.dart';
import '../../common/loadable.dart';
import '../../common/widget/loadable_view.dart';
import '../../entry/page/entry_edit_page.dart';
import '../../home/cubit/ledger_cubit.dart';
import '../widget/comparison_table.dart';
import 'person_edit_page.dart';

enum _Menu { edit, delete }

/// 한 사람과 주고받은 것을 같은 유형끼리 나란히 본다. 차액은 내지 않는다.
class PersonComparePage extends StatelessWidget {
  const PersonComparePage({required this.personId, super.key});

  static Future<void> open(BuildContext context, String personId) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => PersonComparePage(personId: personId),
        ),
      );

  final String personId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LedgerCubit(getIt()),
    child: BlocBuilder<LedgerCubit, Loadable<Ledger>>(
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        final person = state.valueOrNull?.people
            .where((p) => p.id == personId)
            .firstOrNull;
        return Scaffold(
          appBar: AppBar(
            title: person == null ? null : Text(person.name),
            actions: [
              if ((state, person) case (
                Loaded(value: final ledger),
                final person?,
              ))
                AppOverflowMenu<_Menu>(
                  items: [
                    AppOverflowMenuItem(
                      value: _Menu.edit,
                      label: l10n.walkGiftEdit,
                    ),
                    AppOverflowMenuItem(
                      value: _Menu.delete,
                      label: l10n.walkGiftDelete,
                      isDestructive: true,
                    ),
                  ],
                  onSelected: (menu) => unawaited(switch (menu) {
                    _Menu.edit => PersonEditPage.open(
                      context,
                      personId: personId,
                    ),
                    _Menu.delete => _delete(context, ledger, person),
                  }),
                ),
            ],
          ),
          floatingActionButton: person == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => unawaited(
                    EntryEditPage.open(context, personId: personId),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.walkGiftNewRecord),
                ),
          body: LoadableView(
            value: state,
            onRetry: context.read<LedgerCubit>().retry,
            builder: (context, ledger) {
              if (person == null) {
                return Center(
                  child: AppPlaceholder(
                    icon: Icons.person_off_outlined,
                    message: l10n.walkGiftPersonGone,
                  ),
                );
              }
              final rows = compareWith(ledger, personId);
              return rows.isEmpty
                  ? Center(
                      child: AppPlaceholder(
                        icon: Icons.swap_horiz,
                        message: l10n.walkGivePersonEmpty,
                      ),
                    )
                  : ComparisonTable(rows: rows);
            },
          ),
        );
      },
    ),
  );

  Future<void> _delete(
    BuildContext context,
    Ledger ledger,
    Person person,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LedgerCubit>();
    final events = eventsOnPersonRemoval(ledger, person.id).deleted.length;
    final records = ledger.entries.where((e) => e.personId == person.id).length;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiftPersonDeleteTitle(person.name),
      content: switch ((events, records)) {
        (0, 0) => l10n.walkGiftIrreversible,
        (0, _) => l10n.walkGiftPersonDeleteBody(records),
        (_, 0) => l10n.walkGivePersonDeleteEvents(events),
        _ => l10n.walkGivePersonDeleteBoth(events, records),
      },
      confirmLabel: l10n.walkGiftDelete,
      scrollable: true,
    );
    if (!confirmed) return;
    final result = await cubit.deletePerson(
      person.id,
      // 굳힐 행사는 모두 이 사람의 것이다.
      titleOf: (event) =>
          eventLabel(l10n, event, ledger.typeOf(event), person.name),
    );
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }
}

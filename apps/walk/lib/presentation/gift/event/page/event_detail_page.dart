import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/policy/comparison.dart';
import '../../../../domain/gift/ledger/policy/tally.dart';
import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/record/entity/direction.dart';
import '../../common/event_label.dart';
import '../../common/format.dart';
import '../../common/loadable.dart';
import '../../common/widget/loadable_view.dart';
import '../../entry/page/entry_edit_page.dart';
import '../../entry/widget/entry_link.dart';
import '../../home/cubit/ledger_cubit.dart';
import '../../home/widget/tally_line.dart';
import '../../person/page/person_compare_page.dart';
import 'event_edit_page.dart';

enum _Menu { edit, delete }

/// 한 행사에서 오간 것. 사람마다 같은 유형으로 반대쪽에서 오간 것을 함께 보인다.
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({required this.eventId, super.key});

  static Future<void> open(BuildContext context, String eventId) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => EventDetailPage(eventId: eventId)),
      );

  final String eventId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LedgerCubit(getIt()),
    child: BlocBuilder<LedgerCubit, Loadable<Ledger>>(
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        final event = state.valueOrNull?.events
            .where((e) => e.id == eventId)
            .firstOrNull;
        return Scaffold(
          appBar: AppBar(
            actions: [
              if ((state, event) case (
                Loaded(value: final ledger),
                final event?,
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
                    _Menu.edit => EventEditPage.open(context, eventId: eventId),
                    _Menu.delete => _delete(context, ledger, event),
                  }),
                ),
            ],
          ),
          floatingActionButton: event == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () =>
                      unawaited(EntryEditPage.open(context, eventId: eventId)),
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(l10n.walkGiveAddPerson),
                ),
          body: LoadableView(
            value: state,
            onRetry: context.read<LedgerCubit>().retry,
            builder: (context, ledger) => event == null
                ? Center(
                    child: AppPlaceholder(
                      icon: Icons.event_busy_outlined,
                      message: l10n.walkGiveEventGone,
                    ),
                  )
                : _Detail(ledger: ledger, event: event),
          ),
        );
      },
    ),
  );

  Future<void> _delete(
    BuildContext context,
    Ledger ledger,
    GiftEvent event,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LedgerCubit>();
    final count = ledger.entriesOf(event.id).length;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiveEventDeleteTitle(_labelOf(l10n, ledger, event)),
      content: count == 0
          ? l10n.walkGiftIrreversible
          : l10n.walkGiveEventDeleteBody(count),
      confirmLabel: l10n.walkGiftDelete,
      scrollable: true,
    );
    if (!confirmed) return;
    final result = await cubit.deleteEvent(event.id);
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }
}

String _labelOf(AppLocalizations l10n, Ledger ledger, GiftEvent event) =>
    eventLabel(l10n, event, ledger.typeOf(event), ledger.ownerOf(event)?.name);

/// 이 행사에서 한 사람과 한 방향으로 오간 것.
typedef _PersonSide = ({
  Person person,
  Direction direction,
  List<GiftEntry> entries,
});

class _Detail extends StatelessWidget {
  const _Detail({required this.ledger, required this.event});

  final Ledger ledger;
  final GiftEvent event;

  /// 명절에는 한 사람과 주기도 받기도 한다. 방향마다 이름순으로 나눈다.
  List<_PersonSide> _sidesOf(Direction direction, List<GiftEntry> entries) => [
    for (final person in ledger.people)
      if ([
            for (final e in entries)
              if (e.personId == person.id && e.direction == direction) e,
          ]
          case final list when list.isNotEmpty)
        (person: person, direction: direction, entries: list),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = ledger.entriesOf(event.id);
    final given = _sidesOf(Direction.given, entries);
    final received = _sidesOf(Direction.received, entries);
    final isMixed = given.isNotEmpty && received.isNotEmpty;
    // 머리(글)와 사람이 한 줄씩이다.
    final rows = <Object>[
      if (isMixed) l10n.walkGiveColumnGiven,
      ...given,
      if (isMixed) l10n.walkGiveColumnReceived,
      ...received,
    ];
    return ListView.builder(
      // 마지막 줄이 떠 있는 버튼에 가리지 않게.
      padding: const EdgeInsets.only(bottom: AppSpacing.xl * 3),
      itemCount: rows.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) return _header(context, tallyOf(entries));
        if (index <= rows.length) {
          return switch (rows[index - 1]) {
            final String title => AppSectionHeader(title),
            final row => _row(context, row as _PersonSide),
          };
        }
        return rows.isEmpty
            ? AppPlaceholder(
                icon: Icons.group_outlined,
                message: l10n.walkGiveEventEmpty,
              )
            : AppFootnote(l10n.walkGiveEntryHint);
      },
    );
  }

  Widget _header(BuildContext context, Tally tally) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            _labelOf(l10n, ledger, event),
            style: theme.textTheme.headlineSmall,
          ),
          Text(
            [
              ledger.typeOf(event).label(l10n),
              formatDate(l10n, event.occurredOn),
            ].join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          DefaultTextStyle.merge(
            style: theme.textTheme.titleSmall,
            child: TallyLine(
              tally: tally,
              wording: TallyWording.total,
              onlyPresent: true,
              showPeople: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, _PersonSide side) {
    final l10n = AppLocalizations.of(context);
    final person = side.person;
    final type = ledger.typeOf(event);
    final counterpart = counterpartLabel(
      l10n,
      ledger,
      counterpartOf(
        ledger,
        personId: person.id,
        direction: side.direction,
        typeId: type.id,
      ),
    );
    final value = counterpart.isEmpty ? '–' : counterpart;
    return AppListTile(
      key: ValueKey((person.id, side.direction)),
      title: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: Text(
              person.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final entry in side.entries)
                  EntryLink(entry: entry, alignEnd: true),
              ],
            ),
          ),
        ],
      ),
      subtitle: Text(switch (side.direction) {
        Direction.given => l10n.walkGiveCounterReceived(
          type.label(l10n),
          value,
        ),
        Direction.received => l10n.walkGiveCounterGiven(
          type.label(l10n),
          value,
        ),
      }),
      onTap: () => unawaited(PersonComparePage.open(context, person.id)),
    );
  }
}

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../common/event_label.dart';
import '../../common/loadable.dart';
import '../../common/widget/loadable_view.dart';
import '../../home/cubit/ledger_cubit.dart';
import '../../home/widget/events_view.dart';

/// 한 유형의 행사만.
class TypeEventsPage extends StatelessWidget {
  const TypeEventsPage({required this.typeId, super.key});

  static Future<void> open(BuildContext context, String typeId) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => TypeEventsPage(typeId: typeId)),
      );

  final String typeId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LedgerCubit(getIt()),
    child: BlocBuilder<LedgerCubit, Loadable<Ledger>>(
      builder: (context, state) {
        final l10n = AppLocalizations.of(context);
        final type = state.valueOrNull?.types
            .where((t) => t.id == typeId)
            .firstOrNull;
        return Scaffold(
          appBar: AppBar(title: type == null ? null : Text(type.label(l10n))),
          body: LoadableView(
            value: state,
            onRetry: context.read<LedgerCubit>().retry,
            builder: (context, ledger) {
              final events = [
                for (final e in ledger.events)
                  if (e.typeId == typeId) e,
              ];
              if (events.isEmpty) {
                return Center(
                  child: AppPlaceholder(
                    icon: Icons.event_outlined,
                    message: l10n.walkGiveTypeEventsEmpty,
                  ),
                );
              }
              return EventsView(ledger: ledger, events: events);
            },
          ),
        );
      },
    ),
  );
}

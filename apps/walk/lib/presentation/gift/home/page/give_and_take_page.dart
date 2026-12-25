import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../common/loadable.dart';
import '../../common/widget/loadable_view.dart';
import '../../entry/page/entry_edit_page.dart';
import '../cubit/ledger_cubit.dart';
import '../widget/events_view.dart';
import '../widget/people_ledger_view.dart';
import '../widget/types_view.dart';

enum _Segment { events, people, types }

/// 도구 탭 › 주고받기 — 행사 · 사람 · 유형으로 넘겨 본다. 열면 늘 행사다.
///
/// 앱바와 ＋ 는 도구 탭과 셸이 그린다.
class GiveAndTakePage extends StatefulWidget {
  const GiveAndTakePage({super.key});

  @override
  State<GiveAndTakePage> createState() => _GiveAndTakePageState();
}

class _GiveAndTakePageState extends State<GiveAndTakePage> {
  var _segment = _Segment.events;
  final _peopleQuery = TextEditingController();

  @override
  void dispose() {
    _peopleQuery.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LedgerCubit(getIt()),
    child: BlocBuilder<LedgerCubit, Loadable<Ledger>>(
      builder: (context, state) => LoadableView(
        value: state,
        onRetry: context.read<LedgerCubit>().retry,
        builder: _content,
      ),
    ),
  );

  Widget _content(BuildContext context, Ledger ledger) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_Segment>(
              segments: [
                ButtonSegment(
                  value: _Segment.events,
                  label: Text(l10n.walkGiveSegmentEvents),
                ),
                ButtonSegment(
                  value: _Segment.people,
                  label: Text(l10n.walkGiveSegmentPeople),
                ),
                ButtonSegment(
                  value: _Segment.types,
                  label: Text(l10n.walkGiveSegmentTypes),
                ),
              ],
              selected: {_segment},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _segment = s.first),
            ),
          ),
        ),
        Expanded(
          child: switch (_segment) {
            _Segment.events when ledger.events.isEmpty => const _Empty(),
            _Segment.events => EventsView(
              ledger: ledger,
              events: ledger.events,
              showTotal: true,
            ),
            _Segment.people when ledger.people.isEmpty => const _Empty(),
            _Segment.people => PeopleLedgerView(
              ledger: ledger,
              query: _peopleQuery,
            ),
            // 기본 유형이 늘 있어 비지 않는다.
            _Segment.types => TypesView(ledger: ledger),
          },
        ),
      ],
    );
  }
}

/// 사람을 먼저 등록하라고 하지 않는다. 적으면서 함께 저장된다.
class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        child: AppPlaceholder(
          icon: Icons.swap_horiz,
          message: l10n.walkGiveEmpty,
          actionLabel: l10n.walkGiftNewRecord,
          onAction: () => unawaited(EntryEditPage.open(context)),
        ),
      ),
    );
  }
}

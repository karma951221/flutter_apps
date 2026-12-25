import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/person/entity/person.dart';
import '../../common/widget/loadable_view.dart';
import '../../person/cubit/people_cubit.dart';
import '../../person/widget/people_view.dart';
import '../../record/cubit/record_list_cubit.dart';
import '../../record/widget/record_list_view.dart';

enum GiftSegment { records, people }

/// 도구 탭 › 선물 — 사람별로 주고받은 것을 적는 장부. 기록과 사람을 안에서 넘긴다.
///
/// 앱바와 ⋮(`GiftMenu`)는 도구 탭이, ＋(`GiftNewRecordButton`)는 셸이 그린다.
class GiftPage extends StatefulWidget {
  const GiftPage({super.key});

  @override
  State<GiftPage> createState() => _GiftPageState();
}

class _GiftPageState extends State<GiftPage> {
  var _segment = GiftSegment.records;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => PeopleCubit(getIt())),
      BlocProvider(create: (_) => RecordListCubit(getIt())),
    ],
    child: BlocBuilder<PeopleCubit, PeopleState>(
      builder: (context, state) => LoadableView(
        value: state.all,
        onRetry: context.read<PeopleCubit>().retry,
        builder: (context, people) =>
            people.isEmpty ? const NoPeopleView() : _content(context, people),
      ),
    ),
  );

  Widget _content(BuildContext context, List<Person> people) {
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
            child: SegmentedButton<GiftSegment>(
              segments: [
                ButtonSegment(
                  value: GiftSegment.records,
                  label: Text(l10n.walkGiftSegmentRecords),
                ),
                ButtonSegment(
                  value: GiftSegment.people,
                  label: Text(l10n.walkGiftSegmentPeople),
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
            GiftSegment.records => const RecordListView(),
            GiftSegment.people => PeopleView(people: people),
          },
        ),
      ],
    );
  }
}

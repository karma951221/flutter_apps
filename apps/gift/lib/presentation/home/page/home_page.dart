import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/widget/loadable_view.dart';
import '../../person/cubit/people_cubit.dart';
import '../../person/page/people_page.dart';
import '../../record/cubit/record_list_cubit.dart';
import '../../record/widget/record_tile.dart';

/// 홈. 다가오는 기념일은 2일차(기념일)에서 이 위에 얹는다.
class HomePage extends StatelessWidget {
  const HomePage({
    required this.onAddRecord,
    required this.onOpenRecord,
    required this.onImport,
    required this.onCreatePerson,
    super.key,
  });

  static const recentCount = 5;

  final VoidCallback onAddRecord;
  final ValueChanged<String> onOpenRecord;
  final VoidCallback onImport;
  final VoidCallback onCreatePerson;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => PeopleCubit(getIt())),
      BlocProvider(create: (_) => RecordListCubit(getIt())),
    ],
    child: Builder(
      builder: (context) {
        final people = context.watch<PeopleCubit>().state.all;
        final records = context.watch<RecordListCubit>().state.entries;
        final hasPeople = people.valueOrNull?.isNotEmpty ?? false;
        return Scaffold(
          appBar: AppBar(title: const Text('선물장부')),
          floatingActionButton: hasPeople
              ? FloatingActionButton.extended(
                  heroTag: 'home-add',
                  onPressed: onAddRecord,
                  icon: const Icon(Icons.add),
                  label: const Text('기록 적기'),
                )
              : null,
          body: LoadableView(
            value: people,
            onRetry: context.read<PeopleCubit>().retry,
            builder: (context, all) => all.isEmpty
                ? NoPeopleView(onImport: onImport, onCreate: onCreatePerson)
                : LoadableView(
                    value: records,
                    onRetry: context.read<RecordListCubit>().retry,
                    builder: (context, entries) => ListView(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xl * 3),
                      children: [
                        const AppSectionHeader('최근 기록'),
                        if (entries.isEmpty)
                          const AppFootnote('아직 기록이 없어요. 준 것이나 받은 것을 적어 보세요.'),
                        for (final entry in entries.take(recentCount))
                          RecordTile(
                            entry: entry,
                            onTap: () => onOpenRecord(entry.record.id),
                          ),
                      ],
                    ),
                  ),
          ),
        );
      },
    ),
  );
}

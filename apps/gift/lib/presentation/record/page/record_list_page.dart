import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/record/entity/direction.dart';
import '../../../domain/record/entity/record_entry.dart';
import '../../common/format.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/record_list_cubit.dart';
import '../widget/record_tile.dart';

/// 기록 탭. 연도별로 묶는다.
class RecordListPage extends StatelessWidget {
  const RecordListPage({
    required this.onAdd,
    required this.onOpenRecord,
    super.key,
  });

  final VoidCallback onAdd;
  final ValueChanged<String> onOpenRecord;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RecordListCubit(getIt()),
    child: Scaffold(
      appBar: AppBar(title: const Text('기록')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'record-list-add',
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: const Text('기록 적기'),
      ),
      body: BlocBuilder<RecordListCubit, RecordListState>(
        builder: (context, state) {
          final cubit = context.read<RecordListCubit>();
          return LoadableView(
            value: state.entries,
            onRetry: cubit.retry,
            builder: (context, entries) => entries.isEmpty && !state.isFiltered
                ? const Center(
                    child: AppPlaceholder(
                      icon: Icons.receipt_long_outlined,
                      message: '아직 기록이 없어요',
                      description: '준 선물, 받은 축의금처럼 기억해 둘 것을 적어 보세요.',
                    ),
                  )
                : Column(
                    children: [
                      GiftChoiceChips<Direction?>(
                        scrollable: true,
                        options: [
                          (value: null, label: '전체'),
                          for (final d in Direction.values)
                            (value: d, label: d.label),
                        ],
                        selected: state.direction,
                        onSelected: cubit.filterByDirection,
                      ),
                      GiftChoiceChips<String?>(
                        scrollable: true,
                        options: [
                          (value: null, label: '모든 유형'),
                          for (final t in state.types)
                            (value: t.id, label: t.name),
                        ],
                        selected: state.typeId,
                        onSelected: cubit.filterByType,
                      ),
                      Expanded(
                        child: entries.isEmpty
                            ? const Center(
                                child: AppPlaceholder(
                                  icon: Icons.search_off,
                                  message: '맞는 기록이 없어요',
                                ),
                              )
                            : _YearList(entries: entries, onOpen: onOpenRecord),
                      ),
                    ],
                  ),
          );
        },
      ),
    ),
  );
}

class _YearList extends StatelessWidget {
  const _YearList({required this.entries, required this.onOpen});

  final List<RecordEntry> entries;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => ListView.builder(
    // 마지막 줄이 떠 있는 버튼에 가리지 않게.
    padding: const EdgeInsets.only(bottom: AppSpacing.xl * 3),
    itemCount: entries.length,
    itemBuilder: (context, index) {
      final entry = entries[index];
      final year = entry.record.occurredOn.year;
      final tile = RecordTile(
        entry: entry,
        onTap: () => onOpen(entry.record.id),
      );
      final startsYear =
          index == 0 || entries[index - 1].record.occurredOn.year != year;
      if (!startsYear) return tile;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [AppSectionHeader('$year년'), tile],
      );
    },
  );
}

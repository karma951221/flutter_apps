import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/record/entity/direction.dart';
import '../../../../domain/gift/record/entity/record_entry.dart';
import '../../common/format.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/record_list_cubit.dart';
import '../page/record_edit_page.dart';
import 'record_tile.dart';

/// 선물 › 기록. 연도별로 묶는다. 위의 [RecordListCubit] 을 쓴다.
class RecordListView extends StatelessWidget {
  const RecordListView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<RecordListCubit>();
    final state = context.watch<RecordListCubit>().state;
    return LoadableView(
      value: state.entries,
      onRetry: cubit.retry,
      builder: (context, entries) {
        if (entries.isEmpty && !state.isFiltered) {
          return Center(
            child: AppPlaceholder(
              icon: Icons.receipt_long_outlined,
              message: l10n.walkGiftRecordsEmpty,
              description: l10n.walkGiftRecordsEmptyHint,
            ),
          );
        }
        return Column(
          children: [
            GiftChoiceChips<Direction?>(
              scrollable: true,
              options: [
                (value: null, label: l10n.walkGiftAll),
                for (final d in Direction.values)
                  (value: d, label: d.label(l10n)),
              ],
              selected: state.direction,
              onSelected: cubit.filterByDirection,
            ),
            GiftChoiceChips<String?>(
              scrollable: true,
              options: [
                (value: null, label: l10n.walkGiftAllTypes),
                for (final t in state.types)
                  (value: t.id, label: t.label(l10n)),
              ],
              selected: state.typeId,
              onSelected: cubit.filterByType,
            ),
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: AppPlaceholder(
                        icon: Icons.search_off,
                        message: l10n.walkGiftRecordsNoMatch,
                      ),
                    )
                  : _YearList(entries: entries),
            ),
          ],
        );
      },
    );
  }
}

class _YearList extends StatelessWidget {
  const _YearList({required this.entries});

  final List<RecordEntry> entries;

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
        onTap: () =>
            unawaited(RecordEditPage.open(context, recordId: entry.record.id)),
      );
      final startsYear =
          index == 0 || entries[index - 1].record.occurredOn.year != year;
      if (!startsYear) return tile;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(AppLocalizations.of(context).walkGiftYear('$year')),
          tile,
        ],
      );
    },
  );
}

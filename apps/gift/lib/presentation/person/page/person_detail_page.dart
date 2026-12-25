import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/person/entity/person.dart';
import '../../../domain/person/policy/phone_number.dart';
import '../../common/format.dart';
import '../../common/widget/loadable_view.dart';
import '../../record/widget/record_tile.dart';
import '../cubit/person_detail_cubit.dart';

enum _Menu { edit, delete }

class PersonDetailPage extends StatelessWidget {
  const PersonDetailPage({
    required this.personId,
    required this.onEdit,
    required this.onAddRecord,
    required this.onOpenRecord,
    required this.onDeleted,
    super.key,
  });

  final String personId;
  final VoidCallback onEdit;
  final VoidCallback onAddRecord;
  final ValueChanged<String> onOpenRecord;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PersonDetailCubit(getIt(), getIt(), personId),
    child: Builder(
      builder: (context) {
        final cubit = context.read<PersonDetailCubit>();
        final state = context.watch<PersonDetailCubit>().state;
        final person = state.person.valueOrNull;
        return Scaffold(
          appBar: AppBar(
            actions: [
              if (person != null)
                AppOverflowMenu<_Menu>(
                  items: const [
                    AppOverflowMenuItem(value: _Menu.edit, label: '고치기'),
                    AppOverflowMenuItem(
                      value: _Menu.delete,
                      label: '지우기',
                      isDestructive: true,
                    ),
                  ],
                  onSelected: (menu) => switch (menu) {
                    _Menu.edit => onEdit(),
                    _Menu.delete => _delete(context, person),
                  },
                ),
            ],
          ),
          floatingActionButton: person == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: onAddRecord,
                  icon: const Icon(Icons.add),
                  label: const Text('기록 적기'),
                ),
          body: LoadableView(
            value: state.person,
            onRetry: cubit.retry,
            builder: (context, person) => person == null
                ? const Center(
                    child: AppPlaceholder(
                      icon: Icons.person_off_outlined,
                      message: '지워진 사람이에요',
                    ),
                  )
                : _Detail(
                    person: person,
                    state: state,
                    onOpenRecord: onOpenRecord,
                  ),
          ),
        );
      },
    ),
  );

  Future<void> _delete(BuildContext context, Person person) async {
    final cubit = context.read<PersonDetailCubit>();
    final counted = await cubit.recordCount();
    if (!context.mounted) return;
    if (counted case Err(:final failure)) {
      AppSnackBar.error(context, message: failure.localizedMessage(context));
      return;
    }
    final count = (counted as Ok<int>).value;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: '${person.name} 님을 지울까요?',
      content: count == 0
          ? '되돌릴 수 없어요.'
          : '주고받은 기록 $count개도 함께 지워져요. 되돌릴 수 없어요.',
      confirmLabel: '지우기',
    );
    if (!confirmed) return;
    final result = await cubit.delete();
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        onDeleted();
      case Err(:final failure):
        AppSnackBar.error(context, message: failure.localizedMessage(context));
    }
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.person,
    required this.state,
    required this.onOpenRecord,
  });

  final Person person;
  final PersonDetailState state;
  final ValueChanged<String> onOpenRecord;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final records = state.records;
    return ListView(
      // 마지막 줄이 떠 있는 버튼에 가리지 않게.
      padding: const EdgeInsets.only(bottom: AppSpacing.xl * 3),
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              AppAvatar(nickname: person.name),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.name, style: theme.textTheme.headlineSmall),
                    Text(
                      [
                        person.relation.label,
                        if (person.phone case final phone?) formatPhone(phone),
                      ].join(' · '),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (person.memo case final memo?) AppFootnote(memo),
        const AppSectionHeader('주고받은 기록'),
        ...switch (records.valueOrNull) {
          null => [const AppLoading(delayed: true)],
          [] => [const AppFootnote('아직 기록이 없어요. 준 것이나 받은 것을 적어 보세요.')],
          final entries => [
            for (final entry in entries)
              RecordTile(
                entry: entry,
                showPerson: false,
                onTap: () => onOpenRecord(entry.record.id),
              ),
          ],
        },
      ],
    );
  }
}

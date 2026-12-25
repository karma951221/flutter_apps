import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/person/entity/person.dart';
import '../../common/loadable.dart';
import '../../common/widget/gift_text_field.dart';
import '../../person/cubit/people_cubit.dart';
import '../../person/widget/person_tile.dart';

/// 사람 고르기의 결과. 등록하러 가는 길은 화면이 이어 간다.
sealed class PersonPick {
  const PersonPick();
}

final class PickedPerson extends PersonPick {
  const PickedPerson(this.person);
  final Person person;
}

final class PickFromContacts extends PersonPick {
  const PickFromContacts();
}

final class PickNewPerson extends PersonPick {
  const PickNewPerson();
}

Future<PersonPick?> showPersonPicker(BuildContext context) =>
    showAppSheet<PersonPick>(
      context: context,
      useRootNavigator: true,
      builder: (_) => BlocProvider(
        create: (_) => PeopleCubit(getIt()),
        child: const _PersonPickerSheet(),
      ),
    );

class _PersonPickerSheet extends StatefulWidget {
  const _PersonPickerSheet();

  @override
  State<_PersonPickerSheet> createState() => _PersonPickerSheetState();
}

class _PersonPickerSheetState extends State<_PersonPickerSheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _pick(PersonPick pick) => Navigator.of(context).pop(pick);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PeopleCubit>().state;
    return AppSheetScaffold.draggable(
      title: '누구와 주고받았나요?',
      initialSize: 0.8,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: GiftTextField(
            controller: _query,
            label: '이름 · 번호로 찾기',
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onChanged: context.read<PeopleCubit>().search,
          ),
        ),
        AppListTile(
          leading: const Icon(Icons.contacts_outlined),
          title: const Text('전화번호부에서 가져오기'),
          onTap: () => _pick(const PickFromContacts()),
        ),
        AppListTile(
          leading: const Icon(Icons.person_add_alt),
          title: const Text('직접 등록하기'),
          onTap: () => _pick(const PickNewPerson()),
        ),
        ...switch (state.all) {
          Loading() => [const AppLoading(delayed: true)],
          LoadFailed(:final failure) => [
            AppFootnote(failure.localizedMessage(context)),
          ],
          Loaded(:final value) => [
            for (final person in state.visibleOf(value))
              PersonTile(
                person: person,
                showPhone: true,
                onTap: () => _pick(PickedPerson(person)),
              ),
            if (value.isNotEmpty && state.visibleOf(value).isEmpty)
              const AppFootnote('맞는 사람이 없어요.'),
          ],
        },
      ],
    );
  }
}

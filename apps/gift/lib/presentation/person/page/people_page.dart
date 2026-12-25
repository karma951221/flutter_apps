import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/person/entity/person.dart';
import '../../../domain/person/entity/relation.dart';
import '../../common/format.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../../common/widget/loadable_view.dart';
import '../cubit/people_cubit.dart';
import '../widget/person_tile.dart';

/// 사람 탭.
class PeoplePage extends StatelessWidget {
  const PeoplePage({
    required this.onOpenPerson,
    required this.onImport,
    required this.onCreate,
    super.key,
  });

  final ValueChanged<String> onOpenPerson;
  final VoidCallback onImport;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PeopleCubit(getIt()),
    child: Scaffold(
      appBar: AppBar(
        title: const Text('사람'),
        actions: [
          IconButton(
            tooltip: '전화번호부에서 가져오기',
            onPressed: onImport,
            icon: const Icon(Icons.contacts_outlined),
          ),
          IconButton(
            tooltip: '직접 등록',
            onPressed: onCreate,
            icon: const Icon(Icons.person_add_alt),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) => LoadableView(
          value: state.all,
          onRetry: context.read<PeopleCubit>().retry,
          builder: (context, people) => people.isEmpty
              ? NoPeopleView(onImport: onImport, onCreate: onCreate)
              : _PeopleList(
                  state: state,
                  people: state.visibleOf(people),
                  onOpenPerson: onOpenPerson,
                ),
        ),
      ),
    ),
  );
}

/// 아직 아무도 없을 때. 가져오기를 먼저 권한다.
class NoPeopleView extends StatelessWidget {
  const NoPeopleView({
    required this.onImport,
    required this.onCreate,
    super.key,
  });

  final VoidCallback onImport;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppPlaceholder(
            icon: Icons.people_outline,
            message: '아직 등록한 사람이 없어요',
            description: '선물이나 경조사비를 주고받은 사람부터 가져와 보세요.',
            actionLabel: '전화번호부에서 가져오기',
            onAction: onImport,
          ),
          AppButton.text(label: '직접 등록하기', compact: true, onPressed: onCreate),
        ],
      ),
    ),
  );
}

class _PeopleList extends StatefulWidget {
  const _PeopleList({
    required this.state,
    required this.people,
    required this.onOpenPerson,
  });

  final PeopleState state;
  final List<Person> people;
  final ValueChanged<String> onOpenPerson;

  @override
  State<_PeopleList> createState() => _PeopleListState();
}

class _PeopleListState extends State<_PeopleList> {
  late final _query = TextEditingController(text: widget.state.query);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PeopleCubit>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: GiftTextField(
            controller: _query,
            label: '이름 · 번호로 찾기',
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onChanged: cubit.search,
          ),
        ),
        GiftChoiceChips<Relation?>(
          scrollable: true,
          options: [
            (value: null, label: '전체'),
            for (final r in Relation.values) (value: r, label: r.label),
          ],
          selected: widget.state.relation,
          onSelected: cubit.filterBy,
        ),
        Expanded(
          child: widget.people.isEmpty
              ? const Center(
                  child: AppPlaceholder(
                    icon: Icons.search_off,
                    message: '맞는 사람이 없어요',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  itemCount: widget.people.length,
                  itemBuilder: (context, index) {
                    final person = widget.people[index];
                    return PersonTile(
                      person: person,
                      onTap: () => widget.onOpenPerson(person.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

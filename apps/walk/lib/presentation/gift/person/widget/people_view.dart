import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/entity/relation.dart';
import '../../common/format.dart';
import '../../common/widget/gift_choice_chips.dart';
import '../../common/widget/gift_text_field.dart';
import '../cubit/people_cubit.dart';
import 'person_tile.dart';
import '../page/contact_import_page.dart';
import '../page/person_detail_page.dart';
import '../page/person_edit_page.dart';

/// 아직 아무도 없을 때. 가져오기를 먼저 권한다.
class NoPeopleView extends StatelessWidget {
  const NoPeopleView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppPlaceholder(
              icon: Icons.people_outline,
              message: l10n.walkGiftPeopleEmpty,
              description: l10n.walkGiftPeopleEmptyHint,
              actionLabel: l10n.walkGiftImportContacts,
              onAction: () => unawaited(ContactImportPage.open(context)),
            ),
            AppButton.text(
              label: l10n.walkGiftCreatePerson,
              compact: true,
              onPressed: () => unawaited(PersonEditPage.open(context)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 선물 › 사람. 위의 [PeopleCubit] 을 쓴다.
class PeopleView extends StatefulWidget {
  const PeopleView({required this.people, super.key});

  final List<Person> people;

  @override
  State<PeopleView> createState() => _PeopleViewState();
}

class _PeopleViewState extends State<PeopleView> {
  late final _query = TextEditingController(
    text: context.read<PeopleCubit>().state.query,
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PeopleCubit>();
    final state = context.watch<PeopleCubit>().state;
    final visible = state.visibleOf(widget.people);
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
            label: l10n.walkGiftSearchPeople,
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onChanged: cubit.search,
          ),
        ),
        GiftChoiceChips<Relation?>(
          scrollable: true,
          options: [
            (value: null, label: l10n.walkGiftAll),
            for (final r in Relation.values) (value: r, label: r.label(l10n)),
          ],
          selected: state.relation,
          onSelected: cubit.filterBy,
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: AppPlaceholder(
                    icon: Icons.search_off,
                    message: l10n.walkGiftPeopleNoMatch,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final person = visible[index];
                    return PersonTile(
                      person: person,
                      onTap: () =>
                          unawaited(PersonDetailPage.open(context, person.id)),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

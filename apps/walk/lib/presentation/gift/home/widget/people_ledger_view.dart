import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/policy/tally.dart';
import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/policy/person_filter.dart';
import '../../common/widget/gift_text_field.dart';
import 'tally_line.dart';

/// 사람마다 준 것과 받은 것. 이름 · 번호로 찾는다.
class PeopleLedgerView extends StatefulWidget {
  const PeopleLedgerView({required this.ledger, this.onTap, super.key});

  final Ledger ledger;

  /// 없으면 행을 누를 수 없다.
  final void Function(Person person)? onTap;

  @override
  State<PeopleLedgerView> createState() => _PeopleLedgerViewState();
}

class _PeopleLedgerViewState extends State<PeopleLedgerView> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: GiftTextField(
            controller: _query,
            label: l10n.walkGiftSearchPeople,
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(child: _list(l10n)),
      ],
    );
  }

  Widget _list(AppLocalizations l10n) {
    final people = [
      for (final p in widget.ledger.people)
        if (matchesPersonQuery(p.name, p.phone, _query.text)) p,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    if (people.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: AppPlaceholder(
            icon: Icons.search_off,
            message: l10n.walkGiftPeopleNoMatch,
          ),
        ),
      );
    }
    final entries = <String, List<GiftEntry>>{};
    for (final e in widget.ledger.entries) {
      (entries[e.personId] ??= []).add(e);
    }
    final onTap = widget.onTap;
    return ListView.builder(
      itemCount: people.length,
      itemBuilder: (context, index) {
        final person = people[index];
        return AppListTile(
          key: ValueKey(person.id),
          title: Text(
            person.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: TallyLine(
            tally: tallyOf(entries[person.id] ?? const []),
            wording: TallyWording.person,
          ),
          onTap: onTap == null ? null : () => onTap(person),
        );
      },
    );
  }
}

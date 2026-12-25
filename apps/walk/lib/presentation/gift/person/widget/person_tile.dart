import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/policy/phone_number.dart';
import '../../common/format.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    required this.person,
    required this.onTap,
    this.showPhone = false,
    super.key,
  });

  final Person person;
  final VoidCallback onTap;

  /// 같은 이름을 가려야 하는 고르기 목록에서 켠다.
  final bool showPhone;

  @override
  Widget build(BuildContext context) => AppListTile(
    leading: AppAvatar(nickname: person.name, radius: AppSpacing.lg - 4),
    title: Text(person.name),
    subtitle: Text(
      [
        person.relation.label(AppLocalizations.of(context)),
        if (showPhone)
          if (person.phone case final phone?) formatPhone(phone),
      ].join(' · '),
    ),
    onTap: onTap,
  );
}

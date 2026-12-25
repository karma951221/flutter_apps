import 'dart:async';

import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../shell/widget/feature_menu.dart';
import '../../person/page/contact_import_page.dart';
import '../../person/page/person_edit_page.dart';

/// 선물 화면의 ⋮ — 사람을 등록하는 두 길.
class GiftMenu extends StatelessWidget {
  const GiftMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FeatureMenu(
      entries: [
        FeatureMenuEntry(
          key: const Key('menu-gift-import'),
          label: l10n.walkGiftImportContacts,
          icon: Icons.contacts_outlined,
          onTap: () => unawaited(ContactImportPage.open(context)),
        ),
        FeatureMenuEntry(
          key: const Key('menu-gift-create'),
          label: l10n.walkGiftCreatePerson,
          icon: Icons.person_add_alt_outlined,
          onTap: () => unawaited(PersonEditPage.open(context)),
        ),
      ],
    );
  }
}

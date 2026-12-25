import 'dart:async';

import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../shell/widget/feature_menu.dart';
import '../../event/page/event_edit_page.dart';

/// 주고받기 화면의 ⋮.
class GiftMenu extends StatelessWidget {
  const GiftMenu({super.key});

  @override
  Widget build(BuildContext context) => FeatureMenu(
    entries: [
      FeatureMenuEntry(
        key: const Key('menu-gift-event'),
        label: AppLocalizations.of(context).walkGiveEventNew,
        icon: Icons.event_outlined,
        onTap: () => unawaited(EventEditPage.open(context)),
      ),
    ],
  );
}

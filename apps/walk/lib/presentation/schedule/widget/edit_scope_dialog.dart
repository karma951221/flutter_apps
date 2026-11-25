import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/usecase/series_edit.dart';

/// 반복 일정을 어디까지 고치거나 지울지 고른다. 고를 수 있는 것만 보인다.
class EditScopeDialog extends StatelessWidget {
  const EditScopeDialog._({required this.title, required this.scopes});

  final String title;
  final Set<EditScope> scopes;

  /// 고른 범위. 취소하면 null.
  static Future<EditScope?> show(
    BuildContext context, {
    required String title,
    required Set<EditScope> scopes,
  }) => showDialog<EditScope>(
    context: context,
    builder: (_) => EditScopeDialog._(title: title, scopes: scopes),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(title),
      scrollable: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final scope in EditScope.values)
            if (scopes.contains(scope))
              AppListTile(
                title: Text(switch (scope) {
                  EditScope.thisOne => l10n.walkScheduleScopeThis,
                  EditScope.following => l10n.walkScheduleScopeFollowing,
                  EditScope.all => l10n.walkScheduleScopeAll,
                }),
                onTap: () => Navigator.of(context).pop(scope),
              ),
        ],
      ),
      actions: [
        AppButton.text(
          label: l10n.commonCancel,
          compact: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

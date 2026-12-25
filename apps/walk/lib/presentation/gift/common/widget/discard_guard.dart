import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

/// 고친 것이 있으면 닫기 전에 버릴지 묻는다. 저장하는 동안에는 닫히지 않는다.
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({
    required this.texts,
    required this.hasChanges,
    required this.isSaving,
    required this.child,
    super.key,
  });

  /// 글 칸이 바뀔 때마다 [hasChanges] 를 다시 본다.
  final Listenable texts;
  final bool Function() hasChanges;
  final bool isSaving;
  final Widget child;

  Future<void> _confirm(BuildContext context) async {
    // 저장이 끝나면 스스로 닫힌다.
    if (isSaving) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkGiveDiscardTitle,
      content: l10n.walkGiveDiscardBody,
      confirmLabel: l10n.walkGiveDiscard,
    );
    if (confirmed && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: texts,
    builder: (context, child) => PopScope(
      canPop: !isSaving && !hasChanges(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirm(context);
      },
      child: child!,
    ),
    child: child,
  );
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

/// 폼 화면. 저장은 앱바에 두어 키보드가 올라와도, 작은 폰에서도 보인다.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    required this.title,
    required this.onSave,
    required this.isSaving,
    required this.children,
    this.menu,
    this.footer,
    super.key,
  });

  final String title;
  final VoidCallback onSave;
  final bool isSaving;
  final List<Widget> children;

  /// 앱바 맨 끝의 ⋮.
  final Widget? menu;

  /// 아래에 붙어 있는 버튼.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        AppButton.text(
          label: AppLocalizations.of(context).commonSave,
          compact: true,
          onPressed: isSaving ? null : onSave,
        ),
        ?menu,
      ],
      bottom: isSaving
          ? const PreferredSize(
              preferredSize: Size.fromHeight(AppSpacing.xs),
              child: LinearProgressIndicator(minHeight: AppSpacing.xs),
            )
          : null,
    ),
    body: SafeArea(
      // 저장하는 동안 시트가 위에 얹히면 닫을 때 그것이 대신 닫힌다.
      child: AbsorbPointer(
        absorbing: isSaving,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: children,
                ),
              ),
            ),
            if (footer case final footer?)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: footer,
              ),
          ],
        ),
      ),
    ),
  );
}

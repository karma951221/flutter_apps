import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 폼 화면. 내용은 스크롤되고 저장 버튼은 아래에 붙어 있다.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    required this.title,
    required this.children,
    required this.actions,
    this.appBarActions,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  final List<Widget>? appBarActions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: appBarActions),
    body: SafeArea(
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
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: actions,
            ),
          ),
        ],
      ),
    ),
  );
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 화면 아래에 붙는 주 버튼 자리 — 폼 화면(로그인 · 가입 · 시작하기)이 같은 여백을 쓴다.
class BottomAction extends StatelessWidget {
  const BottomAction({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      AppSpacing.md,
    ),
    child: SizedBox(width: double.infinity, child: child),
  );
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 내 모닥 탭(/home) — 내가 앉은 모닥 + 다가오는 내 불.
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class HomePage extends StatelessWidget {
  const HomePage({
    required this.onOpenGroup,
    required this.onOpenEvent,
    required this.onOpenExplore,
    required this.onCreateGroup,
    super.key,
  });

  /// 모닥 상세로.
  final ValueChanged<String> onOpenGroup;

  /// 불 상세로.
  final ValueChanged<String> onOpenEvent;

  /// 빈 상태 "찾기".
  final VoidCallback onOpenExplore;

  /// 빈 상태 "만들기".
  final VoidCallback onCreateGroup;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('내 모닥')),
    body: const AppPlaceholder(message: '내 모닥'),
  );
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 찾기 탭(/explore) — 관심사 · 동네 · 이름으로 모닥 찾기. 로그인 없이 연다.
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class ExplorePage extends StatelessWidget {
  const ExplorePage({
    required this.onOpenGroup,
    required this.onCreateGroup,
    super.key,
  });

  /// 모닥 상세로.
  final ValueChanged<String> onOpenGroup;

  /// 모닥 만들기(로그인 안 했으면 게이트가 로그인으로 돌린다).
  final VoidCallback onCreateGroup;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('찾기')),
    body: const AppPlaceholder(message: '찾기'),
  );
}

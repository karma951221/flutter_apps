import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 사람 프로필(/users/:id) — 닉네임 · 소개 · 동네 · 관심사 · 신고 · 차단.
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class UserProfilePage extends StatelessWidget {
  const UserProfilePage({
    required this.userId,
    required this.onBlocked,
    super.key,
  });

  final String userId;

  /// 차단 뒤 이 화면을 닫는다.
  final VoidCallback onBlocked;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('사람')),
    body: const AppPlaceholder(message: '사람'),
  );
}

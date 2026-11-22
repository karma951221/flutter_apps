import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 멤버 목록(/groups/:id/members) — 모닥지기는 내보내기, 누구나 신고 · 차단.
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class GroupMembersPage extends StatelessWidget {
  const GroupMembersPage({
    required this.groupId,
    required this.onOpenUser,
    super.key,
  });

  final String groupId;

  /// 사람 프로필로.
  final ValueChanged<String> onOpenUser;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('곁에 앉은 사람')),
    body: const AppPlaceholder(message: '곁에 앉은 사람'),
  );
}

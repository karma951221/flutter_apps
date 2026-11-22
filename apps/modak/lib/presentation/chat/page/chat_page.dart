import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 모닥 채팅(/groups/:id/chat).
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class ChatPage extends StatelessWidget {
  const ChatPage({required this.groupId, required this.onOpenUser, super.key});

  final String groupId;

  /// 사람 프로필로.
  final ValueChanged<String> onOpenUser;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('채팅')),
    body: const AppPlaceholder(message: '채팅'),
  );
}

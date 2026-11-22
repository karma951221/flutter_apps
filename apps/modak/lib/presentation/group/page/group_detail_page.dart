import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 모닥 상세(/groups/:id) — 소개 · 인원 · 모닥지기 · 다가오는 불 · 곁에 앉기/채팅 열기.
/// 로그인 없이 읽을 수 있다(곁에 앉기를 누르면 [onSignIn]).
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class GroupDetailPage extends StatelessWidget {
  const GroupDetailPage({
    required this.groupId,
    required this.onOpenChat,
    required this.onEdit,
    required this.onOpenMembers,
    required this.onCreateEvent,
    required this.onOpenEvent,
    required this.onOpenUser,
    required this.onSignIn,
    required this.onLeft,
    super.key,
  });

  final String groupId;

  /// 채팅(멤버).
  final VoidCallback onOpenChat;

  /// 모닥 고치기(모닥지기).
  final VoidCallback onEdit;

  /// 멤버 목록.
  final VoidCallback onOpenMembers;

  /// 불 지피기.
  final VoidCallback onCreateEvent;

  /// 불 상세로.
  final ValueChanged<String> onOpenEvent;

  /// 사람 프로필로.
  final ValueChanged<String> onOpenUser;

  /// 로그인 안 한 사람이 곁에 앉기를 눌렀을 때.
  final VoidCallback onSignIn;

  /// 자리 뜨기 · 모닥 끄기 뒤 이 화면을 닫는다.
  final VoidCallback onLeft;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('모닥')),
    body: const AppPlaceholder(message: '모닥'),
  );
}

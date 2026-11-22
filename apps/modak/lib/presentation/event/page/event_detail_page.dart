import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 불 상세(/events/:id) — 때 · 곳 · 참여자 · 참여/취소 · 불 끄기.
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({
    required this.eventId,
    required this.onOpenUser,
    required this.onCancelled,
    super.key,
  });

  final String eventId;

  /// 사람 프로필로.
  final ValueChanged<String> onOpenUser;

  /// 불 끄기 뒤 이 화면을 닫는다.
  final VoidCallback onCancelled;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('불')),
    body: const AppPlaceholder(message: '불'),
  );
}

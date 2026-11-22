import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 불 지피기(/groups/:id/events/new).
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class EventNewPage extends StatelessWidget {
  const EventNewPage({
    required this.groupId,
    required this.onCreated,
    super.key,
  });

  final String groupId;

  /// 만든 뒤 — 새 불 id.
  final ValueChanged<String> onCreated;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('불 지피기')),
    body: const AppPlaceholder(message: '불 지피기'),
  );
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 모닥 만들기(/groups/new) · 고치기(/groups/:id/edit). [groupId] 가 null 이면 만들기.
///
/// 2단계 바닥에서 자리만 잡아 둔 화면이다 — 생성자(콜백 · id)는 라우터와 맞춰 두었으니
/// 본문만 채운다.
class GroupEditPage extends StatelessWidget {
  const GroupEditPage({this.groupId, required this.onSaved, super.key});

  final String? groupId;

  /// 저장 뒤 — 만든(고친) 모닥 id.
  final ValueChanged<String> onSaved;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('모닥 만들기')),
    body: const AppPlaceholder(message: '모닥 만들기'),
  );
}

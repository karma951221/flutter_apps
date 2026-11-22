import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

import '../../common/labels.dart';

/// 차단 확인(되돌리기 어려운 동작, design.md §3) — 멤버 목록 · 사람 프로필 · 채팅이 같이 쓴다.
Future<bool> confirmBlock(BuildContext context, String? nickname) =>
    AppConfirmDialog.show(
      context,
      title: '${nickname ?? ModakLabels.unknownNickname}님을 차단할까요?',
      content: '서로의 메시지와 모닥 활동이 보이지 않아요. 나 > 차단한 사람에서 풀 수 있어요.',
      confirmLabel: blockLabel,
    );

/// 차단 메뉴 · 확인 버튼 문구.
const blockLabel = '차단하기';

/// 차단 성공 스낵바 문구.
const blockedMessage = '차단했어요';

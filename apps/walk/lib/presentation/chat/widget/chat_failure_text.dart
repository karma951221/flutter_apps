import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/chat_model.dart';
import '../../../domain/chat/usecase/chat_session.dart';

/// 실패 말풍선 · 스낵바에 보일 문구. 월 사용 한도면 [detail] 의 다시 쓸 수 있는 때를 넣는다.
String chatFailureText(
  AppLocalizations l10n,
  ChatFailure failure, {
  ChatErrorDetail? detail,
}) => switch (failure) {
  ChatFailure.noKey => l10n.walkChatFailureNoKey,
  ChatFailure.noModels => l10n.walkChatFailureNoModels,
  ChatFailure.invalidKey => l10n.walkChatFailureInvalidKey,
  ChatFailure.quotaExceeded => l10n.walkChatFailureQuotaExceeded,
  ChatFailure.spendLimitReached => switch (detail?.resumesAt) {
    final at? => l10n.walkChatFailureSpendLimit(
      DateFormat.MMMd(l10n.localeName).add_jm().format(at.toLocal()),
    ),
    null => l10n.walkChatFailureSpendLimitNoDate,
  },
  ChatFailure.modelUnavailable => l10n.walkChatFailureModelUnavailable,
  ChatFailure.modelReplaced => l10n.walkChatFailureModelReplaced,
  ChatFailure.rateLimited => l10n.walkChatFailureRateLimited,
  ChatFailure.overloaded => l10n.walkChatFailureOverloaded,
  ChatFailure.network => l10n.walkChatFailureNetwork,
  ChatFailure.refused => l10n.walkChatFailureRefused,
  ChatFailure.tooManySteps => l10n.walkChatFailureTooManySteps,
  ChatFailure.unknown => l10n.walkChatFailureUnknown,
};

/// 실패 문구 아래 작고 흐린 진단 한 줄([ChatErrorDetail.summary]) — 상태 코드 · 벤더 오류 ·
/// 잘라 가린 벤더 메시지. 원인을 사용자와 함께 볼 수 있게 늘 보인다.
class ChatFailureDetail extends StatelessWidget {
  const ChatFailureDetail(this.detail, {super.key});

  final ChatErrorDetail detail;

  @override
  Widget build(BuildContext context) =>
      AppFootnote(detail.summary, padding: EdgeInsets.zero);
}

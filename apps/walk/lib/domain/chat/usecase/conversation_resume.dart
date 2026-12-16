import '../entity/conversation.dart';

/// 첫 화면의 '이어가기' 카드 규칙. 저장된 대화 중 가장 최근 것이 [window] 안에 고쳐졌을 때만
/// 그 대화를 권한다 — 오래된 대화를 첫 화면에 늘어놓지 않고(추천 질문이 주인공), 방금 닫았거나
/// 앱을 다시 켜 끊긴 대화만 한 번에 돌아가게 한다.
abstract final class ConversationResume {
  /// 이만큼 안에 고친 대화만 권한다.
  static const window = Duration(hours: 1);

  /// [latest] 가 [now] 기준 [window] 안이면 그 대화, 아니면 null. 앞으로의 시각(시계가 뒤로
  /// 간 경우)은 권하지 않는다 — 언제 사라질지 정할 수 없다.
  static Conversation? pick(Conversation? latest, DateTime now) {
    if (latest == null) return null;
    final ago = now.difference(latest.updatedAt);
    return !ago.isNegative && ago < window ? latest : null;
  }

  /// 권하던 [conversation] 이 [now] 부터 얼마 뒤에 [window] 를 벗어나는지. 이미 벗어났으면 0.
  static Duration remaining(Conversation conversation, DateTime now) {
    final left = conversation.updatedAt.add(window).difference(now);
    return left.isNegative ? Duration.zero : left;
  }
}

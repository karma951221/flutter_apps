import 'answer_feedback.dart';

/// 저장된 턴의 평가 읽기 · 쓰기(물어보기 화면). chat DB 의 chat_turns 행에 둔다.
abstract interface class AnswerFeedbackRepository {
  /// 그 대화에서 평가가 있는 턴의 seq → 평가.
  Future<Map<int, AnswerFeedback>> forConversation(String conversationId);

  /// 평가를 쓴다. null 이면 지운다. 없는 턴이면 아무것도 안 한다.
  /// 대화의 updatedAt 은 바꾸지 않는다(목록 순서가 흔들리지 않게).
  /// [relearn] 이면 같은 평가라도 다시 배운다(이유를 덧단 싫어요) — 아니면 배운 평가 값과 같은
  /// 평가는 다시 보내지 않는다(up → 취소 → up 이 두 번 배우지 않게).
  Future<void> setFeedback(
    String conversationId,
    int seq,
    AnswerFeedback? feedback, {
    bool relearn = false,
  });
}

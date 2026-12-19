import 'answer_feedback.dart';

/// 아직 배우지 않은 평가가 달린 턴 하나. [nextQuestion] 은 같은 대화에서 seq 가 더 큰 첫 턴의 질문.
typedef PendingFeedback = ({
  String conversationId,
  int seq,
  String question,
  String answer,
  AnswerFeedback feedback,
  String? nextQuestion,
});

/// 성향 배우기가 아직 돌아보지 않은 턴이 있는 대화. [personaSeq] 까지는 돌아봤다.
typedef PersonaBacklog = ({String conversationId, int personaSeq, int lastSeq});

/// 배운 평가 표시 한 건. [rating] 은 보낼 때의 평가 — 그 사이 바뀌었으면 표시하지 않는다.
typedef LearnedFeedback = ({
  String conversationId,
  int seq,
  AnswerRating rating,
});

/// 성향 배우기([PersonaLearner])가 읽는 재료와 표시. 대화 기록과 같은 chat DB.
abstract interface class PersonaSourceStore {
  /// `rating != null && rating != learnedRating` 인 턴, 평가한 때 오래된 순 [limit] 개.
  Future<List<PendingFeedback>> pendingFeedback({required int limit});

  /// 배운 평가를 적는다. 지금 평가가 [LearnedFeedback.rating] 과 같은 턴만.
  Future<void> markFeedbackLearned(List<LearnedFeedback> items);

  /// personaSeq 뒤에 턴이 있는 대화, updatedAt 최근 순 [limit] 개. personaSeq 가 null 이면 뺀다.
  Future<List<PersonaBacklog>> backlog({required int limit});

  /// [conversationId] 를 [seq] 까지 돌아본 것으로 둔다.
  Future<void> markSeen(String conversationId, int seq);

  /// 모든 대화를 지금 마지막 턴까지 돌아본 것으로 둔다(스위치를 다시 켤 때). 평가도 모두 배운 것으로.
  Future<void> markAllSeen();
}

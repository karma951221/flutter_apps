/// 자동 기억이 아직 돌아보지 않은 턴이 있는 대화. [memorizedSeq] 까지는 정리했다.
typedef MemoryBacklog = ({
  String conversationId,
  int memorizedSeq,
  int lastSeq,
});

/// 지난 대화 찾기([ChatMemoryStore.searchTurns]) 결과 한 턴.
typedef ChatSearchHit = ({
  String conversationId,
  String title,
  int seq,
  String question,
  String answer,
  DateTime askedAt,
});

/// 대화 자동 기억 · 지난 대화 찾기가 쓰는 저장 대화 읽기 · 표시. 대화 기록과 같은 chat DB.
///
/// [ChatHistoryRepository] 와 나눈 것은 그쪽 가짜들을 건드리지 않으려고다.
abstract interface class ChatMemoryStore {
  /// 마지막 정리(memorizedSeq) 뒤에 턴이 있는 대화, updatedAt 최근 순 [limit] 개.
  /// memorizedSeq 가 null 인 대화(자동 기억 전 대화)는 뺀다.
  Future<List<MemoryBacklog>> backlog({required int limit});

  /// [conversationId] 를 [seq] 까지 정리한 것으로 둔다. 없는 대화면 아무것도 안 한다.
  Future<void> markMemorized(String conversationId, int seq);

  /// 모든 대화를 지금 마지막 턴까지 정리한 것으로 둔다(자동 기억을 다시 켤 때 — 꺼 둔 동안의
  /// 대화는 돌아보지 않는다).
  Future<void> markAllMemorized();

  /// 질문 · 답 어디든 [terms] 중 하나라도 든 턴. [from] 이상 · [to] 미만(로컬 시각)의 물은 시각.
  /// 물은 시각 최근 순 [limit] 개.
  Future<List<ChatSearchHit>> searchTurns({
    required List<String> terms,
    DateTime? from,
    DateTime? to,
    required int limit,
  });
}

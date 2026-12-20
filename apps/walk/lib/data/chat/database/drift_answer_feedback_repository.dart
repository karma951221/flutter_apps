import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/chat/persona/answer_feedback.dart';
import '../../../domain/chat/persona/answer_feedback_repository.dart';
import '../../../domain/chat/persona/persona_source_store.dart';
import 'chat_database.dart';

/// 답 평가 쓰기(화면)와 성향 배우기 재료 읽기 · 표시. 둘 다 chat_turns · conversations 의 v5 열.
@LazySingleton(as: AnswerFeedbackRepository)
class DriftAnswerFeedbackRepository implements AnswerFeedbackRepository {
  DriftAnswerFeedbackRepository(this._db);

  final ChatDatabase _db;

  @override
  Future<Map<int, AnswerFeedback>> forConversation(
    String conversationId,
  ) async {
    final rows =
        await (_db.select(_db.chatTurns)..where(
              (t) =>
                  t.conversationId.equals(conversationId) &
                  t.rating.isNotNull(),
            ))
            .get();
    return {for (final r in rows) r.seq: ?feedbackOf(r)};
  }

  @override
  Future<void> setFeedback(
    String conversationId,
    int seq,
    AnswerFeedback? feedback, {
    bool relearn = false,
  }) {
    final down = feedback?.rating == AnswerRating.down;
    return (_db.update(_db.chatTurns)..where(
          (t) => t.conversationId.equals(conversationId) & t.seq.equals(seq),
        ))
        .write(
          ChatTurnsCompanion(
            rating: Value(feedback?.rating),
            dislikeReasons: Value(
              down && feedback!.reasons.isNotEmpty
                  ? jsonEncode([for (final r in feedback.reasons) r.name])
                  : null,
            ),
            feedbackNote: Value(
              down ? normalizeFeedbackNote(feedback!.note) : null,
            ),
            ratedAt: Value(feedback?.ratedAt),
            learnedRating: relearn ? const Value(null) : const Value.absent(),
          ),
        );
  }
}

/// 행의 평가. 평가가 없거나 날짜가 없으면 null.
AnswerFeedback? feedbackOf(ChatTurnRow r) {
  final rating = r.rating;
  final at = r.ratedAt;
  if (rating == null || at == null) return null;
  return AnswerFeedback(
    rating: rating,
    reasons: _reasons(r.dislikeReasons),
    note: r.feedbackNote,
    ratedAt: at,
  );
}

List<AnswerDislikeReason> _reasons(String? raw) {
  if (raw == null) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return AnswerDislikeReason.parseAll(decoded.whereType<String>());
  } on FormatException {
    return const [];
  }
}

@LazySingleton(as: PersonaSourceStore)
class DriftPersonaSourceStore implements PersonaSourceStore {
  DriftPersonaSourceStore(this._db);

  final ChatDatabase _db;

  @override
  Future<List<PendingFeedback>> pendingFeedback({required int limit}) async {
    final t = _db.chatTurns;
    final rows =
        await (_db.select(t)
              ..where(
                (r) =>
                    r.rating.isNotNull() &
                    (r.learnedRating.isNull() |
                        r.learnedRating.equalsExp(r.rating).not()),
              )
              ..orderBy([(r) => OrderingTerm.asc(r.ratedAt)])
              ..limit(limit))
            .get();
    final out = <PendingFeedback>[];
    for (final r in rows) {
      final feedback = feedbackOf(r);
      if (feedback == null) continue;
      final next =
          await (_db.select(t)
                ..where(
                  (n) =>
                      n.conversationId.equals(r.conversationId) &
                      n.seq.isBiggerThanValue(r.seq),
                )
                ..orderBy([(n) => OrderingTerm.asc(n.seq)])
                ..limit(1))
              .getSingleOrNull();
      out.add((
        conversationId: r.conversationId,
        seq: r.seq,
        question: r.question,
        answer: r.answer,
        feedback: feedback,
        nextQuestion: next?.question,
      ));
    }
    return out;
  }

  @override
  Future<void> markFeedbackLearned(List<LearnedFeedback> items) =>
      _db.transaction(() async {
        for (final i in items) {
          await (_db.update(_db.chatTurns)..where(
                (t) =>
                    t.conversationId.equals(i.conversationId) &
                    t.seq.equals(i.seq) &
                    t.rating.equalsValue(i.rating),
              ))
              .write(ChatTurnsCompanion(learnedRating: Value(i.rating)));
        }
      });

  @override
  Future<List<PersonaBacklog>> backlog({required int limit}) async {
    final rows = await _db
        .customSelect(
          'SELECT c.id AS id, c.persona_seq AS done, MAX(t.seq) AS last '
          'FROM conversations c JOIN chat_turns t ON t.conversation_id = c.id '
          'WHERE c.persona_seq IS NOT NULL '
          'GROUP BY c.id HAVING MAX(t.seq) > c.persona_seq '
          'ORDER BY c.updated_at DESC LIMIT ?',
          variables: [Variable<int>(limit)],
          readsFrom: {_db.conversations, _db.chatTurns},
        )
        .get();
    return [
      for (final r in rows)
        (
          conversationId: r.read<String>('id'),
          personaSeq: r.read<int>('done'),
          lastSeq: r.read<int>('last'),
        ),
    ];
  }

  @override
  Future<void> markSeen(String conversationId, int seq) =>
      (_db.update(_db.conversations)..where((c) => c.id.equals(conversationId)))
          .write(ConversationsCompanion(personaSeq: Value(seq)));

  @override
  Future<void> markAllSeen() => _db.transaction(() async {
    await _db.customUpdate(
      'UPDATE conversations SET persona_seq = COALESCE('
      '(SELECT MAX(seq) FROM chat_turns WHERE conversation_id = conversations.id)'
      ', 0)',
      updates: {_db.conversations},
    );
    await _db.customUpdate(
      'UPDATE chat_turns SET learned_rating = rating WHERE rating IS NOT NULL',
      updates: {_db.chatTurns},
    );
  });
}

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/chat/memory/chat_memory_store.dart';
import 'chat_database.dart';

@LazySingleton(as: ChatMemoryStore)
class DriftChatMemoryStore implements ChatMemoryStore {
  DriftChatMemoryStore(this._db);

  final ChatDatabase _db;

  @override
  Future<List<MemoryBacklog>> backlog({required int limit}) async {
    final rows = await _db
        .customSelect(
          'SELECT c.id AS id, c.memorized_seq AS done, MAX(t.seq) AS last '
          'FROM conversations c JOIN chat_turns t ON t.conversation_id = c.id '
          'WHERE c.memorized_seq IS NOT NULL '
          'GROUP BY c.id HAVING MAX(t.seq) > c.memorized_seq '
          'ORDER BY c.updated_at DESC LIMIT ?',
          variables: [Variable<int>(limit)],
          readsFrom: {_db.conversations, _db.chatTurns},
        )
        .get();
    return [
      for (final r in rows)
        (
          conversationId: r.read<String>('id'),
          memorizedSeq: r.read<int>('done'),
          lastSeq: r.read<int>('last'),
        ),
    ];
  }

  @override
  Future<void> markMemorized(String conversationId, int seq) =>
      (_db.update(_db.conversations)..where((c) => c.id.equals(conversationId)))
          .write(ConversationsCompanion(memorizedSeq: Value(seq)));

  @override
  Future<void> markAllMemorized() => _db.customUpdate(
    'UPDATE conversations SET memorized_seq = COALESCE('
    '(SELECT MAX(seq) FROM chat_turns WHERE conversation_id = conversations.id)'
    ', 0)',
    updates: {_db.conversations},
  );

  @override
  Future<List<ChatSearchHit>> searchTurns({
    required List<String> terms,
    DateTime? from,
    DateTime? to,
    required int limit,
  }) async {
    final c = _db.conversations;
    final t = _db.chatTurns;
    final words = [
      for (final w in terms)
        if (w.trim().isNotEmpty) w.trim(),
    ];
    if (words.isEmpty) return const [];
    // 날짜는 TEXT(로컬 시각) — deleteOlderThan 처럼 로컬 시각만 비교한다.
    assert(from == null || !from.isUtc);
    assert(to == null || !to.isUtc);
    Expression<bool> match = const Constant(false);
    for (final w in words) {
      final pattern = '%${LikePattern.escape(w)}%';
      match =
          match |
          t.question.like(pattern, escapeChar: r'\') |
          t.answer.like(pattern, escapeChar: r'\');
    }
    final query =
        _db.select(t).join([innerJoin(c, c.id.equalsExp(t.conversationId))])
          ..where(match)
          ..orderBy([OrderingTerm.desc(t.askedAt)])
          ..limit(limit);
    if (from != null) query.where(t.askedAt.isBiggerOrEqualValue(from));
    if (to != null) query.where(t.askedAt.isSmallerThanValue(to));
    final rows = await query.get();
    return [
      for (final r in rows)
        (
          conversationId: r.readTable(t).conversationId,
          title: r.readTable(c).title,
          seq: r.readTable(t).seq,
          question: r.readTable(t).question,
          answer: r.readTable(t).answer,
          askedAt: r.readTable(t).askedAt,
        ),
    ];
  }
}

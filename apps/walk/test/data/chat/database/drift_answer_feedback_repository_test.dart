import 'package:core/core.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';
import 'package:walk/data/chat/database/chat_database.dart';
import 'package:walk/data/chat/database/drift_answer_feedback_repository.dart';
import 'package:walk/data/chat/database/drift_chat_history_repository.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/conversation.dart';
import 'package:walk/domain/chat/persona/answer_feedback.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;

class _SeqIds extends IdGenerator {
  _SeqIds() : super(const Uuid());

  int _n = 0;

  @override
  String newId() => 'c${++_n}';
}

ChatTurnDraft _draft(String question) => ChatTurnDraft(
  question: question,
  answer: 'a-$question',
  citedEntryIds: const [],
  stopped: false,
  vendor: ChatVendor.anthropic,
  model: 'm',
);

void main() {
  final t0 = DateTime(2026, 12, 1, 9);
  late ChatDatabase db;
  late MutableClock clock;
  late DriftChatHistoryRepository history;
  late DriftAnswerFeedbackRepository feedback;
  late DriftPersonaSourceStore store;

  setUp(() {
    db = ChatDatabase(NativeDatabase.memory());
    clock = MutableClock(t0);
    history = DriftChatHistoryRepository(db, _SeqIds(), clock);
    feedback = DriftAnswerFeedbackRepository(db);
    store = DriftPersonaSourceStore(db);
  });
  tearDown(() => db.close());

  AnswerFeedback up(int hour) => AnswerFeedback(
    rating: AnswerRating.up,
    ratedAt: DateTime(2026, 12, 2, hour),
  );
  AnswerFeedback down(int hour, {String? note}) => AnswerFeedback(
    rating: AnswerRating.down,
    reasons: const [AnswerDislikeReason.tooLong, AnswerDislikeReason.generic],
    note: note,
    ratedAt: DateTime(2026, 12, 2, hour),
  );

  Future<String> conversation(int turns) async {
    final ref = await history.appendTurn(turn: _draft('q1'));
    for (var i = 2; i <= turns; i++) {
      await history.appendTurn(
        conversationId: ref.conversationId,
        turn: _draft('q$i'),
      );
    }
    return ref.conversationId;
  }

  group('평가 쓰기 · 읽기', () {
    test('평가를 쓰고 읽는다 — 이유 · 한 줄은 싫어요일 때만', () async {
      final id = await conversation(2);
      await feedback.setFeedback(id, 1, up(1));
      await feedback.setFeedback(id, 2, down(2, note: ' 세 줄\n이면 돼 '));

      final map = await feedback.forConversation(id);
      expect(map[1], up(1));
      expect(map[2]!.reasons, [
        AnswerDislikeReason.tooLong,
        AnswerDislikeReason.generic,
      ]);
      expect(map[2]!.note, '세 줄 이면 돼');

      await feedback.setFeedback(id, 2, null);
      expect((await feedback.forConversation(id)).keys, [1]);
      final row = await (db.select(
        db.chatTurns,
      )..where((t) => t.seq.equals(2))).getSingle();
      expect(row.dislikeReasons, isNull);
      expect(row.feedbackNote, isNull);
    });

    test('평가는 대화의 updatedAt 을 바꾸지 않는다', () async {
      final id = await conversation(1);
      final before = (await db.select(db.conversations).getSingle()).updatedAt;
      clock.advance(const Duration(days: 1));
      await feedback.setFeedback(id, 1, up(1));
      final after = (await db.select(db.conversations).getSingle()).updatedAt;
      expect(after, before);
    });

    test('모르는 이유 이름은 버린다', () async {
      final id = await conversation(1);
      await feedback.setFeedback(id, 1, down(1));
      await db.customStatement('UPDATE chat_turns SET dislike_reasons = ?', [
        '["tooLong","없는이유"]',
      ]);
      final map = await feedback.forConversation(id);
      expect(map[1]!.reasons, [AnswerDislikeReason.tooLong]);
    });
  });

  group('배울 평가', () {
    test('평가한 때 오래된 순, 다음 질문(seq 가 더 큰 첫 턴)을 붙인다', () async {
      final id = await conversation(4);
      await history.deleteTurn(id, 2);
      await feedback.setFeedback(id, 3, up(5));
      await feedback.setFeedback(id, 1, down(3));

      final pending = await store.pendingFeedback(limit: 8);
      expect(pending.map((p) => p.seq), [1, 3]);
      expect(pending.first.nextQuestion, 'q3');
      expect(pending.last.nextQuestion, 'q4');
      expect(pending.first.answer, 'a-q1');
    });

    test('배운 평가는 빠지고, 같은 평가를 다시 눌러도 다시 들지 않는다', () async {
      final id = await conversation(1);
      await feedback.setFeedback(id, 1, up(1));
      await store.markFeedbackLearned([
        (conversationId: id, seq: 1, rating: AnswerRating.up),
      ]);
      expect(await store.pendingFeedback(limit: 8), isEmpty);

      // up → 취소 → up
      await feedback.setFeedback(id, 1, null);
      await feedback.setFeedback(id, 1, up(2));
      expect(await store.pendingFeedback(limit: 8), isEmpty);

      // 싫어요로 바꾸면 다시 든다.
      await feedback.setFeedback(id, 1, down(3));
      expect(await store.pendingFeedback(limit: 8), hasLength(1));
    });

    test('relearn 이면 같은 평가라도 다시 든다(이유를 덧단 싫어요)', () async {
      final id = await conversation(1);
      await feedback.setFeedback(id, 1, down(1));
      await store.markFeedbackLearned([
        (conversationId: id, seq: 1, rating: AnswerRating.down),
      ]);
      await feedback.setFeedback(id, 1, down(2, note: '짧게'), relearn: true);
      expect(await store.pendingFeedback(limit: 8), hasLength(1));
    });

    test('보낸 사이 평가가 바뀌었으면 배운 표시를 남기지 않는다', () async {
      final id = await conversation(1);
      await feedback.setFeedback(id, 1, down(1));
      await store.markFeedbackLearned([
        (conversationId: id, seq: 1, rating: AnswerRating.up),
      ]);
      expect(await store.pendingFeedback(limit: 8), hasLength(1));
    });
  });

  group('backlog', () {
    test('새 대화는 0 에서 시작해 들고, markSeen 뒤엔 새 턴이 있을 때만 든다', () async {
      final id = await conversation(2);
      expect(await store.backlog(limit: 3), [
        (conversationId: id, personaSeq: 0, lastSeq: 2),
      ]);
      await store.markSeen(id, 2);
      expect(await store.backlog(limit: 3), isEmpty);
      await history.appendTurn(conversationId: id, turn: _draft('q3'));
      expect(await store.backlog(limit: 3), [
        (conversationId: id, personaSeq: 2, lastSeq: 3),
      ]);
    });

    test('persona_seq 가 null 인 대화(v5 전 백업)는 돌아보지 않는다', () async {
      final id = await conversation(1);
      await db.customStatement('UPDATE conversations SET persona_seq = NULL');
      expect(await store.backlog(limit: 3), isEmpty);
      expect(id, isNotEmpty);
    });

    test('markAllSeen 은 대화와 평가를 모두 돌아본 것으로 둔다', () async {
      final a = await conversation(2);
      await conversation(1);
      await feedback.setFeedback(a, 1, up(1));
      await store.markAllSeen();
      expect(await store.backlog(limit: 3), isEmpty);
      expect(await store.pendingFeedback(limit: 8), isEmpty);
    });
  });
}

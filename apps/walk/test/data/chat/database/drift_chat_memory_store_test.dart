import 'package:core/core.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';
import 'package:walk/data/chat/database/chat_database.dart';
import 'package:walk/data/chat/database/drift_chat_history_repository.dart';
import 'package:walk/data/chat/database/drift_chat_memory_store.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/conversation.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;

class _SeqIds extends IdGenerator {
  _SeqIds() : super(const Uuid());

  int _n = 0;

  @override
  String newId() => 'c${++_n}';
}

ChatTurnDraft _draft(String question, {String answer = 'a'}) => ChatTurnDraft(
  question: question,
  answer: answer,
  citedEntryIds: const [],
  stopped: false,
  vendor: ChatVendor.anthropic,
  model: 'm',
);

void main() {
  final t0 = DateTime(2026, 11, 1, 9);
  late ChatDatabase db;
  late MutableClock clock;
  late DriftChatHistoryRepository history;
  late DriftChatMemoryStore store;

  setUp(() {
    db = ChatDatabase(NativeDatabase.memory());
    clock = MutableClock(t0);
    history = DriftChatHistoryRepository(db, _SeqIds(), clock);
    store = DriftChatMemoryStore(db);
  });
  tearDown(() => db.close());

  group('backlog', () {
    test('새 대화는 0 에서 시작해 턴이 있으면 backlog 에 든다', () async {
      final ref = await history.appendTurn(turn: _draft('q1'));
      await history.appendTurn(
        conversationId: ref.conversationId,
        turn: _draft('q2'),
      );

      final backlog = await store.backlog(limit: 3);

      expect(backlog, [(conversationId: 'c1', memorizedSeq: 0, lastSeq: 2)]);
    });

    test('정리 표시 뒤엔 빠지고, 새 턴이 쌓이면 다시 든다', () async {
      final ref = await history.appendTurn(turn: _draft('q1'));
      await store.markMemorized(ref.conversationId, 1);
      expect(await store.backlog(limit: 3), isEmpty);

      await history.appendTurn(
        conversationId: ref.conversationId,
        turn: _draft('q2'),
      );
      expect(await store.backlog(limit: 3), [
        (conversationId: 'c1', memorizedSeq: 1, lastSeq: 2),
      ]);
    });

    test('memorized_seq 가 null 인 대화(자동 기억 전)는 빠진다', () async {
      final ref = await history.appendTurn(turn: _draft('q1'));
      await (db.update(db.conversations)
            ..where((c) => c.id.equals(ref.conversationId)))
          .write(const ConversationsCompanion(memorizedSeq: Value(null)));

      expect(await store.backlog(limit: 3), isEmpty);
    });

    test('최근에 바뀐 대화부터 limit 개', () async {
      await history.appendTurn(turn: _draft('a'));
      clock.advance(const Duration(minutes: 1));
      await history.appendTurn(turn: _draft('b'));
      clock.advance(const Duration(minutes: 1));
      await history.appendTurn(turn: _draft('c'));

      final backlog = await store.backlog(limit: 2);

      expect([for (final b in backlog) b.conversationId], ['c3', 'c2']);
    });

    test('markAllMemorized 는 모든 대화를 마지막 턴까지로', () async {
      final ref = await history.appendTurn(turn: _draft('q1'));
      await history.appendTurn(
        conversationId: ref.conversationId,
        turn: _draft('q2'),
      );
      await history.appendTurn(turn: _draft('x'));

      await store.markAllMemorized();

      expect(await store.backlog(limit: 3), isEmpty);
      final rows = await db.select(db.conversations).get();
      expect({for (final r in rows) r.id: r.memorizedSeq}, {'c1': 2, 'c2': 1});
    });
  });

  group('searchTurns', () {
    test('질문 · 답 어디든 낱말 하나라도 든 턴, 최근 순, 대화 제목과 함께', () async {
      final a = await history.appendTurn(
        turn: _draft('이사 계획 세우자', answer: '좋아요'),
      );
      clock.advance(const Duration(hours: 1));
      await history.appendTurn(turn: _draft('커피 추천', answer: '라떼'));
      clock.advance(const Duration(hours: 1));
      await history.appendTurn(
        conversationId: a.conversationId,
        turn: _draft('짐은?', answer: '이사 업체를 알아봐요'),
      );

      final hits = await store.searchTurns(terms: ['이사', '없는말'], limit: 8);

      expect(
        [for (final h in hits) (h.conversationId, h.seq)],
        [('c1', 2), ('c1', 1)],
      );
      expect(hits.first.title, '이사 계획 세우자');
      expect(hits.first.askedAt, t0.add(const Duration(hours: 2)));
    });

    test('% · _ 는 글자 그대로, 영문 대소문자 무시', () async {
      await history.appendTurn(turn: _draft('100% 확실', answer: 'Yes'));
      await history.appendTurn(turn: _draft('100 확실', answer: 'no'));

      expect(await store.searchTurns(terms: ['0%'], limit: 8), hasLength(1));
      expect(await store.searchTurns(terms: ['yes'], limit: 8), hasLength(1));
    });

    test('from 이상 · to 미만', () async {
      await history.appendTurn(turn: _draft('이사 1'));
      clock.value = DateTime(2026, 11, 3, 10);
      await history.appendTurn(turn: _draft('이사 2'));
      clock.value = DateTime(2026, 11, 5, 10);
      await history.appendTurn(turn: _draft('이사 3'));

      final hits = await store.searchTurns(
        terms: ['이사'],
        from: DateTime(2026, 11, 2),
        to: DateTime(2026, 11, 4),
        limit: 8,
      );

      expect([for (final h in hits) h.question], ['이사 2']);
    });

    test('빈 낱말뿐이면 빈 목록', () async {
      await history.appendTurn(turn: _draft('q'));

      expect(await store.searchTurns(terms: ['  '], limit: 8), isEmpty);
    });
  });
}

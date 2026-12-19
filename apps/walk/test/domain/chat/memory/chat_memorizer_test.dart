import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/conversation.dart';
import 'package:walk/domain/chat/entity/wiki_note.dart';
import 'package:walk/domain/chat/memory/chat_memorizer.dart';
import 'package:walk/domain/chat/memory/memory_notices.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';
import 'package:walk/domain/chat/repository/wiki_repository.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/domain/chat/usecase/wiki_distiller.dart';

import '../../../support/fake_chat_memory.dart';
import '../../../support/fake_chat_settings.dart';

class _Distiller extends Mock implements WikiDistiller {}

class _History implements ChatHistoryRepository {
  final turnsById = <String, List<ChatTurnRecord>>{};

  @override
  Future<List<ChatTurnRecord>> turns(String conversationId) async =>
      turnsById[conversationId] ?? const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 만들기 · 고치기 · 읽기만 하는 메모리 위키.
class _Wiki implements WikiRepository {
  final stored = <WikiNote>[];
  var _next = 1;

  @override
  Future<List<WikiNote>> all() async => [...stored];

  @override
  Future<List<WikiNote>> byIds(List<int> ids) async => [
    for (final id in ids) ...stored.where((n) => n.id == id),
  ];

  @override
  Future<int> create(WikiNoteDraft draft) async {
    final id = _next++;
    stored.add(
      WikiNote(
        id: id,
        title: draft.title,
        summary: draft.summary,
        body: draft.body,
        sourceConversationId: draft.sourceConversationId,
        createdAt: DateTime(2026, 11, 1),
        updatedAt: DateTime(2026, 11, 1),
        autoMemory: draft.autoMemory,
        kind: draft.kind,
      ),
    );
    return id;
  }

  @override
  Future<void> update(int id, WikiNoteDraft draft) async {
    final i = stored.indexWhere((n) => n.id == id);
    if (i < 0) throw StateError('no note');
    final old = stored[i];
    stored[i] = WikiNote(
      id: id,
      title: draft.title,
      summary: draft.summary,
      body: draft.body,
      sourceConversationId:
          draft.sourceConversationId ?? old.sourceConversationId,
      createdAt: old.createdAt,
      updatedAt: DateTime(2026, 11, 2),
      autoMemory: old.autoMemory,
      kind: old.kind,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ChatTurnRecord _turn(String c, int seq) => ChatTurnRecord(
  conversationId: c,
  seq: seq,
  question: 'q$seq',
  answer: 'a$seq',
  citedEntryIds: const [],
  stopped: false,
  vendor: ChatVendor.anthropic,
  model: 'm',
  askedAt: DateTime(2026, 11, 1, seq),
);

WikiDistillResult _create(String title, {String body = '본문'}) =>
    WikiDistillResult.candidates([
      WikiCandidate.create(title: title, summary: '요약', body: body),
    ]);

void main() {
  late _Distiller distiller;
  late FakeChatMemoryStore store;
  late _History history;
  late _Wiki wiki;
  late FakeChatSettings settings;
  late FakeChatMemorySettings memory;
  late MemoryNotices notices;
  late ChatMemorizer memorizer;

  setUpAll(() => registerFallbackValue(<ChatTurnRecord>[]));

  setUp(() {
    distiller = _Distiller();
    store = FakeChatMemoryStore();
    history = _History();
    wiki = _Wiki();
    settings = FakeChatSettings('sk-ant-test')
      ..consentedVendor = ChatVendor.anthropic;
    memory = FakeChatMemorySettings();
    notices = MemoryNotices();
    memorizer = ChatMemorizer(
      distiller,
      store,
      history,
      wiki,
      settings,
      memory,
      notices,
    );
    when(
      () => distiller.memorize(
        fresh: any(named: 'fresh'),
        earlier: any(named: 'earlier'),
        forgotten: any(named: 'forgotten'),
      ),
    ).thenAnswer((_) async => _create('이사 계획'));
  });

  /// c1 에 seq 1..[last] 턴, [done] 까지 정리.
  void conversation(String id, {required int last, int? done = 0}) {
    history.turnsById[id] = [for (var i = 1; i <= last; i++) _turn(id, i)];
    store
      ..memorized[id] = done
      ..lastSeq[id] = last;
  }

  group('돌릴지', () {
    test('새 턴이 있는 대화를 정리하고 자동 표시 · 출처로 위키에 만든다', () async {
      conversation('c1', last: 2);

      await memorizer.run();

      final note = wiki.stored.single;
      expect(note.title, '이사 계획');
      expect(note.autoMemory, isTrue);
      expect(note.sourceConversationId, 'c1');
      expect(store.memorized['c1'], 2);
    });

    test('자동 기억을 끄면 돌리지 않는다', () async {
      conversation('c1', last: 2);
      memory.autoMemory = false;

      await memorizer.run();

      verifyNever(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      );
      expect(store.memorized['c1'], 0);
    });

    test('키가 없으면 · 전송 동의가 없으면 돌리지 않는다', () async {
      conversation('c1', last: 2);
      settings.consentedVendor = null;
      await memorizer.run();
      settings
        ..consentedVendor = ChatVendor.anthropic
        ..key = null;
      await memorizer.run();

      expect(wiki.stored, isEmpty);
      expect(store.memorized['c1'], 0);
    });

    test('잠겨 있으면(canRun false) 돌리지 않는다', () async {
      conversation('c1', last: 2);

      await memorizer.run(canRun: () => false);

      expect(wiki.stored, isEmpty);
      expect(store.memorized['c1'], 0);
    });

    test('자동 기억 전 대화(null)는 돌아보지 않는다', () async {
      conversation('old', last: 3, done: null);

      await memorizer.run();

      expect(wiki.stored, isEmpty);
    });
  });

  group('중복 방지', () {
    test('정리한 뒤 새 턴만 보내고 앞 턴 둘은 맥락으로', () async {
      conversation('c1', last: 5, done: 3);

      await memorizer.run();

      final call = verify(
        () => distiller.memorize(
          fresh: captureAny(named: 'fresh'),
          earlier: captureAny(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      )..called(1);
      final fresh = call.captured[0] as List<ChatTurnRecord>;
      final earlier = call.captured[1] as List<ChatTurnRecord>;
      expect([for (final t in fresh) t.seq], [4, 5]);
      expect([for (final t in earlier) t.seq], [2, 3]);
      expect(store.memorized['c1'], 5);
    });

    test('새 턴이 없으면 다시 돌리지 않는다', () async {
      conversation('c1', last: 2);
      await memorizer.run();
      await memorizer.run();

      verify(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).called(1);
    });

    test('같은 제목의 메모가 있으면 새로 만들지 않고 그 메모에 더한다', () async {
      conversation('c1', last: 1);
      await wiki.create(
        const WikiNoteDraft(title: '이사 계획', summary: '옛 요약', body: '옛 본문'),
      );
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer((_) async => _create(' 이사  계획 ', body: '새 본문'));

      await memorizer.run();

      final note = wiki.stored.single;
      expect(note.body, '옛 본문\n새 본문');
      expect(note.autoMemory, isFalse);
    });

    test('update 후보는 그 메모를 고친다(없는 id 면 버린다)', () async {
      conversation('c1', last: 1);
      await wiki.create(
        const WikiNoteDraft(title: '커피', summary: '라떼', body: '라떼'),
      );
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer(
        (_) async => const WikiDistillResult.candidates([
          WikiCandidate.update(
            id: 1,
            title: '커피',
            summary: '아메리카노로 바꿈',
            body: '라떼 → 아메리카노',
          ),
          WikiCandidate.update(id: 9, title: 'x', summary: 'y', body: ''),
        ]),
      );

      await memorizer.run();

      expect(wiki.stored.single.summary, '아메리카노로 바꿈');
      expect(store.memorized['c1'], 1);
    });

    test('돌고 있는 동안 다시 부르면 끝난 뒤 한 번 더 돈다', () async {
      conversation('c1', last: 1);
      final gate = Completer<WikiDistillResult>();
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer((_) => gate.future);

      final first = memorizer.run();
      await pumpEventQueue();
      // 그 사이 새 턴이 쌓였다.
      history.turnsById['c1'] = [_turn('c1', 1), _turn('c1', 2)];
      store.lastSeq['c1'] = 2;
      final second = memorizer.run();
      gate.complete(const WikiDistillResult.candidates([]));
      await Future.wait([first, second]);
      await memorizer.idle;

      final calls = verify(
        () => distiller.memorize(
          fresh: captureAny(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      )..called(2);
      expect([for (final t in calls.captured.last as List) t.seq], [2]);
      expect(store.memorized['c1'], 2);
    });
  });

  group('지운 메모', () {
    test('지운 제목은 다시 만들지 않고, 지운 제목을 정리 요청에 넘긴다', () async {
      conversation('c1', last: 1);
      await memory.forget('이사 계획');

      await memorizer.run();

      expect(wiki.stored, isEmpty);
      verify(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: ['이사 계획'],
        ),
      ).called(1);
      // 정리는 한 것으로 — 같은 턴을 다시 보내지 않는다.
      expect(store.memorized['c1'], 1);
    });
  });

  group('실패', () {
    test('네트워크 등 실패면 표시를 남기지 않아 다음 기회에 다시 돈다', () async {
      conversation('c1', last: 1);
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer(
        (_) async => const WikiDistillResult.failed(ChatFailure.network),
      );

      await memorizer.run();
      expect(store.memorized['c1'], 0);

      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer((_) async => _create('이사 계획'));
      await memorizer.run();
      expect(store.memorized['c1'], 1);
      expect(wiki.stored, hasLength(1));
    });

    test('응답을 못 읽으면 3번째에 넘긴다', () async {
      conversation('c1', last: 1);
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer((_) async => const WikiDistillResult.unparsable());

      await memorizer.run();
      await memorizer.run();
      expect(store.memorized['c1'], 0);
      await memorizer.run();
      expect(store.memorized['c1'], 1);
    });

    test('정리 사이 잠기면 위키에 쓰지 않는다', () async {
      conversation('c1', last: 1);
      var unlocked = true;
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer((_) async {
        unlocked = false;
        return _create('이사 계획');
      });

      await memorizer.run(canRun: () => unlocked);

      expect(wiki.stored, isEmpty);
      expect(store.memorized['c1'], 0);
    });
  });

  test('다시 켜면 지금까지의 대화를 정리한 것으로 둔다', () async {
    conversation('c1', last: 4);
    memory.autoMemory = false;

    await memorizer.setEnabled(true);

    expect(memory.autoMemory, isTrue);
    expect(store.markAllCalls, 1);
    expect(store.memorized['c1'], 4);
    await memorizer.run();
    expect(wiki.stored, isEmpty);
  });

  group('결과 알림 · 지금 정리(2026-12-16)', () {
    test('만들고 고친 수를 MemoryNotices 에 더한다', () async {
      conversation('c1', last: 1);
      await wiki.create(
        const WikiNoteDraft(title: '커피', summary: '라떼', body: '라떼'),
      );
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer(
        (_) async => const WikiDistillResult.candidates([
          WikiCandidate.update(id: 1, title: '커피', summary: '아메', body: '아메'),
          WikiCandidate.create(title: '이사', summary: '요약', body: '본문'),
        ]),
      );

      await memorizer.run();

      expect(notices.pending, const MemorizeOutcome(created: 1, updated: 1));
    });

    test('남긴 것이 없으면 알리지 않는다', () async {
      conversation('c1', last: 1);
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer((_) async => const WikiDistillResult.candidates([]));
      final changes = <void>[];
      final sub = notices.changes.listen(changes.add);

      await memorizer.run();
      await Future<void>.delayed(Duration.zero);

      expect(notices.pending.isEmpty, isTrue);
      expect(changes, isEmpty);
      await sub.cancel();
    });

    test('force 면 자동 기억을 꺼 두어도 돈다(키 · 잠금은 본다)', () async {
      conversation('c1', last: 2);
      memory.autoMemory = false;

      await memorizer.run(force: true, canRun: () => false);
      expect(wiki.stored, isEmpty);

      await memorizer.run(force: true);
      expect(wiki.stored.single.title, '이사 계획');
      expect(store.memorized['c1'], 2);
    });

    test('고정 메모(내 취향)는 고치지도, 같은 제목으로 더하지도 않는다', () async {
      conversation('c1', last: 1);
      await wiki.create(
        const WikiNoteDraft(
          title: '내 취향',
          summary: '프로필',
          body: '프로필 본문',
          kind: WikiNoteKind.tasteProfile,
        ),
      );
      when(
        () => distiller.memorize(
          fresh: any(named: 'fresh'),
          earlier: any(named: 'earlier'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer(
        (_) async => const WikiDistillResult.candidates([
          WikiCandidate.update(id: 1, title: '내 취향', summary: 'x', body: 'x'),
          WikiCandidate.create(title: '내 취향', summary: 'y', body: 'y'),
        ]),
      );

      await memorizer.run();

      expect(wiki.stored.single.body, '프로필 본문');
      expect(notices.pending.isEmpty, isTrue);
    });
  });
}

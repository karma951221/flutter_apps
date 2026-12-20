import 'dart:async';
import 'dart:convert';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_style_settings.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/conversation.dart';
import 'package:walk/domain/chat/persona/answer_feedback.dart';
import 'package:walk/domain/chat/persona/persona_learner.dart';
import 'package:walk/domain/chat/persona/persona_prompt.dart';
import 'package:walk/domain/chat/persona/persona_source_store.dart';
import 'package:walk/domain/chat/persona/persona_trait.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/fake_chat_history.dart';
import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_model_registry.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_chat_style_settings.dart';
import '../../../support/fake_chat_usage_log.dart';
import '../../../support/fake_persona.dart';
import '../../../support/fake_wiki_repository.dart';

class _Ids extends IdGenerator {
  _Ids() : super(const Uuid());

  @override
  String newId() => 'q1';
}

class _Model implements ChatModel {
  final replies = <List<Object>>[];
  final requests = <ModelRequest>[];

  @override
  bool get progressNotes => false;

  @override
  ChatVendor get vendor => ChatVendor.anthropic;

  @override
  Future<ModelListResult> listModels(String apiKey) async =>
      const ModelListResult.ok([]);

  @override
  Stream<ModelEvent> stream(ModelRequest request) async* {
    requests.add(request);
    final items = replies.isEmpty ? _reply('{"ops":[]}') : replies.removeAt(0);
    for (final item in items) {
      if (item is ModelEvent) {
        yield item;
      } else {
        throw item;
      }
    }
  }
}

List<Object> _reply(String text, {StopKind stop = StopKind.endTurn}) => [
  ModelEvent.completed(
    message: AssistantMessage(parts: [AssistantPart.text(text)]),
    stop: stop,
    usage: const TokenUsage(inputTokens: 100, outputTokens: 20),
  ),
];

List<Object> _ops(List<Map<String, Object?>> ops) =>
    _reply(jsonEncode({'ops': ops}));

class _History implements ChatHistoryRepository {
  final turnsById = <String, List<ChatTurnRecord>>{};

  @override
  Future<List<ChatTurnRecord>> turns(String conversationId) async =>
      turnsById[conversationId] ?? const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ChatTurnRecord _turn(String c, int seq, {String? q, String? a}) =>
    ChatTurnRecord(
      conversationId: c,
      seq: seq,
      question: q ?? 'q$seq',
      answer: a ?? 'a$seq',
      citedEntryIds: const [],
      stopped: false,
      vendor: ChatVendor.anthropic,
      model: 'm',
      askedAt: DateTime(2026, 12, 1, seq),
    );

PendingFeedback _pending(
  String c,
  int seq,
  AnswerRating rating, {
  List<AnswerDislikeReason> reasons = const [],
  String? note,
  String? next,
}) => (
  conversationId: c,
  seq: seq,
  question: '점심 뭐 먹지',
  answer: '김치찌개를 추천해요',
  feedback: AnswerFeedback(
    rating: rating,
    reasons: reasons,
    note: note,
    ratedAt: DateTime(2026, 12, 18, seq),
  ),
  nextQuestion: next,
);

PersonaTrait _trait(
  int id,
  String text, {
  int strength = 2,
  PersonaCategory category = PersonaCategory.style,
  DateTime? lastSeenAt,
}) => PersonaTrait(
  id: id,
  category: category,
  text: text,
  strength: strength,
  evidenceCount: strength,
  createdAt: DateTime(2026, 12, 1),
  lastSeenAt: lastSeenAt ?? DateTime(2026, 12, 18),
);

void main() {
  final now = DateTime(2026, 12, 19, 9);
  late MutableClock clock;
  late FakeChatSettings settings;
  late FakeChatModelCatalog catalog;
  late FakeChatUsageLog usage;
  late _History history;
  late FakePersonaSourceStore store;
  late FakePersonaRepository persona;
  late FakePersonaSettings personaSettings;
  late FakeChatStyleSettings style;
  late FakeWikiRepository wiki;
  late _Model model;

  setUp(() async {
    clock = MutableClock(now);
    settings = FakeChatSettings('sk-ant-test')
      ..consentedVendor = ChatVendor.anthropic;
    catalog = FakeChatModelCatalog();
    await catalog.replace(ChatVendor.anthropic, [
      ModelInfo(id: 'claude-sonnet-9-9', displayName: 's'),
      ModelInfo(id: 'claude-haiku-9-5', displayName: 'h'),
    ], now);
    usage = FakeChatUsageLog();
    history = _History();
    store = FakePersonaSourceStore();
    persona = FakePersonaRepository();
    personaSettings = FakePersonaSettings();
    style = FakeChatStyleSettings();
    wiki = FakeWikiRepository();
    model = _Model();
  });

  PersonaLearner learner() => PersonaLearner(
    FakeChatModelRegistry({ChatVendor.anthropic: model}),
    settings,
    catalog,
    history,
    FakeChatHistorySettings(),
    wiki,
    store,
    persona,
    personaSettings,
    usage,
    _Ids(),
    clock,
    style: style,
  );

  group('돌릴지', () {
    test('배울 것이 없으면 부르지 않는다', () async {
      expect(await learner().once(), PersonaLearnOutcome.skipped);
      expect(model.requests, isEmpty);
    });

    test('스위치 · 키 · 동의 · 잠김이면 부르지 않는다', () async {
      store.pending = [_pending('c1', 1, AnswerRating.up)];
      personaSettings.learn = false;
      expect(await learner().once(), PersonaLearnOutcome.skipped);
      personaSettings.learn = true;

      settings.consentedVendor = null;
      expect(await learner().once(), PersonaLearnOutcome.skipped);
      settings.consentedVendor = ChatVendor.anthropic;

      expect(
        await learner().once(canRun: () => false),
        PersonaLearnOutcome.skipped,
      );
      expect(model.requests, isEmpty);
    });

    test('초안 모델로 도구 · 생각 없이 한 번 보내고 사용량을 personaLearn 으로 남긴다', () async {
      store.pending = [_pending('c1', 1, AnswerRating.up)];
      expect(await learner().once(), PersonaLearnOutcome.applied);
      final request = model.requests.single;
      expect(request.model, 'claude-haiku-9-5');
      expect(request.tools, isEmpty);
      expect(request.thinking, isFalse);
      expect(request.webSearch, isFalse);
      expect(request.system, PersonaPrompt.system);
      expect(usage.records.single.purpose, ChatUsagePurpose.personaLearn);
    });
  });

  group('보내는 글', () {
    test('평가 · 이유 · 한 줄 · 다음 질문과 새 대화 턴 · 지운 성향 · 위키 색인을 싣는다', () async {
      store.pending = [
        _pending(
          'c1',
          2,
          AnswerRating.down,
          reasons: [AnswerDislikeReason.tooLong],
          note: '세 줄이면 돼',
          next: '아니 짧게',
        ),
      ];
      store.backlogs = [(conversationId: 'c2', personaSeq: 1, lastSeq: 3)];
      history.turnsById['c2'] = [
        _turn('c2', 1, q: '이미 본 질문'),
        _turn('c2', 2, q: '난 매운 거 좋아해'),
        _turn('c2', 3),
      ];
      personaSettings.forgotten = ['장황한 서론'];
      persona.stored.add(_trait(7, '핵심부터 짧게'));

      await learner().once();

      final text = (model.requests.single.messages.single as UserMessage).text;
      expect(text, contains('싫어요 · 이유: 너무 길어 · 한 줄: "세 줄이면 돼"'));
      expect(text, contains('다음 질문: 아니 짧게'));
      expect(text, contains('난 매운 거 좋아해'));
      expect(text, isNot(contains('이미 본 질문')));
      expect(text, contains('<forgotten>\n장황한 서론'));
      expect(text, contains('[7] (style, 강도 2) 핵심부터 짧게'));
      // 성공하면 평가를 배운 것으로, 대화를 끝까지 돌아본 것으로.
      expect(store.learned.single.rating, AnswerRating.down);
      expect(store.seen, [('c2', 3)]);
    });

    test('말투를 정해 두었으면 말투 이유로 만들지 말라고 알린다', () async {
      store.pending = [_pending('c1', 1, AnswerRating.up)];
      style.tone = ChatTone.warm;
      await learner().once();
      final text = (model.requests.single.messages.single as UserMessage).text;
      expect(text, contains('말투를 직접 정해 두었다'));
    });
  });

  group('반영', () {
    test('add 는 강도 1로 만들고, 같은 글이 있으면 reinforce 한다', () async {
      persona.stored.add(_trait(1, '핵심부터 짧게 답한다', strength: 2));
      store.pending = [_pending('c1', 1, AnswerRating.down)];
      model.replies.add(
        _ops([
          {'op': 'add', 'category': 'taste', 'text': '국물 요리를 좋아한다'},
          {'op': 'add', 'category': 'style', 'text': '핵심부터 짧게 답한다.'},
        ]),
      );
      await learner().once();

      final added = persona.stored.firstWhere((t) => t.id != 1);
      expect(added.text, '국물 요리를 좋아한다');
      expect(added.category, PersonaCategory.taste);
      expect(added.strength, 1);
      expect(persona.byId(1)!.strength, 3);
      expect(persona.byId(1)!.evidenceCount, 3);
      expect(persona.byId(1)!.lastSeenAt, now);
    });

    test('지운 성향은 add · revise 로 다시 만들지 않는다', () async {
      personaSettings.forgotten = [personaTextKey('장황한 서론을 쓴다')];
      persona.stored.add(_trait(2, '표로 답한다'));
      store.pending = [_pending('c1', 1, AnswerRating.down)];
      model.replies.add(
        _ops([
          {'op': 'add', 'category': 'style', 'text': '장황한 서론을 쓴다'},
          {'op': 'revise', 'id': 2, 'text': '장황한 서론을 쓴다'},
        ]),
      );
      await learner().once();
      expect(persona.stored.map((t) => t.text), ['표로 답한다']);
    });

    test('weaken 은 강도를 낮추고 0 이 되면 지운다(지운 성향에는 넣지 않는다)', () async {
      persona.stored
        ..add(_trait(1, '하나', strength: 1))
        ..add(_trait(2, '둘', strength: 3));
      store.pending = [_pending('c1', 1, AnswerRating.down)];
      model.replies.add(
        _ops([
          {'op': 'weaken', 'id': 1},
          {'op': 'weaken', 'id': 2},
        ]),
      );
      await learner().once();
      expect(persona.byId(1), isNull);
      expect(persona.byId(2)!.strength, 2);
      expect(personaSettings.forgotten, isEmpty);
    });

    test('한 항목에는 한 번만, 없는 id 는 버린다', () async {
      persona.stored.add(_trait(1, '하나', strength: 2));
      store.pending = [_pending('c1', 1, AnswerRating.up)];
      model.replies.add(
        _ops([
          {'op': 'reinforce', 'id': 1},
          {'op': 'reinforce', 'id': 1},
          {'op': 'reinforce', 'id': 99},
        ]),
      );
      await learner().once();
      expect(persona.byId(1)!.strength, 3);
    });

    test('30개가 차면 강도 낮고 오래된 것부터 버린다', () async {
      for (var i = 1; i <= maxPersonaTraits; i++) {
        persona.stored.add(
          _trait(
            i,
            't$i',
            strength: i == 5 || i == 6 ? 1 : 3,
            lastSeenAt: DateTime(2026, 12, i == 5 ? 1 : 10),
          ),
        );
      }
      store.pending = [_pending('c1', 1, AnswerRating.down)];
      model.replies.add(
        _ops([
          {'op': 'add', 'category': 'avoid', 'text': '새 항목'},
        ]),
      );
      await learner().once();
      expect(persona.stored, hasLength(maxPersonaTraits));
      expect(persona.byId(5), isNull);
      expect(persona.byId(6), isNotNull);
    });
  });

  group('유효기간', () {
    test('60일마다 effective 강도가 1씩 낮고, reinforce 는 그 값에서 다시 오른다', () async {
      final old = _trait(
        1,
        '오래된 성향',
        strength: 4,
        lastSeenAt: now.subtract(const Duration(days: 125)),
      );
      expect(old.effectiveStrength(now), 2);
      persona.stored.add(old);
      store.pending = [_pending('c1', 1, AnswerRating.up)];
      model.replies.add(
        _ops([
          {'op': 'reinforce', 'id': 1},
        ]),
      );
      await learner().once();
      expect(persona.byId(1)!.strength, 3);
      expect(persona.byId(1)!.lastSeenAt, now);
    });

    test('effective 강도가 0 이하인 항목은 돌 때 지운다', () async {
      persona.stored.add(
        _trait(
          1,
          '사라질 성향',
          strength: 1,
          lastSeenAt: now.subtract(const Duration(days: 61)),
        ),
      );
      store.pending = [_pending('c1', 1, AnswerRating.up)];
      await learner().once();
      expect(persona.stored, isEmpty);
      final text = (model.requests.single.messages.single as UserMessage).text;
      expect(text, isNot(contains('사라질 성향')));
    });
  });

  group('실패', () {
    test('네트워크 실패면 표시를 남기지 않는다', () async {
      store.pending = [_pending('c1', 1, AnswerRating.up)];
      model.replies.add([const ChatModelException(ChatModelErrorKind.network)]);
      expect(await learner().once(), PersonaLearnOutcome.failed);
      expect(store.learned, isEmpty);
    });

    test('응답을 못 읽으면 3번째에 배운 것으로 넘긴다', () async {
      store.pending = [_pending('c1', 1, AnswerRating.up)];
      final subject = learner();
      for (var i = 0; i < 3; i++) {
        model.replies.add(_reply('모르겠어요'));
      }
      expect(await subject.once(), PersonaLearnOutcome.unparsable);
      expect(await subject.once(), PersonaLearnOutcome.unparsable);
      expect(store.learned, isEmpty);
      expect(await subject.once(), PersonaLearnOutcome.unparsable);
      expect(store.learned, hasLength(1));
    });

    test('배우는 사이 잠기면 쓰지 않는다', () async {
      store.pending = [_pending('c1', 1, AnswerRating.down)];
      model.replies.add(
        _ops([
          {'op': 'add', 'category': 'style', 'text': '짧게'},
        ]),
      );
      var calls = 0;
      final outcome = await learner().once(canRun: () => calls++ == 0);
      expect(outcome, PersonaLearnOutcome.skipped);
      expect(persona.stored, isEmpty);
      expect(store.learned, isEmpty);
    });
  });

  test('스위치를 다시 켜면 지금까지를 돌아본 것으로 둔다', () async {
    personaSettings.learn = false;
    await learner().setEnabled(true);
    expect(store.markAllCalls, 1);
    expect(personaSettings.learn, isTrue);
    await learner().setEnabled(true);
    expect(store.markAllCalls, 1);
  });

  test('run 은 던지지 않고, 돌고 있으면 끝난 뒤 한 번 더 돈다', () async {
    store.pending = [_pending('c1', 1, AnswerRating.up)];
    final subject = learner();
    final first = subject.run();
    store.pending = [...store.pending, _pending('c1', 2, AnswerRating.up)];
    final second = subject.run();
    await Future.wait([first, second]);
    await subject.idle;
    expect(store.learned.map((l) => l.seq), containsAll([1, 2]));
  });

  test('serialized 는 쓰기를 한 줄로 세우고, 앞 일이 던져도 다음 일은 돈다', () async {
    final l = learner();
    final order = <String>[];
    final gate = Completer<void>();
    final first = l.serialized(() async {
      order.add('a:start');
      await gate.future;
      order.add('a:end');
      throw StateError('x');
    });
    final second = l.serialized(() async {
      order.add('b');
      return 2;
    });
    await pumpEventQueue();
    expect(order, ['a:start']);
    gate.complete();
    await expectLater(first, throwsStateError);
    expect(await second, 2);
    expect(order, ['a:start', 'a:end', 'b']);
  });
}

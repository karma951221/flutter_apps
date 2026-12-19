import 'dart:async';
import 'dart:convert';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/ai_action/ai_actions.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_trace.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/tool/life_tools.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/chat/tool/wiki_tools.dart';
import 'package:walk/domain/chat/tool/workspace_tools.dart';
import 'package:walk/domain/chat/usecase/chat_model_choice.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/domain/chat/wiki/wiki_context_policy.dart';

import '../../../support/fake_chat_key_verifier.dart';
import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_model_registry.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_chat_usage_log.dart';

// 가짜 모델 · 도구 준비는 chat_session_write_tools_test.dart 와 같다.

class _MockLifeTools extends Mock implements LifeTools {}

class _MockWikiTools extends Mock implements WikiTools {}

class _MockWorkspaceTools extends Mock implements WorkspaceTools {}

class _NoWiki implements WikiContextPolicy {
  @override
  Future<WikiContext> build({required String question}) async =>
      WikiContext.none;
}

class _SeqIds implements IdGenerator {
  int _n = 0;

  @override
  String newId() => 'id-${++_n}';
}

class _FixedClock extends Clock {
  _FixedClock(this.value);

  final DateTime value;

  @override
  DateTime now() => value;
}

/// 한 번 부를 때마다 준비된 라운드 하나를 흘리고, 받은 요청을 기록한다.
class _FakeModel implements ChatModel {
  _FakeModel(this.rounds);

  @override
  bool progressNotes = false;

  final List<List<ModelEvent>> rounds;
  final requests = <ModelRequest>[];

  @override
  Future<ModelListResult> listModels(String apiKey) async =>
      const ModelListResult.ok([]);

  @override
  var vendor = ChatVendor.anthropic;

  @override
  Stream<ModelEvent> stream(ModelRequest request) async* {
    final index = requests.length;
    requests.add(request);
    for (final item in rounds[index]) {
      yield item;
    }
  }
}

ModelEvent _done(List<AssistantPart> parts, StopKind stop) =>
    ModelEvent.completed(
      message: AssistantMessage(parts: parts),
      stop: stop,
      usage: null,
    );

List<ModelEvent> _answer(String text) => [
  ModelEvent.textDelta(text),
  _done([AssistantPart.text(text)], StopKind.endTurn),
];

List<ModelEvent> _calls(List<AssistantPart> parts) => [
  _done(parts, StopKind.toolUse),
];

ModelInfo _info(String id, int day) =>
    ModelInfo(id: id, displayName: id, createdAt: DateTime.utc(2026, 1, day));

const _rec = 'claude-sonnet-9-5';

AssistantPart _call(String id, String name) =>
    AssistantPart.toolCall(id: id, name: name, input: const {'x': 1});

/// 마지막 요청의 마지막 도구 결과들.
List<ToolResultPart> _lastResults(ModelRequest request) =>
    (request.messages.last as ToolResultsMessage).results;

/// 이름 · 결과를 정해 둔 도구. 부른 횟수를 센다.
class _Action extends AiAction {
  _Action(this.name, this.outcome, {this.readOnly = false});

  @override
  final String name;

  @override
  final bool readOnly;

  final AiActionOutcome Function() outcome;
  var calls = 0;

  @override
  ToolSpec get spec =>
      ToolSpec(name: name, description: 'd', parameters: const {});

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    calls++;
    return outcome();
  }
}

class _Group extends AiActionGroup {
  _Group(this.actions);

  @override
  final List<AiAction> actions;

  @override
  String get rule => '할 일 규칙';
}

void main() {
  late _MockLifeTools tools;
  late _MockWorkspaceTools workspace;
  late FakeChatSettings settings;
  late ChatModelChoice choice;
  final clock = _FixedClock(DateTime(2026, 12, 18, 9));
  const definitions = [
    ToolSpec(name: 'search_diary', description: 'd', parameters: {}),
  ];
  final receipt = AiActionReceipt(
    area: AiActionArea.todo,
    verb: AiActionVerb.created,
    title: '장보기',
    undo: () async => true,
  );
  const preview = AiActionPreview(
    area: AiActionArea.todo,
    verb: AiActionVerb.deleted,
    titles: ['장보기'],
    count: 1,
  );

  setUpAll(() async {
    await initializeDateFormatting('ko');
    registerFallbackValue(<String, Object?>{});
  });

  setUp(() async {
    tools = _MockLifeTools();
    when(
      () => tools.definitionsFor(images: any(named: 'images')),
    ).thenReturn(definitions);
    when(() => tools.inputSummary(any(), any())).thenAnswer(
      (i) => ToolInputSummary(
        kind: chatToolKindOf(i.positionalArguments[0] as String),
      ),
    );
    workspace = _MockWorkspaceTools();
    when(() => workspace.definitions).thenReturn(const []);
    when(() => workspace.writeDefinitions).thenReturn(const []);
    settings = FakeChatSettings('sk-ant-test-key');
    final catalog = FakeChatModelCatalog();
    final models = [_info(_rec, 5)];
    await catalog.replace(ChatVendor.anthropic, models, clock.value);
    final verifier = FakeChatKeyVerifier()
      ..stored = (ChatVendor.anthropic, ModelListResult.ok(models));
    choice = ChatModelChoice(settings, catalog, verifier, clock);
  });

  ChatSession session(
    ChatModel model, {
    List<AiAction>? actions,
    bool aiMode = true,
  }) => ChatSession(
    FakeChatModelRegistry({ChatVendor.anthropic: model}),
    tools,
    settings,
    choice,
    clock,
    FakeChatUsageLog(),
    _SeqIds(),
    const NoopChatTrace(),
    _NoWiki(),
    _MockWikiTools(),
    workspace,
    actions: actions == null ? null : AiActions.of([_Group(actions)]),
    aiMode: aiMode,
  );

  ({List<ChatEvent> events, Future<void> done}) listen(
    ChatSession chat,
    String question,
  ) {
    final events = <ChatEvent>[];
    final done = Completer<void>();
    chat.ask(question).listen(events.add, onDone: done.complete);
    return (events: events, done: done.future);
  }

  group('도구 · 시스템 줄', () {
    test('AI 모드 세션은 내 기록 참고를 꺼도 앱 조작 도구와 규칙을 싣는다', () async {
      final model = _FakeModel([_answer('네')]);
      final chat = session(
        model,
        actions: [
          _Action(
            'todo_list',
            () => const AiActionOutcome.done({}),
            readOnly: true,
          ),
          _Action('todo_create', () => const AiActionOutcome.done({})),
        ],
      )..useRecords = false;

      await chat.ask('질문').toList();

      final request = model.requests.single;
      expect(request.tools.map((t) => t.name), ['todo_list', 'todo_create']);
      expect(request.system, contains('지금은 AI 모드다'));
      expect(request.system, contains('할 일 규칙'));
    });

    test('물어보기 탭 세션은 앱 조작 규칙 · 도구는 싣고 AI 모드 줄은 뺀다', () async {
      final model = _FakeModel([_answer('네')]);
      final chat = session(
        model,
        actions: [_Action('todo_create', () => const AiActionOutcome.done({}))],
        aiMode: false,
      );

      await chat.ask('질문').toList();

      final request = model.requests.single;
      expect(request.tools.map((t) => t.name), contains('todo_create'));
      expect(request.system, contains('너는 앱을 직접 조작할 수 있다'));
      expect(request.system, isNot(contains('지금은 AI 모드다')));
    });

    test('도구가 없는 세션은 싣지 않는다', () async {
      final model = _FakeModel([_answer('네')]);

      await session(model).ask('질문').toList();

      expect(model.requests.single.tools.map((t) => t.name), ['search_diary']);
      expect(model.requests.single.system, isNot(contains('AI 모드')));
    });
  });

  test('쓰는 도구는 저장하고 actionDone → toolFinished, 모델에는 saved', () async {
    final create = _Action(
      'todo_create',
      () => AiActionOutcome.done({'title': '장보기'}, receipt: receipt),
    );
    final model = _FakeModel([
      _calls([_call('c1', 'todo_create')]),
      _answer('넣었어요'),
    ]);

    final events = await session(
      model,
      actions: [create],
    ).ask('장보기 넣어').toList();

    expect(create.calls, 1);
    final i = events.indexWhere((e) => e is ChatActionDone);
    expect(events[i], ChatEvent.actionDone(callId: 'c1', receipt: receipt));
    expect(
      (events[i + 1] as ChatToolFinished).summary.kind,
      ChatToolKind.appAction,
    );
    final result = _lastResults(model.requests[1]).single;
    final json = jsonDecode(result.json) as Map<String, Object?>;
    expect(json['status'], 'saved');
    expect(json['title'], '장보기');
    expect(events.last, isA<ChatFinished>());
  });

  test('읽기 도구는 결과 카드 없이 결과만', () async {
    final list = _Action(
      'todo_list',
      () => const AiActionOutcome.done({'todos': []}),
      readOnly: true,
    );
    final model = _FakeModel([
      _calls([_call('l1', 'todo_list')]),
      _answer('없어요'),
    ]);

    final events = await session(model, actions: [list]).ask('목록').toList();

    expect(events.whereType<ChatActionDone>(), isEmpty);
    expect(_lastResults(model.requests[1]).single.json, '{"todos":[]}');
  });

  test('거절된 값은 error 로 돌려준다', () async {
    final create = _Action(
      'todo_create',
      () => const AiActionOutcome.rejected('invalid_title'),
    );
    final model = _FakeModel([
      _calls([_call('c1', 'todo_create')]),
      _answer('다시'),
    ]);

    final events = await session(model, actions: [create]).ask('넣어').toList();

    expect(events.whereType<ChatActionDone>(), isEmpty);
    final result = _lastResults(model.requests[1]).single;
    expect(result.isError, isTrue);
    expect(result.json, '{"error":"invalid_title"}');
  });

  group('확인', () {
    late int applied;
    late _Action delete;

    setUp(() {
      applied = 0;
      delete = _Action(
        'todo_delete',
        () => AiActionOutcome.confirm(preview, () async {
          applied++;
          return AiActionOutcome.done({'deleted': 1}, receipt: receipt);
        }),
      );
    });

    test('확인하면 actionConfirm → approvalClosed → actionDone', () async {
      final model = _FakeModel([
        _calls([_call('d1', 'todo_delete')]),
        _answer('지웠어요'),
      ]);
      final chat = session(model, actions: [delete]);

      final run = listen(chat, '지워');
      await pumpEventQueue();
      expect(
        run.events.last,
        const ChatEvent.actionConfirm(callId: 'd1', preview: preview),
      );
      expect(applied, 0);
      expect(model.requests, hasLength(1));

      chat.decide('d1', true);
      await run.done;

      expect(applied, 1);
      final tail = run.events
          .skipWhile((e) => e is! ChatActionConfirm)
          .where((e) => e is! ChatText && e is! ChatPhaseChanged)
          .take(3)
          .toList();
      expect(tail[1], const ChatEvent.approvalClosed(callId: 'd1'));
      expect(tail[2], ChatEvent.actionDone(callId: 'd1', receipt: receipt));
      expect(
        jsonDecode(_lastResults(model.requests[1]).single.json),
        containsPair('status', 'saved'),
      );
    });

    test('취소하면 적용하지 않고 declined_by_user', () async {
      final model = _FakeModel([
        _calls([_call('d1', 'todo_delete')]),
        _answer('그대로 둘게요'),
      ]);
      final chat = session(model, actions: [delete]);

      final run = listen(chat, '지워');
      await pumpEventQueue();
      chat.decide('d1', false);
      await run.done;

      expect(applied, 0);
      expect(run.events.whereType<ChatActionDone>(), isEmpty);
      final finished = run.events.whereType<ChatToolFinished>().single;
      expect(finished.summary.declined, isTrue);
      expect(
        _lastResults(model.requests[1]).single.json,
        '{"status":"declined_by_user"}',
      );
    });

    test('기다리는 중에 멈추면 적용하지 않는다', () async {
      final model = _FakeModel([
        _calls([_call('d1', 'todo_delete')]),
      ]);
      final chat = session(model, actions: [delete]);

      final run = listen(chat, '지워');
      await pumpEventQueue();
      expect(run.events.last, isA<ChatActionConfirm>());
      chat.stop();
      await pumpEventQueue();

      expect(applied, 0);
    });
  });

  test('도구가 던지면 tool_failed', () async {
    final boom = _Action('todo_create', () => throw StateError('x'));
    final model = _FakeModel([
      _calls([_call('c1', 'todo_create')]),
      _answer('실패'),
    ]);

    await session(model, actions: [boom]).ask('넣어').toList();

    expect(
      _lastResults(model.requests[1]).single.json,
      '{"error":"tool_failed"}',
    );
  });
}

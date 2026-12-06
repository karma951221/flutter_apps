import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/attachment/attachment_rules.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_trace.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/conversation.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/chat/usecase/chat_model_choice.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/domain/chat/usecase/open_conversation.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/presentation/chat/cubit/chat_cubit.dart';
import 'package:walk/presentation/chat/cubit/chat_state.dart';
import 'package:walk/domain/chat/tool/event_form_tools.dart';

import '../../../support/fake_chat_key_verifier.dart';
import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/unused_chat_attachments.dart';

class _MockSession extends Mock implements ChatSession {}

class _MockDiary extends Mock implements DiaryRepository {}

class _MockHistory extends Mock implements ChatHistoryRepository {}

const _target = (vendor: ChatVendor.anthropic, model: 'claude-sonnet-9-5');

const _filled = ToolSummary(kind: ChatToolKind.todoForm, count: 1);

List<TodoDraft> _drafts(String title) => [TodoDraft(title: title)];

EventContent _event() => EventContent(
  categoryId: kDefaultCategoryId,
  title: '저녁',
  note: '',
  place: '',
  allDay: false,
  start: DateTime(2026, 12, 1, 19),
  end: DateTime(2026, 12, 1, 20),
  reminders: const [],
);

void main() {
  late _MockDiary diary;
  late _MockHistory history;
  late FakeChatSettings settings;
  late ChatModelChoice choice;
  late _MockSession session;
  late ChatCubit cubit;
  late StreamController<ChatEvent> events;

  setUpAll(() async {
    await initializeDateFormatting('ko');
    registerFallbackValue(<ChatTurnText>[]);
    registerFallbackValue(
      const ChatTurnDraft(
        question: '',
        answer: '',
        citedEntryIds: [],
        vendor: ChatVendor.anthropic,
        model: '',
      ),
    );
  });

  setUp(() async {
    diary = _MockDiary();
    history = _MockHistory();
    when(
      () => history.watchExists(any()),
    ).thenAnswer((_) => const Stream.empty());
    when(() => history.turns(any())).thenAnswer((_) async => const []);
    when(
      () => history.appendTurn(
        conversationId: any(named: 'conversationId'),
        turn: any(named: 'turn'),
      ),
    ).thenAnswer((_) async => (conversationId: 'c1', seq: 1));
    settings = FakeChatSettings('sk-ant-test')
      ..consentedVendor = ChatVendor.anthropic;
    final catalog = FakeChatModelCatalog();
    const sonnet = ModelInfo(id: 'claude-sonnet-9-5', displayName: 's');
    await catalog.replace(ChatVendor.anthropic, [sonnet], DateTime.now());
    final verifier = FakeChatKeyVerifier()
      ..stored = (ChatVendor.anthropic, const ModelListResult.ok([sonnet]));
    choice = ChatModelChoice(settings, catalog, verifier, const Clock());

    session = _MockSession();
    when(() => session.target).thenReturn(_target);
    when(() => session.attachmentRoom).thenReturn((
      images: 12,
      docs: 5,
      docBytes: AttachmentRules.maxDocBytesPerConversation,
    ));
    events = StreamController<ChatEvent>();
    when(() => session.ask(any())).thenAnswer((_) => events.stream);
    when(
      () => session.stop(),
    ).thenReturn(const ChatStopResult.kept(text: '채웠', citedEntryIds: []));
    cubit = ChatCubit(
      session,
      settings,
      diary,
      const NoopChatTrace(),
      choice,
      history,
      OpenConversation(),
      const Clock(),
      const UnusedWorkspace(),
      const UnusedAttachmentLoader(),
      FakePickedFileCache(),
    );
    await cubit.refresh(recheck: false);
  });

  tearDown(() async {
    unawaited(events.close());
    await cubit.close();
  });

  /// send 가 돌려준 Future.
  late Future<void> sent;

  Future<void> fill(List<String> titles, {bool withEvent = false}) async {
    sent = cubit.send('우유 사기');
    if (withEvent) {
      events.add(
        ChatEvent.formFill(callId: 'e0', draft: EventFillDraft(_event())),
      );
    }
    for (final (i, title) in titles.indexed) {
      events
        ..add(ChatEvent.toolStarted(callId: 't$i', name: 'fill_todo_form'))
        ..add(ChatEvent.todoForm(callId: 't$i', drafts: _drafts(title)))
        ..add(
          ChatEvent.toolFinished(
            callId: 't$i',
            name: 'fill_todo_form',
            summary: _filled,
          ),
        );
    }
    events.add(const ChatEvent.text('할 일을 채웠어요.'));
    await pumpEventQueue();
  }

  test('todoForm 은 지금 답 말풍선에 붙고 답이 끝나기 전엔 열지 않는다', () async {
    await fill(['우유 사기']);
    expect(cubit.state.bubbles.last.todoForms, [
      ChatTodoForm(callId: 't0', drafts: _drafts('우유 사기')),
    ]);
    expect(cubit.state.todoFormRequest, isNull);
  });

  test('답이 끝나면 첫 폼을 요청하고 consume 하면 비운다', () async {
    await fill(['우유 사기', '빨래']);
    events.add(const ChatEvent.finished(citedEntryIds: []));
    await sent;
    expect(
      cubit.state.todoFormRequest,
      ChatTodoForm(callId: 't0', drafts: _drafts('우유 사기')),
    );
    cubit.consumeTodoFormRequest();
    expect(cubit.state.todoFormRequest, isNull);
  });

  test('일정 폼이 함께 있으면 일정 폼만 연다', () async {
    await fill(['우유 사기'], withEvent: true);
    events.add(const ChatEvent.finished(citedEntryIds: []));
    await sent;
    expect(cubit.state.formRequest, isNotNull);
    expect(cubit.state.todoFormRequest, isNull);
    expect(cubit.state.bubbles.last.todoForms, hasLength(1));
  });

  test('실패하면 칩은 남기고 열지 않는다', () async {
    await fill(['우유 사기']);
    events.add(const ChatEvent.failed(ChatFailure.network));
    await sent;
    expect(cubit.state.bubbles.last.todoForms, hasLength(1));
    expect(cubit.state.todoFormRequest, isNull);
  });

  test('새 대화면 남은 요청을 비운다', () async {
    await fill(['우유 사기']);
    events.add(const ChatEvent.finished(citedEntryIds: []));
    await sent;
    cubit.newConversation();
    expect(cubit.state.todoFormRequest, isNull);
  });

  test('markTodoFormSaved 는 그 폼만 저장함으로', () async {
    await fill(['우유 사기', '빨래']);
    events.add(const ChatEvent.finished(citedEntryIds: []));
    await sent;
    cubit.markTodoFormSaved('t1');
    final forms = cubit.state.bubbles.last.todoForms;
    expect(forms[0].saved, isFalse);
    expect(forms[1].saved, isTrue);
    final before = cubit.state;
    cubit.markTodoFormSaved('nope');
    expect(cubit.state, before);
  });

  test('ChatTodoForm.toString 은 내용을 찍지 않는다', () {
    final form = ChatTodoForm(callId: 't0', drafts: _drafts('비밀 할 일'));
    expect(form.toString(), isNot(contains('비밀')));
  });
}

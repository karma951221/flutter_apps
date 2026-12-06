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

EventContent _content(String title) => EventContent(
  categoryId: kDefaultCategoryId,
  title: title,
  note: '',
  place: '강남',
  allDay: false,
  start: DateTime(2026, 12, 1, 19),
  end: DateTime(2026, 12, 1, 20),
  reminders: const [10],
);

const _filled = ToolSummary(kind: ChatToolKind.fillForm, count: 1);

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

  /// 질문을 보내고 [titles] 마다 fill_event_form 호출 · 결과를 흘린다.
  Future<void> fill(List<String> titles) async {
    sent = cubit.send('다음 주 화요일 7시 강남 저녁 약속');
    for (final (i, title) in titles.indexed) {
      events
        ..add(ChatEvent.toolStarted(callId: 'f$i', name: 'fill_event_form'))
        ..add(
          ChatEvent.formFill(
            callId: 'f$i',
            draft: EventFillDraft(_content(title)),
          ),
        )
        ..add(
          ChatEvent.toolFinished(
            callId: 'f$i',
            name: 'fill_event_form',
            summary: _filled,
          ),
        );
    }
    events.add(const ChatEvent.text('작성 화면을 채웠어요.'));
    await pumpEventQueue();
  }

  test('eventForm 은 지금 답 말풍선의 eventForms 에 붙는다 — 답이 끝나기 전엔 열지 않는다', () async {
    await fill(['저녁 약속']);

    final last = cubit.state.bubbles.last;
    expect(last.role, ChatRole.assistant);
    expect(last.forms, [
      ChatFormFill(callId: 'f0', draft: EventFillDraft(_content('저녁 약속'))),
    ]);
    expect(cubit.state.formRequest, isNull);
  });

  test('답이 끝나면 그 답의 첫 폼을 한 번 요청하고, consume 하면 비운다', () async {
    await fill(['저녁 약속', '점심 약속']);
    events.add(const ChatEvent.finished(citedEntryIds: []));
    await sent;

    expect(cubit.state.bubbles.last.forms, hasLength(2));
    expect(
      cubit.state.formRequest,
      ChatFormFill(callId: 'f0', draft: EventFillDraft(_content('저녁 약속'))),
    );

    cubit.consumeFormRequest();
    expect(cubit.state.formRequest, isNull);
  });

  test('폼이 없는 답은 요청하지 않는다', () async {
    await fill([]);
    events.add(const ChatEvent.finished(citedEntryIds: []));
    await sent;

    expect(cubit.state.bubbles.last.forms, isEmpty);
    expect(cubit.state.formRequest, isNull);
  });

  test('멈추면 칩은 남기고 자동으로 열지 않는다', () async {
    await fill(['저녁 약속']);

    cubit.stop();

    expect(cubit.state.bubbles.last.forms, hasLength(1));
    expect(cubit.state.formRequest, isNull);
  });

  test('실패하면 칩은 남기고 자동으로 열지 않는다', () async {
    await fill(['저녁 약속']);
    events.add(const ChatEvent.failed(ChatFailure.network));
    await sent;

    expect(cubit.state.bubbles.last.forms, hasLength(1));
    expect(cubit.state.formRequest, isNull);
  });

  test('새 대화면 남은 요청을 비운다', () async {
    await fill(['저녁 약속']);
    events.add(const ChatEvent.finished(citedEntryIds: []));
    await sent;

    cubit.newConversation();

    expect(cubit.state.formRequest, isNull);
    expect(cubit.state.bubbles, isEmpty);
  });

  test('markFormSaved 는 그 폼만 저장함으로', () async {
    await fill(['저녁 약속', '점심 약속']);
    events.add(const ChatEvent.finished(citedEntryIds: []));
    await sent;

    cubit.markFormSaved('f1');

    final forms = cubit.state.bubbles.last.forms;
    expect(forms[0].saved, isFalse);
    expect(forms[1].saved, isTrue);
    // 없는 callId 는 아무것도 바꾸지 않는다.
    final before = cubit.state;
    cubit.markFormSaved('nope');
    expect(cubit.state, before);
  });

  test('ChatFormFill.toString 은 일정 내용을 찍지 않는다', () {
    final form = ChatFormFill(
      callId: 'f0',
      draft: EventFillDraft(_content('비밀 약속')),
    );
    expect(form.toString(), isNot(contains('비밀')));
    expect(form.toString(), isNot(contains('강남')));
  });
}

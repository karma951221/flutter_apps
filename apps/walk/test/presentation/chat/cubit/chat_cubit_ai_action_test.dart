import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/ai_action/ai_action_changes.dart';
import 'package:walk/domain/chat/attachment/attachment_rules.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_trace.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/conversation.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';
import 'package:walk/domain/chat/usecase/chat_model_choice.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/domain/chat/usecase/open_conversation.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/presentation/ai_mode/cubit/ai_mode_state.dart';
import 'package:walk/presentation/chat/cubit/chat_cubit.dart';

import '../../../support/fake_chat_key_verifier.dart';
import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/unused_chat_attachments.dart';

class _MockSession extends Mock implements ChatSession {}

class _MockDiary extends Mock implements DiaryRepository {}

class _MockHistory extends Mock implements ChatHistoryRepository {}

const _target = (vendor: ChatVendor.anthropic, model: 'claude-sonnet-9-5');

void main() {
  late _MockDiary diary;
  late _MockHistory history;
  late FakeChatSettings settings;
  late ChatModelChoice choice;
  late AiActionChanges changes;

  setUpAll(() async {
    await initializeDateFormatting('ko');
    registerFallbackValue(<String, Object?>{});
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
    changes = AiActionChanges();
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
  });

  ChatCubit cubitOf(ChatSession session) => ChatCubit(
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
    actionChanges: changes,
  );

  late _MockSession session;
  late ChatCubit cubit;
  late StreamController<ChatEvent> events;
  late int undone;

  setUp(() async {
    session = _MockSession();
    when(() => session.target).thenReturn(_target);
    when(() => session.attachmentRoom).thenReturn((
      images: 12,
      docs: 5,
      docBytes: AttachmentRules.maxDocBytesPerConversation,
    ));
    events = StreamController<ChatEvent>();
    when(() => session.ask(any())).thenAnswer((_) => events.stream);
    when(() => session.stop()).thenReturn(const ChatStopResult.dropped());
    undone = 0;
    cubit = cubitOf(session);
    await cubit.refresh(recheck: false);
  });

  tearDown(() async {
    unawaited(events.close());
    await cubit.close();
  });

  List<AiModeCard> cards() => cubit.state.bubbles.last.actions;

  test('actionDone 은 답 말풍선에 결과 카드 · 앱 전체에 알림 · 되돌리기', () async {
    final areas = <AiActionArea>[];
    changes.changes.listen(areas.add);
    unawaited(cubit.send('7시 알람 맞춰 줘'));
    events.add(
      ChatEvent.actionDone(
        callId: 'a1',
        receipt: AiActionReceipt(
          area: AiActionArea.alarm,
          verb: AiActionVerb.created,
          title: '',
          undo: () async {
            undone++;
            return true;
          },
        ),
      ),
    );
    await pumpEventQueue();

    expect(cards().single.status, AiModeCardStatus.saved);
    expect(areas, [AiActionArea.alarm]);

    await cubit.undoAction('a1');
    await pumpEventQueue();
    expect(undone, 1);
    expect(cards().single.status, AiModeCardStatus.undone);
    expect(areas, [AiActionArea.alarm, AiActionArea.alarm]);
  });

  test('actionConfirm 은 확인 카드 — 답하면 세션에 전한다', () async {
    unawaited(cubit.send('할 일 지워 줘'));
    events.add(
      const ChatEvent.actionConfirm(
        callId: 'd1',
        preview: AiActionPreview(
          area: AiActionArea.todo,
          verb: AiActionVerb.deleted,
          titles: ['우유'],
          count: 1,
        ),
      ),
    );
    await pumpEventQueue();
    expect(cards().single.status, AiModeCardStatus.confirming);

    cubit.confirmAction('d1', false);
    verify(() => session.decide('d1', false)).called(1);
    expect(cards().single.status, AiModeCardStatus.declined);
    // 이미 답한 카드에는 다시 답하지 않는다.
    cubit.confirmAction('d1', true);
    verifyNever(() => session.decide('d1', true));
  });
}

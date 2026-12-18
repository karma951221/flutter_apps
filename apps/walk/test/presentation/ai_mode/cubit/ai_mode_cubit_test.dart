import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/chat/usecase/chat_model_choice.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/domain/diary/ai_action/ai_diary_access.dart';
import 'package:walk/presentation/ai_mode/cubit/ai_mode_cubit.dart';
import 'package:walk/presentation/ai_mode/cubit/ai_mode_state.dart';

import '../../../support/fake_chat_settings.dart';

class _Session extends Mock implements ChatSession {}

class _Choice extends Mock implements ChatModelChoice {}

const _preview = AiActionPreview(
  area: AiActionArea.todo,
  verb: AiActionVerb.deleted,
  titles: ['우유'],
  count: 1,
);

void main() {
  late _Session session;
  late _Choice choice;
  late FakeChatSettings settings;
  late StreamController<ChatEvent> events;
  late AiModeCubit cubit;
  late List<String> asked;

  setUp(() {
    session = _Session();
    choice = _Choice();
    settings = FakeChatSettings('sk-ant-key')
      ..consentedVendor = ChatVendor.anthropic;
    events = StreamController<ChatEvent>();
    asked = [];
    when(() => choice.currentModel).thenReturn('claude-x');
    when(() => session.ask(any())).thenAnswer((i) {
      asked.add(i.positionalArguments.single as String);
      return events.stream;
    });
    when(() => session.stop()).thenReturn(const ChatStopResult.idle());
    cubit = AiModeCubit(session, settings, choice);
  });

  tearDown(() => cubit.close());

  Future<void> openAndSend(String text) async {
    await cubit.open();
    cubit.send(text, screen: '도구 › 일정');
  }

  AiModeCard card() => cubit.state.turns.last.cards.single;

  test('키가 없으면 noKey, 동의가 없으면 needsConsent → 동의하면 ready', () async {
    settings.key = null;
    await cubit.open();
    expect(cubit.state.open, isTrue);
    expect(cubit.state.access, AiModeAccess.noKey);

    settings
      ..key = 'k'
      ..consentedVendor = null;
    await cubit.recheck();
    expect(cubit.state.access, AiModeAccess.needsConsent);

    await cubit.consent();
    expect(settings.consentedVendor, ChatVendor.anthropic);
    expect(cubit.state.access, AiModeAccess.ready);
  });

  test('보내면 지금 화면을 앞에 붙여 묻고, 글 · 카드를 모은다', () async {
    await openAndSend('팀 회의 3시로');
    expect(asked.single, '[지금 화면: 도구 › 일정]\n팀 회의 3시로');
    expect(cubit.state.running, isTrue);

    final receipt = AiActionReceipt(
      area: AiActionArea.event,
      verb: AiActionVerb.moved,
      title: '팀 회의',
      undo: () async => true,
    );
    events
      ..add(const ChatEvent.text('옮겼어요'))
      ..add(ChatEvent.actionDone(callId: 'c1', receipt: receipt))
      ..add(const ChatEvent.finished(citedEntryIds: []));
    await pumpEventQueue();

    final turn = cubit.state.turns.single;
    expect(turn.question, '팀 회의 3시로');
    expect(turn.answer, '옮겼어요');
    expect(turn.running, isFalse);
    expect(card().status, AiModeCardStatus.saved);
    expect(card().receipt, receipt);
  });

  test('되돌리기 — 되면 undone, 못 하면 undoFailed', () async {
    await openAndSend('넣어');
    var result = true;
    events.add(
      ChatEvent.actionDone(
        callId: 'c1',
        receipt: AiActionReceipt(
          area: AiActionArea.todo,
          verb: AiActionVerb.created,
          title: '우유',
          undo: () async => result,
        ),
      ),
    );
    await pumpEventQueue();

    await cubit.undo('c1');
    expect(card().status, AiModeCardStatus.undone);
    // 이미 되돌린 카드는 다시 되돌리지 않는다.
    result = false;
    await cubit.undo('c1');
    expect(card().status, AiModeCardStatus.undone);
  });

  test('되돌리기가 false 면 undoFailed', () async {
    await openAndSend('넣어');
    events.add(
      ChatEvent.actionDone(
        callId: 'c1',
        receipt: AiActionReceipt(
          area: AiActionArea.todo,
          verb: AiActionVerb.created,
          title: '우유',
          undo: () async => false,
        ),
      ),
    );
    await pumpEventQueue();
    await cubit.undo('c1');
    expect(card().status, AiModeCardStatus.undoFailed);
  });

  group('확인 카드', () {
    setUp(() async {
      await openAndSend('지워');
      events.add(
        const ChatEvent.actionConfirm(callId: 'd1', preview: _preview),
      );
      await pumpEventQueue();
    });

    test('확인하면 세션에 답하고 applying → 저장되면 saved', () async {
      expect(card().status, AiModeCardStatus.confirming);
      cubit.confirm('d1', true);
      verify(() => session.decide('d1', true)).called(1);
      expect(card().status, AiModeCardStatus.applying);

      events.add(
        const ChatEvent.actionDone(
          callId: 'd1',
          receipt: AiActionReceipt(
            area: AiActionArea.todo,
            verb: AiActionVerb.deleted,
            title: '우유',
          ),
        ),
      );
      await pumpEventQueue();
      expect(card().status, AiModeCardStatus.saved);
      expect(card().preview, _preview);
    });

    test('확인했는데 저장 결과 없이 끝나면 failed', () async {
      cubit.confirm('d1', true);
      events.add(
        const ChatEvent.toolFinished(
          callId: 'd1',
          name: 'todo_delete',
          summary: ToolSummary(
            kind: ChatToolKind.appAction,
            count: 0,
            isError: true,
          ),
        ),
      );
      await pumpEventQueue();
      expect(card().status, AiModeCardStatus.failed);
    });

    test('취소하면 declined', () {
      cubit.confirm('d1', false);
      verify(() => session.decide('d1', false)).called(1);
      expect(card().status, AiModeCardStatus.declined);
    });
  });

  test('닫으면 멈추고 대화를 비운다', () async {
    await openAndSend('넣어');
    await cubit.dismiss();
    verify(() => session.stop()).called(1);
    verify(() => session.reset(temporary: true)).called(1);
    expect(cubit.state, const AiModeState());
  });

  test('답 중에는 더 보내지 않는다 · 준비 전에는 보내지 않는다', () async {
    cubit.send('먼저');
    expect(asked, isEmpty);
    await openAndSend('하나');
    cubit.send('둘');
    expect(asked, hasLength(1));
  });

  group('＋ 에서 AI 먼저', () {
    test('키가 없으면 열지 않고 false', () async {
      settings.key = null;
      expect(await cubit.openFor(AiModeEntry.event, () async {}), isFalse);
      expect(cubit.state.open, isFalse);
    });

    test('열면 기능 안내 · 첫 질문에 ＋ 줄 · [직접 쓰기]는 닫고 작성 화면', () async {
      var wrote = 0;
      expect(
        await cubit.openFor(AiModeEntry.event, () async => wrote++),
        isTrue,
      );
      expect(cubit.state.open, isTrue);
      expect(cubit.state.entry, AiModeEntry.event);

      cubit.send('내일 3시 치과', screen: '도구 › 일정');
      expect(asked.single, '[지금 화면: 도구 › 일정 · 새 일정 ＋ 로 열었다]\n내일 3시 치과');

      await cubit.writeDirectly();
      expect(wrote, 1);
      expect(cubit.state.open, isFalse);
      expect(cubit.state.entry, isNull);
    });
  });

  test('저장 · 되돌리기마다 바뀐 기능을 알린다', () async {
    final areas = <AiActionArea>[];
    cubit.changes.listen(areas.add);
    await openAndSend('7시 알람');
    events.add(
      ChatEvent.actionDone(
        callId: 'a1',
        receipt: AiActionReceipt(
          area: AiActionArea.alarm,
          verb: AiActionVerb.created,
          title: '',
          undo: () async => true,
        ),
      ),
    );
    await pumpEventQueue();
    await cubit.undo('a1');
    await pumpEventQueue();
    expect(areas, [AiActionArea.alarm, AiActionArea.alarm]);
  });

  test('일기가 잠겨 있으면 [내 기록 참고]와 상관없이 기록 도구를 싣지 않는다', () async {
    final access = AiDiaryAccess();
    final locked = AiModeCubit(session, settings, choice, diaryAccess: access);
    addTearDown(locked.close);
    await locked.open();

    locked.send('어제 일기 찾아 줘');
    verify(() => session.useRecords = false).called(1);

    await locked.dismiss();
    access.unlocked = true;
    events = StreamController<ChatEvent>();
    await locked.open();
    locked.send('어제 일기 찾아 줘');
    verify(() => session.useRecords = true).called(1);
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/ai_action/speech_input.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/usecase/chat_model_choice.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/presentation/ai_mode/cubit/ai_mode_cubit.dart';
import 'package:walk/presentation/ai_mode/cubit/ai_mode_state.dart';
import 'package:walk/presentation/ai_mode/widget/ai_mode_panel.dart';

import '../../../support/fake_chat_settings.dart';
import '../../schedule/schedule_test_app.dart';

class _Session extends Mock implements ChatSession {}

class _Choice extends Mock implements ChatModelChoice {}

/// 정해 둔 말을 돌려주는 말로 하기.
class _Speech implements SpeechInput {
  bool available = true;
  int starts = 0;
  int stops = 0;
  void Function(String, bool)? onWords;
  void Function()? onEnd;

  @override
  Future<bool> start({
    required void Function(String words, bool done) onWords,
    required void Function() onEnd,
  }) async {
    starts++;
    if (!available) return false;
    this.onWords = onWords;
    this.onEnd = onEnd;
    return true;
  }

  @override
  Future<void> stop() async {
    stops++;
    onEnd?.call();
  }
}

void main() {
  late _Session session;
  late FakeChatSettings settings;
  late StreamController<ChatEvent> events;
  late AiModeCubit cubit;
  late List<String> asked;
  late int settingsOpened;
  var undone = 0;

  setUp(() {
    session = _Session();
    final choice = _Choice();
    when(() => choice.currentModel).thenReturn('claude-x');
    settings = FakeChatSettings('sk-ant-key')
      ..consentedVendor = ChatVendor.anthropic;
    events = StreamController<ChatEvent>();
    asked = [];
    settingsOpened = 0;
    undone = 0;
    when(() => session.ask(any())).thenAnswer((i) {
      asked.add(i.positionalArguments.single as String);
      return events.stream;
    });
    when(() => session.stop()).thenReturn(const ChatStopResult.idle());
    cubit = AiModeCubit(session, settings, choice);
  });

  tearDown(() => cubit.close());

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('ko'),
    double textScale = 1,
  }) async {
    await cubit.open();
    await pumpScheduleApp(
      tester,
      BlocProvider.value(
        value: cubit,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AiModePanel(
            screen: () => '도구 › 일정',
            onOpenSettings: () => settingsOpened++,
          ),
        ),
      ),
      locale: locale,
      textScale: textScale,
    );
  }

  /// 옮긴 일정 카드 · 할 일 지우기 확인 카드가 있는 답.
  Future<void> answerWithCards(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), '팀 회의 3시로 옮기고 끝낸 할 일 지워 줘');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();
    events
      ..add(const ChatEvent.text('팀 회의를 15:00 으로 옮겼어요.'))
      ..add(
        ChatEvent.actionDone(
          callId: 'c1',
          receipt: AiActionReceipt(
            area: AiActionArea.event,
            verb: AiActionVerb.moved,
            title: '팀 회의',
            when: DateTime(2026, 12, 19, 15),
            previousWhen: DateTime(2026, 12, 19, 14),
            undo: () async {
              undone++;
              return true;
            },
          ),
        ),
      )
      ..add(
        const ChatEvent.actionConfirm(
          callId: 'd1',
          preview: AiActionPreview(
            area: AiActionArea.todo,
            verb: AiActionVerb.deleted,
            titles: ['세탁소 맡기기', '택배 반품', '병원 예약', '은행', '서류'],
            count: 6,
          ),
        ),
      );
    await tester.pumpAndSettle();
  }

  testWidgets('키가 없으면 안내 띠 · [연결하기]가 설정을 연다', (tester) async {
    settings.key = null;
    await pump(tester);

    expect(find.text('AI 모드를 쓰려면 Claude · GPT 키를 연결하세요'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('연결하기'));
    expect(settingsOpened, 1);
  });

  testWidgets('동의 전에는 안내와 [켜기]', (tester) async {
    settings.consentedVendor = null;
    await pump(tester);

    expect(find.textContaining('되돌릴 수 있어요'), findsOneWidget);
    await tester.tap(find.text('켜기'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('보내면 화면 한 줄을 붙여 묻고, 결과 카드 · 확인 카드를 그린다', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '팀 회의 3시로 옮겨 줘');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();
    events
      ..add(const ChatEvent.text('팀 회의를 15:00 으로 옮겼어요.'))
      ..add(
        ChatEvent.actionDone(
          callId: 'c1',
          receipt: AiActionReceipt(
            area: AiActionArea.event,
            verb: AiActionVerb.moved,
            title: '팀 회의',
            when: DateTime(2026, 12, 19, 15),
            previousWhen: DateTime(2026, 12, 19, 14),
            undo: () async {
              undone++;
              return true;
            },
          ),
        ),
      );
    await tester.pumpAndSettle();

    expect(asked.single, '[지금 화면: 도구 › 일정]\n팀 회의 3시로 옮겨 줘');
    expect(find.text('팀 회의 3시로 옮겨 줘'), findsOneWidget);
    expect(find.text('팀 회의를 15:00 으로 옮겼어요.'), findsOneWidget);
    expect(find.text('일정 옮김'), findsOneWidget);
    expect(find.textContaining('14:00 → 15:00'), findsOneWidget);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('되돌림'), findsOneWidget);

    events.add(
      const ChatEvent.actionConfirm(
        callId: 'd1',
        preview: AiActionPreview(
          area: AiActionArea.todo,
          verb: AiActionVerb.deleted,
          titles: ['세탁소 맡기기', '택배 반품'],
          count: 3,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('할 일 3개 지우기'), findsOneWidget);
    expect(find.text('· 그 밖 1개'), findsOneWidget);

    await tester.tap(find.text('지우기'));
    await tester.pump();
    verify(() => session.decide('d1', true)).called(1);
  });

  testWidgets('키보드 엔터는 줄바꿈 — 보내지 않고, 여러 줄을 그대로 보낸다', (tester) async {
    await pump(tester);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.textInputAction, TextInputAction.newline);
    expect(field.keyboardType, TextInputType.multiline);

    await tester.enterText(find.byType(TextField), '하나\n둘');
    await tester.testTextInput.receiveAction(TextInputAction.newline);
    await tester.pump();
    expect(asked, isEmpty);

    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();
    expect(asked.single, endsWith('\n하나\n둘'));
  });

  testWidgets('글은 2000자까지 — 넘으면 자르고, 글자 수는 가까워질 때만 보인다', (tester) async {
    const max = AiModeCubit.maxQuestionLength;
    await pump(tester);
    String text() =>
        tester.widget<TextField>(find.byType(TextField)).controller!.text;

    await tester.enterText(find.byType(TextField), '가' * 100);
    await tester.pump();
    expect(find.text('100/$max'), findsNothing);

    await tester.enterText(find.byType(TextField), '가' * (max + 50));
    await tester.pump();
    expect(text().length, max);
    expect(find.text('$max/$max'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('답하는 중에는 멈추기 버튼', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '하나');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();

    expect(find.text('하는 중…'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.stop));
    await tester.pump();
    verify(() => session.stop()).called(1);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
  });

  testWidgets('닫기는 대화를 비운다', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('AI 모드 닫기'));
    await tester.pump();
    expect(cubit.state.open, isFalse);
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배 · ${locale.languageCode} 에서 넘치지 않는다', (
      tester,
    ) async {
      await pump(tester, locale: locale, textScale: 1.3);
      await answerWithCards(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('＋ 로 열면 기능 예시와 [직접 쓰기]', (tester) async {
    var wrote = 0;
    await cubit.openFor(AiModeEntry.alarm, () async => wrote++);
    await pumpScheduleApp(
      tester,
      BlocProvider.value(
        value: cubit,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AiModePanel(screen: () => '도구 › 알람', onOpenSettings: () {}),
        ),
      ),
    );

    expect(find.textContaining('평일 7시 기상'), findsOneWidget);
    await tester.tap(find.text('직접 쓰기'));
    await tester.pumpAndSettle();
    expect(wrote, 1);
    expect(cubit.state.open, isFalse);
  });

  group('말로 하기', () {
    late _Speech speech;

    Future<void> pumpWithSpeech(WidgetTester tester) async {
      await cubit.open();
      await pumpScheduleApp(
        tester,
        BlocProvider.value(
          value: cubit,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: AiModePanel(
              screen: () => '도구 › 일정',
              onOpenSettings: () {},
              speech: speech,
            ),
          ),
        ),
      );
    }

    setUp(() => speech = _Speech());

    testWidgets('칸이 비면 마이크 — 들은 말이 칸에 적히고, 보내기는 사람이', (tester) async {
      await pumpWithSpeech(tester);
      expect(find.byTooltip('말로 하기'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward), findsNothing);

      await tester.tap(find.byTooltip('말로 하기'));
      await tester.pump();
      expect(speech.starts, 1);
      expect(find.textContaining('듣는 중'), findsOneWidget);

      speech.onWords!('내일 세 시 치과', false);
      await tester.pump();
      speech.onWords!('내일 세 시 치과 넣어 줘', true);
      speech.onEnd!();
      await tester.pump();

      expect(find.text('내일 세 시 치과 넣어 줘'), findsOneWidget);
      expect(find.textContaining('듣는 중'), findsNothing);
      expect(asked, isEmpty);
      await tester.tap(find.byIcon(Icons.arrow_upward));
      await tester.pump();
      expect(asked.single, endsWith('내일 세 시 치과 넣어 줘'));
    });

    testWidgets('들은 말도 상한에서 자른다', (tester) async {
      await pumpWithSpeech(tester);
      await tester.tap(find.byIcon(Icons.mic_none_outlined));
      await tester.pump();
      speech.onWords!('가' * (AiModeCubit.maxQuestionLength + 1), true);
      speech.onEnd!();
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text.length,
        AiModeCubit.maxQuestionLength,
      );
    });

    testWidgets('듣는 중에 마이크를 다시 누르면 멈춘다', (tester) async {
      await pumpWithSpeech(tester);
      await tester.tap(find.byTooltip('말로 하기'));
      await tester.pump();
      await tester.tap(find.byTooltip('듣기 멈추기'));
      await tester.pump();
      expect(speech.stops, 1);
      expect(find.byTooltip('말로 하기'), findsOneWidget);
    });

    testWidgets('시작하지 못하면 안내 한 줄', (tester) async {
      speech.available = false;
      await pumpWithSpeech(tester);
      await tester.tap(find.byTooltip('말로 하기'));
      await tester.pumpAndSettle();
      expect(find.textContaining('음성 인식을 쓸 수 없어요'), findsOneWidget);
    });

    testWidgets('글을 적으면 마이크 대신 보내기', (tester) async {
      await pumpWithSpeech(tester);
      await tester.enterText(find.byType(TextField), '하나');
      await tester.pump();
      expect(find.byTooltip('말로 하기'), findsNothing);
      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
    });
  });
}

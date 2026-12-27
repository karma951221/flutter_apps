import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/chat/attachment/chat_attachment.dart';
import 'package:walk/presentation/chat/widget/attachment_chip.dart';
import 'package:walk/presentation/chat/widget/chat_input.dart';
import 'package:walk/presentation/common/speech_typing.dart';

import '../../../support/fake_speech_input.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('ko'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );

  testWidgets('busy 가 아니면 전송 버튼, 누르면 onSend', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(
      host(ChatInput(busy: false, onSend: sent.add, onStop: () {})),
    );

    expect(find.byIcon(Icons.stop), findsNothing);
    await tester.enterText(find.byType(TextField), '  어제 뭐 했어? ');
    await tester.pump();
    await tester.tap(find.byTooltip('보내기'));
    await tester.pump();

    expect(sent, ['어제 뭐 했어?']);
    expect(find.text('어제 뭐 했어?'), findsNothing);
  });

  testWidgets("busy 면 멈춤 버튼(툴팁 '답 멈추기'), 누르면 onStop", (tester) async {
    var stopped = 0;
    await tester.pumpWidget(
      host(ChatInput(busy: true, onSend: (_) {}, onStop: () => stopped++)),
    );

    expect(find.byIcon(Icons.arrow_upward), findsNothing);
    expect(find.byIcon(Icons.stop), findsOneWidget);
    await tester.tap(find.byTooltip('답 멈추기'));

    expect(stopped, 1);
  });

  testWidgets('busy 여도 글자 칸은 입력할 수 있다', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(
      host(ChatInput(busy: true, onSend: sent.add, onStop: () {})),
    );

    await tester.enterText(find.byType(TextField), '다음 질문');
    await tester.pump();

    expect(find.text('다음 질문'), findsOneWidget);
    expect(sent, isEmpty);
  });

  testWidgets('preparing 이면 전송 · ✕ 가 꺼지고 글은 남는다', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(
      host(
        ChatInput(
          busy: false,
          preparing: true,
          onSend: sent.add,
          onStop: () {},
          attachments: const [
            ChatAttachmentRef(name: 'a.pdf', kind: AttachmentKind.pdf),
          ],
          onRemoveAttachment: (_) {},
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '하나 더');
    final send = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.arrow_upward),
        matching: find.byType(IconButton),
      ),
    );
    expect(send.onPressed, isNull);

    expect(sent, isEmpty);
    expect(find.text('하나 더'), findsOneWidget);
    expect(find.byTooltip('첨부 빼기'), findsNothing);
  });

  group('여러 줄', () {
    String lines(int n) => [for (var i = 1; i <= n; i++) '$i줄'].join('\n');

    double fieldHeight(WidgetTester tester) =>
        tester.getSize(find.byType(TextField)).height;

    testWidgets('키보드 동작 키는 줄바꿈이다(보내기는 화면의 버튼으로만)', (tester) async {
      await tester.pumpWidget(
        host(ChatInput(busy: false, onSend: (_) {}, onStop: () {})),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textInputAction, TextInputAction.newline);
      expect(field.keyboardType, TextInputType.multiline);
      expect(field.onSubmitted, isNull);
    });

    testWidgets('줄바꿈이 든 글을 그대로 보낸다', (tester) async {
      final sent = <String>[];
      await tester.pumpWidget(
        host(ChatInput(busy: false, onSend: sent.add, onStop: () {})),
      );

      await tester.enterText(find.byType(TextField), '첫 줄\n둘째 줄\n');
      await tester.pump();
      await tester.tap(find.byTooltip('보내기'));

      expect(sent, ['첫 줄\n둘째 줄']);
    });

    testWidgets('5줄까지 커지고 그 뒤로는 입력칸 안에서 스크롤된다', (tester) async {
      await tester.pumpWidget(
        host(ChatInput(busy: false, onSend: (_) {}, onStop: () {})),
      );
      final one = fieldHeight(tester);

      Future<double> heightWith(int n) async {
        await tester.enterText(find.byType(TextField), lines(n));
        await tester.pump();
        return fieldHeight(tester);
      }

      final four = await heightWith(4);
      final five = await heightWith(5);
      final eight = await heightWith(8);

      expect(four, greaterThan(one));
      expect(five, greaterThan(four));
      expect(eight, five);
    });

    testWidgets('버튼은 입력칸 아래 줄 — 왼쪽 첨부, 오른쪽 마이크 · 보내기', (tester) async {
      await tester.pumpWidget(
        host(
          ChatInput(
            busy: false,
            onSend: (_) {},
            onStop: () {},
            onAttach: () {},
            speech: FakeSpeechInput(),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), lines(5));
      await tester.pump();

      final field = tester.getRect(find.byType(TextField));
      final attach = tester.getRect(find.byTooltip('파일 첨부'));
      final mic = tester.getRect(find.byTooltip('말로 하기'));
      final send = tester.getRect(find.byTooltip('보내기'));
      for (final button in [attach, mic, send]) {
        expect(button.top, greaterThanOrEqualTo(field.bottom));
        expect(button.center.dy, attach.center.dy);
      }
      expect(attach.right, lessThan(mic.left));
      expect(mic.right, lessThanOrEqualTo(send.left));
    });
  });

  group('restoredDraft', () {
    Future<void> restore(
      WidgetTester tester, {
      required VoidCallback onRestored,
      String? typed,
    }) async {
      Widget input(String? draft) => host(
        ChatInput(
          busy: draft == null,
          onSend: (_) {},
          onStop: () {},
          restoredDraft: draft,
          onDraftRestored: onRestored,
        ),
      );
      await tester.pumpWidget(input(null));
      if (typed != null) await tester.enterText(find.byType(TextField), typed);
      await tester.pumpWidget(input('어제 뭐 했어?'));
      await tester.pump();
    }

    testWidgets('restoredDraft 가 오면 빈 입력칸을 채우고 커서가 끝, onDraftRestored 를 부른다', (
      tester,
    ) async {
      var restored = 0;
      await restore(tester, onRestored: () => restored++);

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '어제 뭐 했어?');
      expect(
        field.controller!.selection,
        const TextSelection.collapsed(offset: '어제 뭐 했어?'.length),
      );
      expect(restored, 1);
      // 키보드는 열지 않는다.
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('입력칸에 글이 있으면 덮어쓰지 않는다', (tester) async {
      var restored = 0;
      await restore(tester, onRestored: () => restored++, typed: '쓰던 글');

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '쓰던 글');
      expect(restored, 1);
    });
  });

  testWidgets('enabled 가 false 면 입력칸과 전송 버튼이 꺼진다', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(
      host(
        ChatInput(busy: false, enabled: false, onSend: sent.add, onStop: () {}),
      ),
    );

    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    final send = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.arrow_upward),
    );
    expect(send.onPressed, isNull);
  });

  group('첨부', () {
    const pending = [
      ChatAttachmentRef(name: 'a.pdf', kind: AttachmentKind.pdf),
      ChatAttachmentRef(name: 'b.jpg', kind: AttachmentKind.image),
    ];

    testWidgets('첨부 2개면 칩 2개, ✕ 를 누르면 그 index 로 onRemoveAttachment', (
      tester,
    ) async {
      final removed = <int>[];
      await tester.pumpWidget(
        host(
          ChatInput(
            busy: false,
            onSend: (_) {},
            onStop: () {},
            attachments: pending,
            onRemoveAttachment: removed.add,
          ),
        ),
      );

      expect(find.byType(AttachmentChip), findsNWidgets(2));
      expect(find.text('a.pdf'), findsOneWidget);
      expect(find.text('b.jpg'), findsOneWidget);
      await tester.tap(find.byTooltip('첨부 빼기').first);

      expect(removed, [0]);
    });

    testWidgets('글이 비어도 첨부가 있으면 보낸다', (tester) async {
      final sent = <String>[];
      await tester.pumpWidget(
        host(
          ChatInput(
            busy: false,
            onSend: sent.add,
            onStop: () {},
            attachments: pending,
            onRemoveAttachment: (_) {},
          ),
        ),
      );

      await tester.tap(find.byTooltip('보내기'));

      expect(sent, ['']);
    });

    testWidgets('글도 첨부도 없으면 보내지 않는다', (tester) async {
      final sent = <String>[];
      await tester.pumpWidget(
        host(ChatInput(busy: false, onSend: sent.add, onStop: () {})),
      );

      await tester.tap(find.byTooltip('보내기'));

      expect(sent, isEmpty);
    });

    testWidgets('📎 를 누르면 onAttach', (tester) async {
      var attached = 0;
      await tester.pumpWidget(
        host(
          ChatInput(
            busy: false,
            onSend: (_) {},
            onStop: () {},
            onAttach: () => attached++,
          ),
        ),
      );

      await tester.tap(find.byTooltip('파일 첨부'));

      expect(attached, 1);
    });

    testWidgets('canAttach 가 false 면 📎 가 꺼지고 툴팁이 이유', (tester) async {
      var attached = 0;
      await tester.pumpWidget(
        host(
          ChatInput(
            busy: false,
            onSend: (_) {},
            onStop: () {},
            onAttach: () => attached++,
            canAttach: false,
            attachBlockedReason: '한 번에 3개까지 첨부할 수 있어요',
          ),
        ),
      );

      final button = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.add),
      );
      expect(button.onPressed, isNull);
      expect(button.tooltip, '한 번에 3개까지 첨부할 수 있어요');
      expect(attached, 0);
    });
  });

  group('말로 하기', () {
    late FakeSpeechInput speech;
    late List<String> sent;
    late Completer<String?> restored;
    late List<String> heard;

    setUp(() {
      speech = FakeSpeechInput();
      sent = [];
      heard = [];
    });

    Future<void> pump(WidgetTester tester, {bool busy = false}) {
      // 테스트 시계 안에서 만들어야 pump 로 흐른다.
      restored = Completer();
      return tester.pumpWidget(
        host(
          ChatInput(
            busy: busy,
            onSend: sent.add,
            onStop: () {},
            speech: speech,
            restoreSpeech: (text) {
              heard.add(text);
              return restored.future;
            },
          ),
        ),
      );
    }

    String text(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField)).controller!.text;

    /// 말하고, 늦게 오는 글까지 기다린다 — 바로잡기가 시작된다.
    Future<void> say(WidgetTester tester, String words) async {
      await tester.tap(find.byTooltip('말로 하기'));
      await tester.pump();
      expect(find.textContaining('듣는 중'), findsOneWidget);
      speech.onWords!(words, true);
      speech.onEnd!();
      await tester.pump(SpeechTyping.settle);
      await tester.pump();
    }

    testWidgets('다 들으면 바로잡은 글로 바꾸고, 보내기는 사람이', (tester) async {
      await pump(tester);
      await say(tester, '내일 새시 치가');
      expect(heard, ['내일 새시 치가']);
      expect(find.text('말로 한 글을 다듬는 중…'), findsOneWidget);

      restored.complete('내일 3시 치과');
      await tester.pump();
      await tester.pump();
      expect(text(tester), '내일 3시 치과');
      expect(find.textContaining('보고 보내세요'), findsOneWidget);
      expect(sent, isEmpty);

      await tester.tap(find.byTooltip('보내기'));
      await tester.pump();
      expect(sent, ['내일 3시 치과']);
      expect(find.textContaining('보고 보내세요'), findsNothing);
    });

    testWidgets('[원래대로]는 들은 그대로, 직접 고치면 안내가 걷힌다', (tester) async {
      await pump(tester);
      await say(tester, '내일 새시 치가');
      restored.complete('내일 3시 치과');
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('원래대로'));
      await tester.pump();
      expect(text(tester), '내일 새시 치가');
      expect(find.text('원래대로'), findsNothing);
    });

    testWidgets('바로잡는 사이 사람이 고치거나 보내면 결과를 버린다', (tester) async {
      await pump(tester);
      await say(tester, '내일 새시 치가');
      await tester.enterText(find.byType(TextField), '모레 치과');
      await tester.pump();
      expect(find.text('말로 한 글을 다듬는 중…'), findsNothing);
      restored.complete('내일 3시 치과');
      await tester.pump();
      await tester.pump();
      expect(text(tester), '모레 치과');

      restored = Completer();
      await say(tester, '네시');
      await tester.tap(find.byTooltip('보내기'));
      await tester.pump();
      restored.complete('4시');
      await tester.pump();
      await tester.pump();
      expect(sent, ['모레 치과 네시']);
      expect(text(tester), isEmpty);
    });

    testWidgets('글이 있어도 마이크가 있고, 이어 말한 만큼만 바로잡는다', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), '내일');
      await tester.pump();
      await say(tester, '새시 치가');
      expect(heard, ['새시 치가']);
      restored.complete('3시 치과');
      await tester.pump();
      await tester.pump();
      expect(text(tester), '내일 3시 치과');
    });

    testWidgets('바로잡지 못하면 들은 그대로 둔다', (tester) async {
      await pump(tester);
      await say(tester, '내일 새시 치가');
      restored.complete(null);
      await tester.pump();
      await tester.pump();
      expect(text(tester), '내일 새시 치가');
      expect(find.text('말로 한 글을 다듬는 중…'), findsNothing);
    });

    testWidgets('다시 누르면 멈추고, 시작하지 못하면 알린다', (tester) async {
      await pump(tester);
      await tester.tap(find.byTooltip('말로 하기'));
      await tester.pump();
      await tester.tap(find.byTooltip('듣기 멈추기'));
      await tester.pump(SpeechTyping.settle);
      expect(speech.stops, 1);
      // 들은 것이 없으면 부르지 않는다.
      expect(heard, isEmpty);

      speech.available = false;
      await tester.tap(find.byTooltip('말로 하기'));
      await tester.pumpAndSettle();
      expect(find.textContaining('음성 인식을 쓸 수 없어요'), findsOneWidget);
    });

    testWidgets('듣는 중에 화면이 닫히면 듣기를 멈춘다', (tester) async {
      await pump(tester, busy: true);
      await tester.tap(find.byTooltip('말로 하기'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      expect(speech.stops, 1);
      expect(tester.takeException(), isNull);
    });
  });
}

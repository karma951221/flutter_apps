import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/presentation/ai_fill/ai_fill_bar.dart';

import '../../support/ai_fill_fakes.dart';
import '../../support/diary_fixtures.dart' show MutableClock;
import '../../support/fake_chat_settings.dart';
import '../schedule/schedule_test_app.dart';

void main() {
  late FakeChatSettings settings;
  late FakeAiFillSettings fill;
  late List<NoteDraft> filled;
  late List<String> fallbacks;

  setUp(() {
    settings = FakeChatSettings('sk-ant-test-key')
      ..consentedVendor = ChatVendor.anthropic;
    fill = FakeAiFillSettings();
    filled = [];
    fallbacks = [];
  });

  AiFiller fillerOf(ScriptedFillModel model) => fakeAiFiller(
    model: model,
    settings: settings,
    fill: fill,
    clock: MutableClock(DateTime(2026, 12, 6, 9)),
  );

  Future<void> pumpBar(WidgetTester tester, AiFiller filler) => pumpScheduleApp(
    tester,
    AiFillBar<NoteDraft>(
      form: const NoteForm(),
      filler: filler,
      onFilled: filled.add,
      onFallback: fallbacks.add,
    ),
  );

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('ai-fill-input')), text);
    await tester.pump();
    await tester.tap(find.byKey(const Key('ai-fill-send')));
    await tester.pumpAndSettle();
  }

  testWidgets('키가 없으면 그리지 않는다', (tester) async {
    settings.key = null;
    await pumpBar(tester, fillerOf(ScriptedFillModel(NoteForm.toolName, {})));
    expect(find.byKey(const Key('ai-fill-input')), findsNothing);
  });

  testWidgets('껐으면 그리지 않는다', (tester) async {
    fill.enabled = false;
    await pumpBar(tester, fillerOf(ScriptedFillModel(NoteForm.toolName, {})));
    expect(find.byKey(const Key('ai-fill-input')), findsNothing);
  });

  testWidgets('채우면 onFilled 로 초안을 넘기고 칸을 비운다', (tester) async {
    final model = ScriptedFillModel(NoteForm.toolName, {'text': '우유 사기'});
    await pumpBar(tester, fillerOf(model));
    await send(tester, '우유 사 둬야 해');
    expect(filled, [const NoteDraft('우유 사기')]);
    expect(fallbacks, isEmpty);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('ai-fill-input')))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('실패하면 오류 없이 적은 글을 onFallback 으로', (tester) async {
    await pumpBar(tester, fillerOf(ScriptedFillModel(NoteForm.toolName, null)));
    await send(tester, '우유 사기');
    expect(filled, isEmpty);
    expect(fallbacks, ['우유 사기']);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('동의가 없으면 한 번 묻고, 켜면 채운다', (tester) async {
    settings.consentedVendor = null;
    final model = ScriptedFillModel(NoteForm.toolName, {'text': '우유'});
    await pumpBar(tester, fillerOf(model));
    await send(tester, '우유');
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('켜기'));
    await tester.pumpAndSettle();
    expect(fill.consentedVendor, ChatVendor.anthropic);
    expect(filled, [const NoteDraft('우유')]);
  });

  testWidgets('동의에서 안 함이면 끄고 숨기며, 보내지 않고 적은 글로', (tester) async {
    settings.consentedVendor = null;
    final model = ScriptedFillModel(NoteForm.toolName, {'text': '우유'});
    await pumpBar(tester, fillerOf(model));
    await send(tester, '우유');
    await tester.tap(find.text('안 함'));
    await tester.pumpAndSettle();
    expect(fill.enabled, isFalse);
    expect(model.requests, isEmpty);
    expect(fallbacks, ['우유']);
    expect(find.byKey(const Key('ai-fill-input')), findsNothing);
  });
}

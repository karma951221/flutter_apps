import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/tool/event_form_tools.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_state.dart';
import 'package:walk/presentation/schedule/page/event_editor_page.dart';

import '../../../support/ai_fill_fakes.dart';
import '../../../support/diary_fixtures.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

/// 일정 작성 화면의 "AI로 채우기" 줄 — 새 일정에만, 채우면 폼이 바뀌고 저장은 사람이 누른다.
void main() {
  late FakeScheduleRepository repo;
  late ScheduleUseCase useCase;
  SavedEvent? result;
  final clock = MutableClock(DateTime(2026, 11, 25, 10));

  setUp(() {
    result = null;
    repo = FakeScheduleRepository();
    useCase = scheduleUseCase(repo, reminders: FakeEventReminderScheduler());
    final prefs = FakeSchedulePreferences();
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<ScheduleUseCase>(useCase)
      ..registerSingleton(EventFormTools(useCase, prefs))
      ..registerFactory(
        () => EventEditorCubit(
          useCase,
          prefs,
          clock,
          SeqIds(),
          fakeAlarmPermissions(),
        ),
      );
  });
  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  void registerFiller(ScriptedFillModel model, {String? key = 'sk-ant-k'}) {
    getIt.registerSingleton<AiFiller>(
      fakeAiFiller(
        model: model,
        settings: FakeChatSettings(key)..consentedVendor = ChatVendor.anthropic,
        fill: FakeAiFillSettings(),
        clock: clock,
      ),
    );
  }

  Future<void> open(WidgetTester tester, {String? eventId}) async {
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AppButton.primary(
          label: '열기',
          onPressed: () async {
            result = await EventEditorPage.open(context, eventId: eventId);
          },
        ),
      ),
      size: const Size(400, 900),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('ai-fill-input')), text);
    await tester.pump();
    await tester.tap(find.byKey(const Key('ai-fill-send')));
    await tester.pumpAndSettle();
  }

  String title(WidgetTester tester) => tester
      .widget<TextField>(find.byKey(const Key('event-title')))
      .controller!
      .text;

  testWidgets('채우면 폼이 그 내용으로 바뀌고, 저장은 사람이 누른다', (tester) async {
    registerFiller(
      ScriptedFillModel(EventFormTools.toolName, {
        'title': '저녁 약속',
        'date': '2026-11-26',
        'start': '19:00',
        'place': '강남',
      }),
    );
    await open(tester);
    await fill(tester, '내일 저녁 7시 강남 저녁');
    expect(title(tester), '저녁 약속');
    expect(result, isNull);
    expect(await repo.events(), isEmpty);

    await tester.tap(find.byKey(const Key('event-save')));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    final saved = (await repo.events()).single.content;
    expect(saved.title, '저녁 약속');
    expect(saved.place, '강남');
    expect(saved.start, DateTime(2026, 11, 26, 19));
  });

  testWidgets('실패하면 오류 없이 적은 글이 제목으로', (tester) async {
    registerFiller(ScriptedFillModel(EventFormTools.toolName, null));
    await open(tester);
    await fill(tester, '치과');
    expect(title(tester), '치과');
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('키가 없으면 줄이 없다', (tester) async {
    registerFiller(ScriptedFillModel(EventFormTools.toolName, {}), key: null);
    await open(tester);
    expect(find.byKey(const Key('ai-fill-input')), findsNothing);
    expect(find.byKey(const Key('event-title')), findsOneWidget);
  });
}

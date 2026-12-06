import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/domain/transit/usecase/transit_point_suggestions.dart';
import 'package:walk/presentation/chat/cubit/chat_state.dart';
import 'package:walk/presentation/chat/widget/chat_bubble_view.dart';
import 'package:walk/presentation/ai_fill/ai_fill_chip.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/page/event_editor_page.dart';
import 'package:walk/presentation/transit/cubit/point_picker_cubit.dart';
import 'package:walk/presentation/transit/cubit/point_picker_state.dart';
import 'package:walk/domain/chat/tool/event_form_tools.dart';

import '../../support/diary_fixtures.dart';
import '../../support/schedule_fakes.dart';
import '../schedule/schedule_test_app.dart';

class _MockPicker extends MockCubit<PointPickerState>
    implements PointPickerCubit {}

class _MockSuggestions extends Mock implements TransitPointSuggestions {}

void main() {
  late FakeScheduleRepository repo;
  final clock = MutableClock(DateTime(2026, 11, 29, 10));

  final dinner = ChatFormFill(
    callId: 'f1',
    draft: EventFillDraft(
      EventContent(
        categoryId: 'work',
        title: '저녁 약속',
        note: '예약함',
        place: '강남',
        allDay: false,
        start: DateTime(2026, 12, 1, 19),
        end: DateTime(2026, 12, 1, 20),
        reminders: const [10],
      ),
    ),
  );

  setUp(() async {
    repo = FakeScheduleRepository();
    await repo.saveCategory(eventCategory('work', name: '업무'));
    final picker = _MockPicker();
    when(() => picker.state).thenReturn(const PointPickerState());
    when(picker.load).thenAnswer((_) async {});
    final useCase = scheduleUseCase(
      repo,
      reminders: FakeEventReminderScheduler(),
    );
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<ScheduleUseCase>(useCase)
      ..registerFactory(
        () => EventEditorCubit(
          useCase,
          FakeSchedulePreferences(),
          clock,
          SeqIds(),
          fakeAlarmPermissions(),
        ),
      )
      ..registerFactory<PointPickerCubit>(() => picker)
      ..registerSingleton<TransitPointSuggestions>(_MockSuggestions());
  });

  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  Future<List<String>> pumpBubble(
    WidgetTester tester,
    ChatFormFill form,
  ) async {
    final saved = <String>[];
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => ChatBubbleView(
          bubble: ChatBubble(
            role: ChatRole.assistant,
            text: '작성 화면을 채웠어요.',
            forms: [form],
          ),
          onOpenCited: (_, _) {},
          onOpenForm: (f) =>
              unawaited(openChatFormFill(context, f, onSaved: saved.add)),
        ),
      ),
      size: const Size(400, 900),
    );
    return saved;
  }

  String fieldText(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

  testWidgets('칩 라벨은 제목 · 날짜 시각', (tester) async {
    await pumpBubble(tester, dinner);

    expect(
      find.text('일정 작성 열기 — 저녁 약속 · 12월 1일 (화) 19:00–20:00'),
      findsOneWidget,
    );
  });

  testWidgets('칩을 누르면 작성 화면이 채운 값으로 열린다', (tester) async {
    await pumpBubble(tester, dinner);

    await tester.tap(find.byType(AiFillChip));
    await tester.pumpAndSettle();

    expect(find.byType(EventEditorPage), findsOneWidget);
    expect(fieldText(tester, 'event-title'), '저녁 약속');
    expect(fieldText(tester, 'event-place'), '강남');
    expect(fieldText(tester, 'event-note'), '예약함');
    expect(
      tester.widget<AppButton>(find.byKey(const Key('event-start-date'))).label,
      '12월 1일 (화)',
    );
    expect(
      tester.widget<AppButton>(find.byKey(const Key('event-start-time'))).label,
      '19:00',
    );
    expect(
      tester.widget<AppButton>(find.byKey(const Key('event-end-time'))).label,
      '20:00',
    );
    expect(find.text('업무'), findsOneWidget);
    // 저장은 사람이 누른다 — 열기만 해서는 아무것도 쓰지 않는다.
    expect(await repo.events(), isEmpty);
  });

  testWidgets('저장하면 일정이 쓰이고 성공 스낵바 · onSaved', (tester) async {
    final saved = await pumpBubble(tester, dinner);

    await tester.tap(find.byType(AiFillChip));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-save')));
    await tester.pumpAndSettle();

    expect(find.byType(EventEditorPage), findsNothing);
    final events = await repo.events();
    expect(events.single.content.title, '저녁 약속');
    expect(events.single.content.start, DateTime(2026, 12, 1, 19));
    expect(saved, ['f1']);
    expect(find.text('일정에 저장했어요'), findsOneWidget);
  });

  testWidgets('닫으면 저장하지 않고 onSaved 도 없다', (tester) async {
    final saved = await pumpBubble(tester, dinner);

    await tester.tap(find.byType(AiFillChip));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();

    expect(find.byType(EventEditorPage), findsNothing);
    expect(await repo.events(), isEmpty);
    expect(saved, isEmpty);
    expect(find.text('일정에 저장했어요'), findsNothing);
  });

  testWidgets('숨긴 분류에 저장하면 작성 화면의 안내를 덮지 않는다', (tester) async {
    await repo.saveCategory(eventCategory('work', name: '업무', visible: false));
    final saved = await pumpBubble(tester, dinner);

    await tester.tap(find.byType(AiFillChip));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-save')));
    await tester.pumpAndSettle();

    expect(saved, ['f1']);
    expect(find.text('일정에 저장했어요'), findsNothing);
  });

  testWidgets('저장함 칩은 누를 수 없다', (tester) async {
    await pumpBubble(tester, dinner.copyWith(saved: true));

    expect(find.text('저장함 — 저녁 약속 · 12월 1일 (화) 19:00–20:00'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
    await tester.tap(find.byType(AiFillChip));
    await tester.pumpAndSettle();
    expect(find.byType(EventEditorPage), findsNothing);
  });

  testWidgets('종일 · 기본 분류도 그린다', (tester) async {
    await pumpBubble(
      tester,
      ChatFormFill(
        callId: 'f2',
        draft: EventFillDraft(
          EventContent(
            categoryId: kDefaultCategoryId,
            title: '이사',
            note: '',
            place: '',
            allDay: true,
            start: DateTime(2026, 12, 12),
            end: DateTime(2026, 12, 12),
            reminders: const [0],
          ),
        ),
      ),
    );

    expect(
      find.textContaining('일정 작성 열기 — 이사 · 12월 12일 (토) 종일'),
      findsOneWidget,
    );
  });
}

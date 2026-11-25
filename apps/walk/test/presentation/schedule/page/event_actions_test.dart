import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/page/event_actions.dart';
import 'package:walk/presentation/schedule/page/event_editor_page.dart';
import 'package:walk/presentation/schedule/widget/edit_scope_dialog.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  late FakeScheduleRepository repo;
  final content = eventContent(
    title: '팀 회의',
    start: DateTime(2026, 11, 25, 14),
  );

  setUp(() {
    repo = FakeScheduleRepository();
    final useCase = scheduleUseCase(repo);
    final clock = MutableClock(DateTime(2026, 11, 25, 10));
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
      );
  });
  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  /// 행의 동작 시트를 열어 [action] 을 고른다.
  Future<void> act(
    WidgetTester tester,
    String action, {
    bool repeats = false,
  }) async {
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AppButton.primary(
          label: '행',
          onPressed: () => unawaited(
            showEventActions(context, occurrence(content, repeats: repeats)),
          ),
        ),
      ),
    );
    await tester.tap(find.text('행'));
    await tester.pumpAndSettle();
    expect(find.text('팀 회의'), findsOneWidget); // 시트 제목
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  testWidgets('고치기 — 그 일정의 작성 화면', (tester) async {
    repo.stored.add(scheduleEvent(content));
    await act(tester, '고치기');
    expect(find.text('일정 고치기'), findsOneWidget);
    expect(find.text('팀 회의'), findsOneWidget);
  });

  testWidgets('복제 — 같은 내용의 새 일정 화면', (tester) async {
    repo.stored.add(scheduleEvent(content));
    await act(tester, '복제');
    final page = tester.widget<EventEditorPage>(find.byType(EventEditorPage));
    expect(page.eventId, isNull);
    expect(page.initial, content);
  });

  testWidgets('지우기 — 확인 뒤 휴지통, 되돌리기', (tester) async {
    repo.stored.add(scheduleEvent(content));
    await act(tester, '지우기');
    expect(repo.stored.single.deletedAt, isNull);
    await tester.tap(find.widgetWithText(TextButton, '지우기'));
    await tester.pumpAndSettle();
    expect(repo.stored.single.deletedAt, isNotNull);
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(repo.stored.single.deletedAt, isNull);
  });

  group('반복 일정', () {
    // 매일, 11월 20일부터. 누른 회차는 11월 25일.
    final series = scheduleEvent(
      eventContent(title: '팀 회의', start: DateTime(2026, 11, 20, 14)),
      rule: const Recurrence(freq: RecurFreq.daily),
    );

    testWidgets('복제 — 그 회차의 내용으로 반복 없는 새 일정', (tester) async {
      repo.stored.add(series);
      await act(tester, '복제', repeats: true);
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();
      expect(repo.stored, hasLength(2));
      expect(repo.stored.last.content, content);
      expect(repo.stored.last.rule, isNull);
    });

    testWidgets('이 일정만 지우기, 되돌리기', (tester) async {
      repo.stored.add(series);
      await act(tester, '지우기', repeats: true);
      expect(find.text('어디까지 지울까요?'), findsOneWidget);
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      final x = repo.storedExceptions['e']!.single;
      expect((x.cancelled, x.occurrenceDay), (true, DateTime(2026, 11, 25)));
      expect(find.text('일정을 지웠어요'), findsOneWidget);
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(repo.storedExceptions['e'], isEmpty);
    });

    testWidgets('이후 모두 지우기, 되돌리기', (tester) async {
      repo.stored.add(series);
      await act(tester, '지우기', repeats: true);
      await tester.tap(find.text('이후 모두'));
      await tester.pumpAndSettle();
      expect(repo.stored.single.rule!.until, DateTime(2026, 11, 24));
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(repo.stored, [series]);
    });

    testWidgets('모두 — 전체가 간다고 말하고 휴지통, 되돌리기', (tester) async {
      repo.stored.add(series);
      await act(tester, '지우기', repeats: true);
      await tester.tap(find.text('모두'));
      await tester.pumpAndSettle();
      expect(find.textContaining('반복 전체를 휴지통으로'), findsOneWidget);
      expect(repo.stored, [series]);
      await tester.tap(find.widgetWithText(TextButton, '지우기'));
      await tester.pumpAndSettle();
      expect(repo.stored.single.deletedAt, isNotNull);
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(repo.stored, [series]);
    });

    testWidgets('첫 회차에는 이후 모두가 없다', (tester) async {
      repo.stored.add(series.copyWith(content: content));
      await act(tester, '지우기', repeats: true);
      expect(find.text('이 일정만'), findsOneWidget);
      expect(find.text('이후 모두'), findsNothing);
      expect(find.text('모두'), findsOneWidget);
    });

    testWidgets('마지막 남은 회차를 지우면 휴지통으로 갔다고 말한다', (tester) async {
      repo.stored.add(
        series.copyWith(
          content: content,
          rule: const Recurrence(freq: RecurFreq.daily, count: 1),
        ),
      );
      await act(tester, '지우기', repeats: true);
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      expect(find.text('일정을 휴지통으로 옮겼어요'), findsOneWidget);
      expect(repo.stored.single.deletedAt, isNotNull);
    });

    testWidgets('읽을 수 없는 규칙은 묻지 않고 전체', (tester) async {
      repo.stored.add(
        series.copyWith(content: content, rule: null, rawRule: 'FREQ=HOURLY'),
      );
      await act(tester, '지우기', repeats: true);
      expect(find.textContaining('반복 전체를 휴지통으로'), findsOneWidget);
    });

    testWidgets('그사이 지워졌거나 범위가 없어졌으면 알리고 지우지 않는다', (tester) async {
      repo.stored.add(series);
      await act(tester, '지우기', repeats: true);
      repo.stored[0] = series.copyWith(content: content);
      await tester.tap(find.text('이후 모두'));
      await tester.pumpAndSettle();
      expect(find.text('그사이 일정이 바뀌어 지우지 않았어요'), findsOneWidget);
      expect(find.text('되돌리기'), findsNothing);
      expect(repo.stored.single.rule!.until, isNull);
    });

    testWidgets('고르는 사이 휴지통에 갔으면 지워진 일정', (tester) async {
      repo.stored.add(series);
      await act(tester, '지우기', repeats: true);
      await repo.trash('e');
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      expect(find.text('지워진 일정이에요'), findsOneWidget);
      expect(repo.storedExceptions['e'] ?? const [], isEmpty);
    });

    testWidgets('연달아 눌러도 대화상자는 하나', (tester) async {
      repo.stored.add(series);
      final o = occurrence(content, repeats: true);
      await pumpScheduleApp(
        tester,
        Builder(
          builder: (context) => AppButton.primary(
            label: '행',
            onPressed: () => unawaited(deleteEvent(context, o)),
          ),
        ),
      );
      final gate = repo.eventGate = Completer<void>();
      await tester.tap(find.text('행'));
      await tester.pump();
      await tester.tap(find.text('행'));
      await tester.pump();
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(EditScopeDialog), findsOneWidget);
      // 닫으면 다시 열 수 있다.
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(find.byType(EditScopeDialog), findsNothing);
      await tester.tap(find.text('행'));
      await tester.pumpAndSettle();
      expect(find.byType(EditScopeDialog), findsOneWidget);
    });

    testWidgets('쓰지 못하면 알린다', (tester) async {
      repo.stored.add(series);
      await act(tester, '지우기', repeats: true);
      repo.writeFailure = Exception('disk');
      await tester.tap(find.text('이 일정만'));
      await tester.pumpAndSettle();
      expect(find.textContaining('일정을 지우지 못했어요'), findsOneWidget);
      expect(find.text('되돌리기'), findsNothing);
    });
  });
}

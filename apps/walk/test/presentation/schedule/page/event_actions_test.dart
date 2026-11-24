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

  testWidgets('반복 일정은 전체가 간다고 말한다', (tester) async {
    repo.stored.add(
      scheduleEvent(content, rule: const Recurrence(freq: RecurFreq.daily)),
    );
    await act(tester, '지우기', repeats: true);
    expect(find.textContaining('반복 전체를 휴지통으로'), findsOneWidget);
  });
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_state.dart';
import 'package:walk/presentation/schedule/widget/recurrence_field.dart';

import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  final wed = eventContent(start: DateTime(2026, 11, 25, 14));
  const weekly = Recurrence(
    freq: RecurFreq.weekly,
    weekdays: {DateTime.wednesday},
  );
  final picks = <Recurrence?>[];

  EventEditorState state(
    ScheduleEvent? series, {
    EventContent? draft,
    bool overridden = false,
    int weekStart = DateTime.sunday,
  }) => EventEditorState(
    status: EventEditorStatus.ready,
    isNew: series == null,
    opened: wed,
    draft: draft ?? wed,
    series: series,
    openedRule: series?.rule,
    occurrenceDay: dayOf(wed.start),
    overridden: overridden,
    weekStart: weekStart,
  );

  Future<void> pump(WidgetTester tester, EventEditorState state) =>
      pumpScheduleApp(
        tester,
        SingleChildScrollView(
          child: RecurrenceField(
            state: state,
            now: DateTime(2026, 11, 25, 10),
            onChanged: picks.add,
          ),
        ),
        size: const Size(400, 900),
      );

  setUp(picks.clear);

  testWidgets('고른 규칙을 알린다 — 닫으면 알리지 않는다', (tester) async {
    await pump(tester, state(null));
    expect(find.text('안 함'), findsOneWidget);
    await tester.tap(find.text('반복'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(picks, isEmpty);

    await tester.tap(find.text('반복'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('매주 수'));
    await tester.pumpAndSettle();
    expect(picks, [weekly]);
  });

  testWidgets('요일은 설정의 주 순서', (tester) async {
    final rule = weekly.copyWith(
      weekdays: {DateTime.sunday, DateTime.wednesday},
      weekStart: DateTime.thursday,
    );
    await pump(tester, state(scheduleEvent(wed, rule: rule)));
    expect(find.text('매주 일, 수'), findsOneWidget);
    await pump(
      tester,
      state(scheduleEvent(wed, rule: rule), weekStart: DateTime.monday),
    );
    expect(find.text('매주 수, 일'), findsOneWidget);
  });

  testWidgets('날짜만 옮기면 저장될 규칙을 보인다', (tester) async {
    await pump(
      tester,
      state(
        scheduleEvent(shiftDays(wed, -7), rule: weekly),
        draft: shiftDays(wed, 1),
      ),
    );
    expect(find.text('매주 목'), findsOneWidget);
    expect(find.textContaining('이 일정만 고치면'), findsOneWidget);
  });

  testWidgets('따로 고친 회차 — 시리즈의 규칙을 보이고 눌러도 열리지 않는다', (tester) async {
    await pump(
      tester,
      state(
        scheduleEvent(
          shiftDays(wed, -7),
          rule: const Recurrence(freq: RecurFreq.weekly),
        ),
        draft: shiftDays(wed, 2),
        overridden: true,
      ),
    );
    expect(find.text('매주 수'), findsOneWidget);
    expect(find.byType(AppFootnote), findsOneWidget);
    await tester.tap(find.text('반복'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(AppSheetScaffold), findsNothing);
  });
}

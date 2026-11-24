import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/presentation/schedule/widget/reminders_field.dart';

import '../schedule_test_app.dart';

void main() {
  late ValueNotifier<List<int>> reminders;

  Future<void> pump(
    WidgetTester tester, {
    List<int> initial = const [],
    bool allDay = false,
    Locale locale = const Locale('ko'),
    bool dark = false,
    double textScale = 1,
  }) async {
    reminders = ValueNotifier(initial);
    addTearDown(reminders.dispose);
    await pumpScheduleApp(
      tester,
      ValueListenableBuilder(
        valueListenable: reminders,
        builder: (_, value, _) => ListView(
          children: [
            RemindersField(
              reminders: value,
              allDay: allDay,
              onAdd: (m) => reminders.value = normalizeReminders([...value, m]),
              onRemove: (m) =>
                  reminders.value = [...value.where((x) => x != m)],
            ),
          ],
        ),
      ),
      locale: locale,
      dark: dark,
      textScale: textScale,
    );
  }

  Finder key(String k) => find.byKey(Key(k));
  AppListTile addTile(WidgetTester tester) =>
      tester.widget<AppListTile>(key('event-reminder-add'));
  Future<void> openAdd(WidgetTester tester) async {
    await tester.tap(key('event-reminder-add'));
    await tester.pumpAndSettle();
  }

  /// 열린 시트의 행 글자들.
  List<String> options(WidgetTester tester) => [
    for (final t in tester.widgetList<Text>(
      find.descendant(
        of: find.descendant(
          of: find.byType(AppSheetScaffold),
          matching: find.byType(AppListTile),
        ),
        matching: find.byType(Text),
      ),
    ))
      t.data!,
  ];

  Future<void> openCustom(WidgetTester tester) async {
    await openAdd(tester);
    await tester.tap(find.text('직접 입력'));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('추가'));
    await tester.pumpAndSettle();
  }

  testWidgets('시각 있는 일정 — 정각 · 5 · 10 · 30분 · 1시간 · 1일 전 · 직접', (tester) async {
    await pump(tester);
    await openAdd(tester);
    expect(options(tester), [
      '정각',
      '5분 전',
      '10분 전',
      '30분 전',
      '1시간 전',
      '1일 전',
      '직접 입력',
    ]);
    await tester.tap(find.text('30분 전'));
    await tester.pumpAndSettle();
    expect(reminders.value, [30]);
    expect(find.text('30분 전'), findsOneWidget);
  });

  testWidgets('종일 일정 — 당일 · 1일 · 2일 · 1주 전', (tester) async {
    await pump(tester, allDay: true);
    await openAdd(tester);
    expect(options(tester), ['당일', '1일 전', '2일 전', '1주 전']);
    await tester.tap(find.text('1주 전'));
    await tester.pumpAndSettle();
    expect(reminders.value, [7 * 1440]);
  });

  testWidgets('이미 있는 것은 고르기에 없다', (tester) async {
    await pump(tester, initial: [10, 60]);
    await openAdd(tester);
    expect(options(tester), ['정각', '5분 전', '30분 전', '1일 전', '직접 입력']);
  });

  testWidgets('종일에서 고를 것이 다 떨어지면 더하기가 꺼진다', (tester) async {
    await pump(tester, allDay: true, initial: kAllDayReminderPresets);
    expect(addTile(tester).enabled, isFalse);
    expect(addTile(tester).onTap, isNull);
  });

  testWidgets('다섯이면 더하기가 꺼지고 까닭을 알린다 — 빼면 다시 켜진다', (tester) async {
    await pump(tester, initial: [0, 5, 10, 30, 60]);
    expect(addTile(tester).enabled, isFalse);
    expect(addTile(tester).onTap, isNull);
    expect(find.text('5개까지 넣을 수 있어요'), findsOneWidget);

    await tester.tap(find.byTooltip('알림 빼기: 10분 전'));
    await tester.pumpAndSettle();
    expect(reminders.value, [0, 5, 30, 60]);
    expect(addTile(tester).enabled, isTrue);
    expect(find.text('5개까지 넣을 수 있어요'), findsNothing);
  });

  group('직접 입력', () {
    testWidgets('분 · 시간 · 일', (tester) async {
      await pump(tester);
      await openCustom(tester);
      await tester.enterText(key('reminder-amount'), '45');
      await tester.pump();
      await confirm(tester);
      await openCustom(tester);
      await tester.enterText(key('reminder-amount'), '3');
      await tester.tap(find.text('시간'));
      await tester.pump();
      await confirm(tester);
      await openCustom(tester);
      await tester.enterText(key('reminder-amount'), '4');
      await tester.tap(find.text('일'));
      await tester.pump();
      await confirm(tester);
      expect(reminders.value, [45, 180, 4 * 1440]);
    });

    AppButton button(WidgetTester tester) =>
        tester.widget<AppButton>(find.widgetWithText(AppButton, '추가'));

    testWidgets('비었거나 0 이면 더할 수 없다', (tester) async {
      await pump(tester);
      await openCustom(tester);
      expect(button(tester).onPressed, isNull);
      await tester.enterText(key('reminder-amount'), '0');
      await tester.pump();
      expect(button(tester).onPressed, isNull);
      await tester.enterText(key('reminder-amount'), '-5a');
      await tester.pump();
      expect(find.text('5'), findsOneWidget); // 숫자만 남는다
      expect(button(tester).onPressed, isNotNull);
    });

    testWidgets('365일까지 — 넘으면 막고 알린다', (tester) async {
      await pump(tester);
      await openCustom(tester);
      await tester.tap(find.text('일'));
      await tester.enterText(key('reminder-amount'), '366');
      await tester.pump();
      expect(find.text('365일 전까지 넣을 수 있어요'), findsOneWidget);
      expect(button(tester).onPressed, isNull);
      await tester.enterText(key('reminder-amount'), '365');
      await tester.pump();
      await confirm(tester);
      expect(reminders.value, [kMaxReminderMinutes]);
    });

    testWidgets('있는 것과 같으면 막고 알린다', (tester) async {
      await pump(tester, initial: [60]);
      await openCustom(tester);
      await tester.enterText(key('reminder-amount'), '60');
      await tester.pump();
      expect(find.text('이미 있는 알림이에요'), findsOneWidget);
      expect(button(tester).onPressed, isNull);
    });

    testWidgets('정각 알림이 있어도 빈 칸은 겹침이 아니다', (tester) async {
      await pump(tester, initial: [0]);
      await openCustom(tester);
      expect(find.text('이미 있는 알림이에요'), findsNothing);
    });
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    for (final dark in [false, true]) {
      testWidgets('360dp · 글자 1.3배에 넘치지 않는다($locale, dark: $dark)', (
        tester,
      ) async {
        await pump(
          tester,
          initial: [0, 5, 10, 60],
          locale: locale,
          dark: dark,
          textScale: 1.3,
        );
        await openAdd(tester);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.byType(AppListTile).last);
        await tester.tap(find.byType(AppListTile).last);
        await tester.pumpAndSettle();
        tester.view.viewInsets = const FakeViewPadding(bottom: 250);
        addTearDown(tester.view.resetViewInsets);
        await tester.enterText(key('reminder-amount'), '999999');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}

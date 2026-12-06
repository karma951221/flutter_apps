import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission/permission.dart';
import 'package:walk/presentation/alarm/widget/alarm_time_wheel.dart';
import 'package:walk/presentation/schedule/page/schedule_settings_page.dart';

import '../../../support/schedule_fakes.dart';
import '../../settings/settings_harness.dart';
import '../schedule_test_app.dart';

void main() {
  final h = SettingsHarness();
  late FakeSchedulePreferences prefs;
  late SpyScheduleUseCase useCase;

  setUpAll(SettingsHarness.registerFallbacks);
  setUp(() async {
    await h.setUp();
    prefs = h.schedulePrefs;
    useCase = h.schedule;
  });
  tearDown(h.tearDown);

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('ko'),
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 900),
  }) => pumpScheduleApp(
    tester,
    BlocProvider.value(
      value: h.permissions,
      child: const ScheduleSettingsPage(),
    ),
    locale: locale,
    dark: dark,
    textScale: textScale,
    size: size,
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// 뒤로 — 고르지 않고 닫는다.
  Future<void> dismissSheet(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AppSheetScaffold), findsNothing);
  }

  Finder row(String name) => find.byKey(Key('settings-schedule-$name'));
  Finder inRow(String name, String text) =>
      find.descendant(of: row(name), matching: find.text(text));
  bool selected(WidgetTester tester, String name) =>
      tester.widget<AppSelectTile>(row(name)).selected;

  testWidgets('처음 값 — 일요일 · 10분 전 · 당일 · 오전 9시', (tester) async {
    await pump(tester);
    expect(find.text('일정 설정'), findsOneWidget);
    expect(selected(tester, 'week-sunday'), isTrue);
    expect(selected(tester, 'week-monday'), isFalse);
    expect(inRow('timed-reminder', '10분 전'), findsOneWidget);
    expect(inRow('all-day-reminder', '당일'), findsOneWidget);
    expect(inRow('all-day-time', '09:00'), findsOneWidget);
    expect(find.text('일정 달력에만 적용돼요'), findsOneWidget);
    expect(useCase.syncs, 0);
  });

  testWidgets('할 일 AI 정리 — 기본 켬, 행을 누르면 끈다', (tester) async {
    await pump(tester);
    final row = find.byKey(const Key('settings-schedule-todo-ai'));
    await tester.scrollUntilVisible(row, 100);
    expect(find.text('할 일 AI 정리'), findsOneWidget);
    await tap(tester, row);
    expect(prefs.todoAiEnabled, isFalse);
  });

  testWidgets('한 주의 시작을 바꾸면 저장하고 미리 알림을 다시 맞춘다', (tester) async {
    await pump(tester);
    await tap(tester, find.text('월요일'));
    expect(prefs.weekStart, DateTime.monday);
    expect(selected(tester, 'week-monday'), isTrue);
    expect(selected(tester, 'week-sunday'), isFalse);
    expect(useCase.syncs, 1);
  });

  testWidgets('시각 있는 일정의 기본 알림 — 프리셋 · 없음', (tester) async {
    await pump(tester);
    await tap(tester, row('timed-reminder'));
    final sheet = find.byType(AppSheetScaffold);
    for (final label in [
      '없음',
      '정각',
      '5분 전',
      '10분 전',
      '30분 전',
      '1시간 전',
      '1일 전',
    ]) {
      expect(
        find.descendant(of: sheet, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
    await tap(tester, find.text('1시간 전'));
    expect(prefs.defaultTimedReminder, 60);
    expect(inRow('timed-reminder', '1시간 전'), findsOneWidget);

    await tap(tester, row('timed-reminder'));
    await tap(tester, find.text('없음'));
    expect(prefs.defaultTimedReminder, isNull);
    expect(inRow('timed-reminder', '없음'), findsOneWidget);
    expect(useCase.syncs, 2);

    // 고르지 않고 닫으면 그대로.
    await tap(tester, row('timed-reminder'));
    await dismissSheet(tester);
    expect(prefs.defaultTimedReminder, isNull);
    expect(useCase.syncs, 2);
  });

  testWidgets('종일 일정의 기본 알림 — 당일 · 1일 · 2일 · 1주 전 · 없음', (tester) async {
    await pump(tester);
    await tap(tester, row('all-day-reminder'));
    for (final label in ['없음', '1일 전', '2일 전', '1주 전']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tap(tester, find.text('1주 전'));
    expect(prefs.defaultAllDayReminder, 7 * 1440);
    expect(inRow('all-day-reminder', '1주 전'), findsOneWidget);
  });

  testWidgets('프리셋에 없는 값도 고른 것으로 보인다', (tester) async {
    prefs.defaultTimedReminder = 45;
    await pump(tester);
    expect(inRow('timed-reminder', '45분 전'), findsOneWidget);
    await tap(tester, row('timed-reminder'));
    expect(
      tester
          .widgetList<AppSelectTile>(
            find.descendant(
              of: find.byType(AppSheetScaffold),
              matching: find.byType(AppSelectTile),
            ),
          )
          .where((t) => t.selected),
      hasLength(1),
    );
  });

  testWidgets('종일 알림 시각을 휠로 고른다', (tester) async {
    await pump(tester);
    await tap(tester, row('all-day-time'));
    final wheel = tester.widget<AlarmTimeWheel>(find.byType(AlarmTimeWheel));
    expect(wheel.initial, const TimeOfDay(hour: 9, minute: 0));
    wheel.onChanged(const TimeOfDay(hour: 7, minute: 30));
    await tap(
      tester,
      find.descendant(
        of: find.byType(AppSheetScaffold),
        matching: find.byType(AppButton),
      ),
    );
    expect(prefs.allDayReminderMinuteOfDay, 450);
    expect(inRow('all-day-time', '07:30'), findsOneWidget);
    expect(useCase.syncs, 1);
  });

  testWidgets('저장하지 못하면 오류 스낵바, 미리 알림은 맞추지 않는다', (tester) async {
    await pump(tester);
    prefs.writeFailure = Exception('io');
    await tap(tester, find.text('월요일'));
    expect(find.text('설정을 저장하지 못했어요'), findsOneWidget);
    expect(selected(tester, 'week-sunday'), isTrue);
    expect(useCase.syncs, 0);
  });

  testWidgets('미리 알림을 맞추지 못해도 설정은 저장된 것이다', (tester) async {
    useCase.syncFailure = Exception('channel');
    await pump(tester);
    await tap(tester, find.text('월요일'));
    expect(prefs.weekStart, DateTime.monday);
    expect(find.text('설정을 저장하지 못했어요'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('권한', () {
    testWidgets('알람 설정과 같은 상태의 알림 · 정확한 알람 행, 전체 화면은 없다', (tester) async {
      await pump(tester);
      verify(h.notification.check).called(1);
      expect(
        find.descendant(
          of: find.byKey(const Key('settings-permission-notification')),
          matching: find.text('허용됨'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('settings-permission-exact-alarm')),
          matching: find.text('허용 필요 ›'),
        ),
        findsOneWidget,
      );
      expect(find.text('전체 화면 알림'), findsNothing);
      verifyNever(h.notification.requestAgain);
    });

    testWidgets('누르면 알람 설정의 행과 같은 일을 한다', (tester) async {
      when(h.notification.openSettings).thenAnswer((_) async {});
      when(h.exactAlarm.openSettings).thenAnswer((_) async {});
      await pump(tester);
      await tap(
        tester,
        find.byKey(const Key('settings-permission-notification')),
      );
      verify(h.notification.openSettings).called(1);
      await tap(
        tester,
        find.byKey(const Key('settings-permission-exact-alarm')),
      );
      verify(h.exactAlarm.openSettings).called(1);
    });

    testWidgets('시스템 설정에서 허용하고 돌아오면(셸이 다시 읽는다) 따라간다', (tester) async {
      await pump(tester);
      when(
        h.exactAlarm.check,
      ).thenAnswer((_) async => PermissionStatus.granted);
      await h.permissions.check();
      await tester.pumpAndSettle();
      expect(find.text('허용됨'), findsNWidgets(2));
    });
  });

  for (final locale in const ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('360dp · 1.3배에서 넘치지 않는다($locale, dark: $dark)', (
        tester,
      ) async {
        prefs.defaultTimedReminder = 45;
        await pump(
          tester,
          locale: Locale(locale),
          dark: dark,
          textScale: 1.3,
          size: const Size(360, 640),
        );
        expect(tester.takeException(), isNull);
        await tap(tester, row('timed-reminder'));
        expect(tester.takeException(), isNull);
        await dismissSheet(tester);
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('settings-permission-exact-alarm')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}

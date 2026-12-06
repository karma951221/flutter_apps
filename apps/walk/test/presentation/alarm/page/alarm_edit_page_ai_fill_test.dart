import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/domain/alarm/ai_fill/alarm_form_tools.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar_access.dart';
import 'package:walk/domain/alarm/permission/alarm_permissions.dart';
import 'package:walk/domain/alarm/usecase/alarm_use_case.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/presentation/alarm/page/alarm_edit_page.dart';

import '../../../support/ai_fill_fakes.dart';
import '../../../support/fake_chat_settings.dart';

class _MockUseCase extends Mock implements AlarmUseCase {}

class _MockRequester extends Mock implements PermissionRequester {}

class _MockCalendarAccess extends Mock implements HolidayCalendarAccess {}

class _FixedClock extends Clock {
  @override
  DateTime now() => DateTime(2026, 12, 6, 8, 30);
}

/// 새 알람 화면의 "AI로 채우기" 줄 — 새 알람에만, 채우면 폼이 바뀌고(종류까지) 저장은 사람이 누른다.
void main() {
  late _MockUseCase useCase;
  final clock = _FixedClock();

  setUpAll(() => registerFallbackValue(Alarm.draft()));
  setUp(() {
    useCase = _MockUseCase();
    when(
      () => useCase.save(any()),
    ).thenAnswer((i) async => (i.positionalArguments.single as Alarm).copyWith(id: 1));
    when(useCase.pause).thenAnswer((_) async => null);
    final granted = _MockRequester();
    when(granted.ensure).thenAnswer((_) async => PermissionStatus.granted);
    final calendar = _MockCalendarAccess();
    when(calendar.ensureIfReminding).thenAnswer((_) async {});
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<AlarmUseCase>(useCase)
      ..registerSingleton<HolidayCalendarAccess>(calendar)
      ..registerSingleton<AlarmPermissions>(
        AlarmPermissions(notification: granted, exactAlarm: granted, fullScreenIntent: granted),
      )
      ..registerSingleton(const AlarmFormTools());
  });
  tearDown(getIt.reset);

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

  Future<void> open(WidgetTester tester, Alarm initial) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push<Object?>(MaterialPageRoute(builder: (_) => AlarmEditPage(initial: initial))),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('ai-fill-input')), text);
    await tester.pump();
    await tester.tap(find.byKey(const Key('ai-fill-send')));
    await tester.pumpAndSettle();
  }

  String label(WidgetTester tester) =>
      tester.widget<TextField>(find.widgetWithText(TextField, '제목')).controller!.text;

  testWidgets('한 번 알람 화면에서 평일 알람을 채우면 반복 화면이 되고, 저장은 사람이 누른다', (tester) async {
    registerFiller(
      ScriptedFillModel(AlarmFormTools.toolName, {
        'time': '07:00',
        'days': ['mon', 'tue', 'wed', 'thu', 'fri'],
        'label': '출근',
      }),
    );
    await open(tester, Alarm.draft());
    expect(find.text('한 번 알람'), findsOneWidget);

    await fill(tester, '평일 아침 7시 출근');
    expect(find.text('반복 알람'), findsOneWidget);
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(label(tester), '출근');
    verifyNever(() => useCase.save(any()));

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    final saved = verify(() => useCase.save(captureAny())).captured.single as Alarm;
    expect((saved.hour, saved.minute), (7, 0));
    expect(saved.repeat, {Weekday.mon, Weekday.tue, Weekday.wed, Weekday.thu, Weekday.fri});
    expect(saved.label, '출근');
  });

  testWidgets('반복 화면에서 한 번 시각을 채우면 한 번 알람으로 그 시각에 고정', (tester) async {
    registerFiller(ScriptedFillModel(AlarmFormTools.toolName, {'time': '10:00'}));
    await open(tester, Alarm.draft().copyWith(repeat: {Weekday.mon}));
    await fill(tester, '10시에 깨워줘');
    expect(find.text('한 번 알람'), findsOneWidget);

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    final saved = verify(() => useCase.save(captureAny())).captured.single as Alarm;
    expect(saved.repeat, isEmpty);
    expect(saved.oneShotAt, DateTime(2026, 12, 6, 10));
  });

  testWidgets('실패하면 오류 없이 적은 글이 제목으로', (tester) async {
    registerFiller(ScriptedFillModel(AlarmFormTools.toolName, null));
    await open(tester, Alarm.draft());
    await fill(tester, '약 먹기');
    expect(label(tester), '약 먹기');
    expect(find.text('한 번 알람'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('키가 없으면 줄이 없다', (tester) async {
    registerFiller(ScriptedFillModel(AlarmFormTools.toolName, {}), key: null);
    await open(tester, Alarm.draft());
    expect(find.byKey(const Key('ai-fill-input')), findsNothing);
    expect(find.text('한 번 알람'), findsOneWidget);
  });

  testWidgets('저장된 알람을 고칠 때는 줄이 없다', (tester) async {
    registerFiller(ScriptedFillModel(AlarmFormTools.toolName, {'time': '07:00'}));
    await open(tester, Alarm.draft().copyWith(id: 3, repeat: {Weekday.mon}));
    expect(find.byKey(const Key('ai-fill-input')), findsNothing);
  });
}

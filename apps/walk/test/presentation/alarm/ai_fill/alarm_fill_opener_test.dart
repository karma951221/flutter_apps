import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/alarm/ai_fill/alarm_form_tools.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar_access.dart';
import 'package:walk/domain/alarm/permission/alarm_permissions.dart';
import 'package:walk/domain/alarm/usecase/alarm_use_case.dart';
import 'package:walk/presentation/ai_fill/ai_fill_openers.dart';
import 'package:walk/presentation/alarm/ai_fill/alarm_fill_opener.dart';

class _MockUseCase extends Mock implements AlarmUseCase {}

class _MockRequester extends Mock implements PermissionRequester {}

class _MockCalendarAccess extends Mock implements HolidayCalendarAccess {}

class _FixedClock extends Clock {
  @override
  DateTime now() => DateTime(2026, 12, 6, 8, 30);
}

void main() {
  const opener = AlarmFillOpener();
  late _MockUseCase useCase;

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
      ..registerSingleton<Clock>(_FixedClock())
      ..registerSingleton<AlarmUseCase>(useCase)
      ..registerSingleton<HolidayCalendarAccess>(calendar)
      ..registerSingleton<AlarmPermissions>(
        AlarmPermissions(notification: granted, exactAlarm: granted, fullScreenIntent: granted),
      );
  });
  tearDown(getIt.reset);

  /// [body] 를 ko 로케일 화면 안 context 로 부른다.
  Future<BuildContext> pumpHost(WidgetTester tester) async {
    late BuildContext captured;
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    return captured;
  }

  test('등록 목록에서 알람 초안의 opener 를 찾는다', () {
    expect(aiFillOpenerOf(const AlarmFillDraft(hour: 7, minute: 0)), isA<AlarmFillOpener>());
  });

  testWidgets('칩 라벨 — 라벨 · 시각 · 반복, 저장했으면 저장함', (tester) async {
    final context = await pumpHost(tester);
    final now = DateTime(2026, 12, 6, 8, 30);
    const weekdays = AlarmFillDraft(
      hour: 7,
      minute: 0,
      repeat: {Weekday.mon, Weekday.tue, Weekday.wed, Weekday.thu, Weekday.fri},
      label: '출근',
    );
    expect(opener.chipLabel(context, weekdays, now, saved: false), '알람 만들기 열기 — 출근 · 오전 7:00 · 평일');
    expect(opener.chipLabel(context, weekdays, now, saved: true), '저장함 — 출근 · 오전 7:00 · 평일');
    expect(
      opener.chipLabel(context, const AlarmFillDraft(afterMinutes: 30), now, saved: false),
      '알람 만들기 열기 — 30분 뒤',
    );
  });

  testWidgets('열고 저장하면 true 와 남은 시간 스낵바', (tester) async {
    final context = await pumpHost(tester);
    final opened = opener.open(
      context,
      const AlarmFillDraft(hour: 9, minute: 0, repeat: {Weekday.sun}),
    );
    await tester.pumpAndSettle();
    expect(find.text('반복 알람'), findsOneWidget);

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(await opened, isTrue);
    expect(find.byType(SnackBar), findsOneWidget);
    final saved = verify(() => useCase.save(captureAny())).captured.single as Alarm;
    expect((saved.hour, saved.minute), (9, 0));
    expect(saved.repeat, {Weekday.sun});
  });

  testWidgets('그냥 닫으면 false', (tester) async {
    final context = await pumpHost(tester);
    final opened = opener.open(context, const AlarmFillDraft(hour: 9, minute: 0));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('한 번 알람'))).pop();
    await tester.pumpAndSettle();
    expect(await opened, isFalse);
    verifyNever(() => useCase.save(any()));
  });
}

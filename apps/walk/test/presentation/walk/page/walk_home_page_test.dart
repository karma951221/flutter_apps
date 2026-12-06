import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/settings/entity/app_settings.dart';
import 'package:walk/domain/settings/repository/settings_repository.dart';
import 'package:walk/domain/walk/entity/activity_period.dart';
import 'package:walk/domain/walk/entity/daily_activity.dart';
import 'package:walk/domain/walk/entity/health_access.dart';
import 'package:walk/domain/walk/entity/period_kind.dart';
import 'package:walk/domain/walk/usecase/walk_use_case.dart';
import 'package:walk/presentation/walk/cubit/step_goal_cubit.dart';
import 'package:walk/presentation/walk/page/walk_home_page.dart';
import 'package:walk/presentation/walk/widget/period_section.dart';
import 'package:walk/presentation/walk/widget/walk_skeleton.dart';

class _MockUseCase extends Mock implements WalkUseCase {}

class _MemorySettings implements SettingsRepository {
  AppSettings value = const AppSettings();

  @override
  AppSettings load() => value;

  @override
  Future<void> save(AppSettings settings) async => value = settings;
}

ActivityPeriod _period(PeriodKind kind) => ActivityPeriod(
  kind: kind,
  start: DateTime(2026, 9, 21),
  end: DateTime(2026, 9, 27),
  today: DateTime(2026, 9, 23),
  days: [
    DailyActivity(date: DateTime(2026, 9, 21), steps: 1000),
    for (var d = 22; d <= 27; d++) DailyActivity.empty(DateTime(2026, 9, d)),
  ],
);

void main() {
  late _MockUseCase useCase;
  late _MemorySettings settings;
  late StepGoalCubit goal;

  setUpAll(() => registerFallbackValue(PeriodKind.week));
  setUp(() {
    useCase = _MockUseCase();
    settings = _MemorySettings();
    goal = StepGoalCubit(settings);
    getIt
      ..registerSingleton<WalkUseCase>(useCase)
      ..registerSingleton<SettingsRepository>(settings);
    when(() => useCase.permissionDeclinedThisSession).thenReturn(false);
    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 6240)),
    );
    when(() => useCase.period(any(), any())).thenAnswer(
      (i) async => Ok(_period(i.positionalArguments[0] as PeriodKind)),
    );
  });
  tearDown(() async {
    await goal.close();
    await getIt.reset();
  });

  Future<void> pump(
    WidgetTester tester, {
    Key? key,
    bool active = true,
    Size size = const Size(800, 1600),
    Locale locale = const Locale('ko'),
    double textScale = 1,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          disableAnimations: true,
          textScaler: TextScaler.linear(textScale),
        ),
        child: BlocProvider.value(
          value: goal,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: WalkHomePage(key: key, active: active),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// 기록 묶음(주간 · 월간 그래프)이 보이게 스크롤한다. 높은 화면이면 이미 보인다.
  Future<void> openHistory(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('walk-period-kind')));
    await tester.pumpAndSettle();
  }

  /// 축하 연출 횟수 — 연출마다 진동(mediumImpact)이 한 번 온다.
  int Function() countCelebrations(WidgetTester tester) {
    var count = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate' &&
            call.arguments == 'HapticFeedbackType.mediumImpact') {
          count++;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return () => count;
  }

  testWidgets('권한이 있으면 오늘 걸음을 보여 주고 거리 · 칼로리는 없다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    await pump(tester);

    expect(find.text('6,240 걸음'), findsOneWidget);
    expect(find.textContaining('km'), findsNothing);
    expect(find.textContaining('kcal'), findsNothing);
  });

  testWidgets('오늘 · 기록을 한 스크롤에 — 안쪽 탭 없이 섹션 머리와 주간 | 월간 세그먼트 하나', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    await pump(tester);

    expect(find.byKey(const Key('walk-view-switch')), findsNothing);
    expect(find.byType(AppSectionHeader), findsNWidgets(2));
    expect(find.text('오늘'), findsOneWidget);
    expect(find.text('기록'), findsOneWidget);
    expect(
      find.byKey(const Key('walk-today-steps')).hitTestable(),
      findsOneWidget,
    );
    // 높은 화면에서는 스크롤 없이 둘 다 보인다.
    expect(
      tester.getRect(find.byType(PeriodSection)).bottom,
      lessThanOrEqualTo(1600),
    );
    expect(find.byType(SegmentedButton<PeriodKind>), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
    // 오늘 카드가 위, 기록 그래프가 아래.
    expect(
      tester.getTopLeft(find.byKey(const Key('walk-today-steps'))).dy,
      lessThan(tester.getTopLeft(find.byType(PeriodSection)).dy),
    );
  });

  testWidgets('권한이 없으면 기록 묶음 없이 안내만', (tester) async {
    when(
      () => useCase.access(),
    ).thenAnswer((_) async => HealthAccess.permissionDenied);
    await pump(tester);

    expect(find.byKey(const Key('walk-period-kind')), findsNothing);
    expect(find.byType(AppSectionHeader), findsNothing);
  });

  testWidgets('현재 기간이면 다음 버튼이 꺼져 있다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    await pump(tester);
    await openHistory(tester);

    final next = tester.widget<IconButton>(
      find.byKey(const Key('walk-period-next')),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('월간 탭을 누르면 월간 기간을 보여준다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    await pump(tester);
    await openHistory(tester);
    expect(find.text('9월 21일 – 9월 27일'), findsOneWidget);

    await tester.tap(find.text('월간'));
    await tester.pumpAndSettle();

    expect(find.text('2026년 9월'), findsOneWidget);
  });

  testWidgets('오늘 값을 읽는 동안 스켈레톤을 보인다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    final pending = Completer<Result<DailyActivity>>();
    when(() => useCase.today()).thenAnswer((_) => pending.future);
    await pump(tester);

    expect(find.byType(WalkSkeleton), findsOneWidget);
    expect(find.byKey(const Key('walk-today-steps')), findsNothing);
  });

  testWidgets('기간 값을 읽는 동안 그래프 자리에 스켈레톤을 보인다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    final pending = Completer<Result<ActivityPeriod>>();
    when(() => useCase.period(any(), any())).thenAnswer((_) => pending.future);
    await pump(tester);
    await openHistory(tester);

    expect(find.byType(WalkSkeleton).hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('walk-goal-days')), findsNothing);
  });

  testWidgets('기간 스켈레톤은 불러온 기간 영역과 높이가 비슷하다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    await pump(tester);
    await openHistory(tester);

    final loaded = tester.getSize(find.byType(PeriodSection)).height;
    expect(PeriodSection.loadingHeight, closeTo(loaded, AppSpacing.sm));
  });

  testWidgets('주간 | 월간 세그먼트로 전환', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    await pump(tester);
    await openHistory(tester);

    expect(find.byType(SegmentedButton<PeriodKind>), findsOneWidget);

    await tester.tap(find.text('월간'));
    await tester.pumpAndSettle();
    expect(find.text('2026년 9월'), findsOneWidget);
    expect(find.text('9월 21일 – 9월 27일'), findsNothing);
  });

  testWidgets('처음 달성하면 축하 날짜를 저장하고, 같은 날 다시 열면 연출하지 않는다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 10000)),
    );

    final celebrations = countCelebrations(tester);

    await pump(tester, key: const ValueKey(1));
    expect(settings.load().goalCelebratedOn, DateTime(2026, 9, 23));
    expect(celebrations(), 1);

    await pump(tester, key: const ValueKey(2));
    expect(celebrations(), 1);
    expect(settings.load().goalCelebratedOn, DateTime(2026, 9, 23));
  });

  testWidgets('미달이면 축하하지 않고 날짜도 저장하지 않는다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    final celebrations = countCelebrations(tester);
    await pump(tester);

    expect(celebrations(), 0);
    expect(settings.load().goalCelebratedOn, isNull);
  });

  testWidgets('목표를 바꾸면 카드 목표 문구가 바뀌고, 새로 달성하면 축하한다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    final celebrations = countCelebrations(tester);
    await pump(tester);
    expect(find.text('목표 10,000 걸음'), findsOneWidget);

    await goal.select(6000);
    await tester.pumpAndSettle();

    expect(find.text('목표 6,000 걸음'), findsOneWidget);
    expect(celebrations(), 1);
    expect(settings.load().goalCelebratedOn, DateTime(2026, 9, 23));
    expect(settings.load().stepGoal, 6000);
  });

  testWidgets('권한이 없으면 안내하고, 누르면 요청한다', (tester) async {
    when(
      () => useCase.access(),
    ).thenAnswer((_) async => HealthAccess.permissionDenied);
    when(
      () => useCase.requestAccess(),
    ).thenAnswer((_) async => HealthAccess.granted);
    await pump(tester);

    expect(find.text('걸음 기록을 읽을 권한이 필요해요'), findsOneWidget);
    await tester.tap(find.text('권한 허용'));
    await tester.pumpAndSettle();

    expect(find.text('6,240 걸음'), findsOneWidget);
  });

  testWidgets('거부 기록이 없으면 설정 열기가 없다', (tester) async {
    when(
      () => useCase.access(),
    ).thenAnswer((_) async => HealthAccess.permissionDenied);
    await pump(tester);

    expect(find.text('권한 허용'), findsOneWidget);
    expect(find.text('설정 열기'), findsNothing);
  });

  testWidgets('이번 세션에 거부했으면 설정 열기를 함께 보이고, 누르면 설정을 연다', (tester) async {
    when(
      () => useCase.access(),
    ).thenAnswer((_) async => HealthAccess.permissionDenied);
    when(() => useCase.permissionDeclinedThisSession).thenReturn(true);
    when(() => useCase.openPermissionSettings()).thenAnswer((_) async {});
    await pump(tester);

    await tester.tap(find.text('설정 열기'));
    verify(() => useCase.openPermissionSettings()).called(1);
  });

  testWidgets('Health Connect 가 없으면 설치를 안내한다', (tester) async {
    when(
      () => useCase.access(),
    ).thenAnswer((_) async => HealthAccess.notInstalled);
    when(() => useCase.openInstall()).thenAnswer((_) async {});
    await pump(tester);

    await tester.tap(find.text('설치하기'));
    verify(() => useCase.openInstall()).called(1);
  });

  testWidgets('오늘 읽기 실패는 재시도를 준다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    when(
      () => useCase.today(),
    ).thenAnswer((_) async => const Err(Failure.unknown()));
    await pump(tester);

    expect(find.text('기록을 불러오지 못했어요'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  Future<void> resume(WidgetTester tester) async {
    // AppLifecycleListener 는 실제 전이 순서만 받는다: 백그라운드로 갔다가 돌아온다.
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('복귀하면 접근을 다시 확인하고 새로 읽는다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    await pump(tester);
    expect(find.text('6,240 걸음'), findsOneWidget);

    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 7000)),
    );
    await resume(tester);

    verify(() => useCase.access()).called(2);
    expect(find.text('7,000 걸음'), findsOneWidget);
  });

  testWidgets('복귀해서 권한이 생기면 한 번만 읽는다', (tester) async {
    var access = HealthAccess.permissionDenied;
    when(() => useCase.access()).thenAnswer((_) async => access);
    await pump(tester);
    verifyNever(() => useCase.today());

    access = HealthAccess.granted;
    await resume(tester);

    expect(find.text('6,240 걸음'), findsOneWidget);
    verify(() => useCase.today()).called(1);
    verify(() => useCase.period(PeriodKind.week, any())).called(1);
    verify(() => useCase.period(PeriodKind.month, any())).called(1);
  });

  testWidgets('실패 뒤 다시 시도해도 같은 날 축하를 되풀이하지 않는다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 10000)),
    );
    final celebrations = countCelebrations(tester);
    await pump(tester);
    expect(celebrations(), 1);

    when(
      () => useCase.today(),
    ).thenAnswer((_) async => const Err(Failure.unknown()));
    await resume(tester);
    expect(find.text('다시 시도'), findsOneWidget);

    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 10000)),
    );
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('10,000 걸음'), findsOneWidget);
    expect(celebrations(), 1);
  });

  testWidgets('화면을 띄운 채 날이 바뀌어 다시 달성하면 또 축하하고 새 날짜를 저장한다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 10000)),
    );
    final celebrations = countCelebrations(tester);
    await pump(tester);
    expect(celebrations(), 1);

    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 24), steps: 3000)),
    );
    await resume(tester);
    expect(celebrations(), 1);

    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 24), steps: 11000)),
    );
    await resume(tester);

    expect(celebrations(), 2);
    expect(settings.load().goalCelebratedOn, DateTime(2026, 9, 24));
  });

  testWidgets('어제 달성한 화면에 바로 오늘 달성 값이 와도 축하한다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 10000)),
    );
    final celebrations = countCelebrations(tester);
    await pump(tester);
    expect(celebrations(), 1);

    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 24), steps: 12000)),
    );
    await resume(tester);

    expect(celebrations(), 2);
    expect(settings.load().goalCelebratedOn, DateTime(2026, 9, 24));
  });

  testWidgets('숨은 탭이면 달성해도 축하하지 않고, 보이게 되면 한 번 축하하고 저장한다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    when(() => useCase.today()).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 10000)),
    );
    final celebrations = countCelebrations(tester);

    await pump(tester, active: false);
    expect(celebrations(), 0);
    expect(settings.load().goalCelebratedOn, isNull);

    await pump(tester);
    expect(celebrations(), 1);
    expect(settings.load().goalCelebratedOn, DateTime(2026, 9, 23));

    // 다시 숨겼다 보여도 같은 날은 되풀이하지 않는다.
    await pump(tester, active: false);
    await pump(tester);
    expect(celebrations(), 1);
  });

  testWidgets('숨은 탭에서 목표를 낮춰도 축하하지 않는다', (tester) async {
    when(() => useCase.access()).thenAnswer((_) async => HealthAccess.granted);
    final celebrations = countCelebrations(tester);
    await pump(tester, active: false);

    await goal.select(6000);
    await tester.pumpAndSettle();

    expect(celebrations(), 0);
    expect(settings.load().goalCelebratedOn, isNull);

    await pump(tester);
    expect(celebrations(), 1);
    expect(settings.load().goalCelebratedOn, DateTime(2026, 9, 23));
    expect(settings.load().stepGoal, 6000);
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배에서 넘치거나 잘리지 않는다($locale)', (tester) async {
      when(
        () => useCase.access(),
      ).thenAnswer((_) async => HealthAccess.granted);
      await pump(
        tester,
        size: const Size(360, 640),
        locale: locale,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      // 기록 머리: 제목과 주간 | 월간 세그먼트가 한 줄에 들어가고 글자가 잘리지 않는다.
      await openHistory(tester);
      expect(tester.takeException(), isNull);
      final header = find.ancestor(
        of: find.byKey(const Key('walk-period-kind')),
        matching: find.byType(AppSectionHeader),
      );
      expect(header, findsOneWidget);
      final labels = find.descendant(
        of: header,
        matching: find.byType(RichText),
      );
      expect(labels, findsAtLeastNWidgets(3));
      for (final element in labels.evaluate()) {
        final paragraph = element.renderObject! as RenderParagraph;
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(
          paragraph.size.width,
          greaterThanOrEqualTo(
            paragraph.getMaxIntrinsicWidth(double.infinity) - 0.5,
          ),
          reason: '${paragraph.text.toPlainText()} is clipped',
        );
      }
      final headerRect = tester.getRect(header);
      expect(headerRect.right, lessThanOrEqualTo(360 + 0.5));

      // 월간으로 바꿔도, 맨 아래 요약까지 내려도 넘치지 않는다.
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('walk-period-kind')),
          matching: find.byType(Text),
        ).last,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('walk-goal-days')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}

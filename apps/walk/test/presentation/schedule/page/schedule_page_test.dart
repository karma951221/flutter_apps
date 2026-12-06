import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/domain/walk/entity/health_access.dart';
import 'package:walk/domain/walk/usecase/walk_use_case.dart';
import 'package:walk/presentation/schedule/cubit/categories_cubit.dart';
import 'package:walk/presentation/schedule/cubit/event_detail_cubit.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/cubit/schedule_cubit.dart';
import 'package:walk/presentation/schedule/page/categories_page.dart';
import 'package:walk/presentation/schedule/page/event_detail_page.dart';
import 'package:walk/presentation/schedule/page/event_editor_page.dart';
import 'package:walk/presentation/schedule/page/schedule_page.dart';
import 'package:walk/presentation/schedule/widget/all_day_strip.dart';
import 'package:walk/presentation/schedule/widget/hidden_categories_line.dart';
import 'package:walk/presentation/schedule/widget/month_cell.dart';
import 'package:walk/presentation/schedule/widget/month_grid.dart';
import 'package:walk/presentation/schedule/widget/schedule_block.dart';
import 'package:walk/presentation/schedule/widget/schedule_header.dart';
import 'package:walk/presentation/schedule/widget/time_grid.dart';
import 'package:walk/presentation/schedule/widget/time_grid_column.dart';
import 'package:walk/presentation/schedule/widget/time_grid_header.dart';
import 'package:walk/presentation/schedule/widget/todo_view.dart';
import 'package:walk/presentation/schedule/widget/schedule_new_event_button.dart';
import 'package:walk/presentation/settings/cubit/settings_permissions_cubit.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';
import '../../../support/todo_fakes.dart';
import '../schedule_test_app.dart';

class _MockWalk extends Mock implements WalkUseCase {}

void main() {
  late FakeScheduleRepository repo;
  late SpyScheduleUseCase useCase;
  late FakeSchedulePreferences prefs;
  late MutableClock clock;
  late ScheduleCubit cubit;
  late FakePermissionSource notification;
  late SettingsPermissionsCubit permissions;

  setUp(() {
    notification = FakePermissionSource();
    final walk = _MockWalk();
    when(walk.access).thenAnswer((_) async => HealthAccess.granted);
    permissions = SettingsPermissionsCubit(
      fakeAlarmPermissions(notification),
      walk,
    );
    repo = FakeScheduleRepository();
    useCase = SpyScheduleUseCase(repo);
    prefs = FakeSchedulePreferences();
    clock = MutableClock(DateTime(2026, 11, 25, 10));
    getIt
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<HolidayCalendar>(
        FakeHolidayCalendar({DateTime(2026, 12, 25): '성탄절'}),
      );
    registerFakeTodos(clock);
  });
  tearDown(() async {
    await cubit.close();
    await permissions.close();
    await repo.close();
    await getIt.reset();
  });

  void add(
    String title,
    DateTime start, {
    DateTime? end,
    bool allDay = false,
  }) => repo.stored.add(
    scheduleEvent(
      eventContent(title: title, start: start, end: end, allDay: allDay),
      id: title,
    ),
  );

  Future<ValueNotifier<bool>> pump(
    WidgetTester tester, {
    bool active = true,
    Locale locale = const Locale('ko'),
    bool dark = false,
    Size size = const Size(400, 900),
    double textScale = 1,
  }) async {
    cubit = ScheduleCubit(useCase, prefs, clock);
    final shown = ValueNotifier(active);
    addTearDown(shown.dispose);
    await pumpScheduleApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: permissions),
        ],
        child: ValueListenableBuilder(
          valueListenable: shown,
          builder: (_, value, _) => SchedulePage(active: value),
        ),
      ),
      locale: locale,
      dark: dark,
      size: size,
      textScale: textScale,
    );
    return shown;
  }

  Finder column(DateTime day) =>
      find.byWidgetPredicate((w) => w is TimeGridColumn && w.day == day);

  Future<void> tapView(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<ScheduleView>),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder cell(DateTime day) => find.byWidgetPredicate(
    (w) => w is MonthCell && w.day == day && w.inMonth,
  );

  group('첫 사용 안내(주 · 일)', () {
    for (final view in [ScheduleView.week, ScheduleView.day]) {
      for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
        for (final height in const [432.0, 400.0]) {
          testWidgets(
            '탭 몸통 360×${height.round()} · 1.3배 — 안내가 스크롤 없이 보이고 머리는 고정, 눈금 2시간 이상 (${view.name}, $locale)',
            (tester) async {
              prefs.lastView = view;
              await pump(
                tester,
                locale: locale,
                size: Size(360, height),
                textScale: 1.3,
              );
              expect(tester.takeException(), isNull);
              final l10n = lookupAppLocalizations(locale);
              final grid = find.byKey(TimeGrid.scrollKey);
              final hint = find.textContaining(l10n.walkScheduleEmptyFirstHint);
              expect(hint.hitTestable(), findsOneWidget);
              expect(
                tester.getRect(hint).bottom,
                lessThanOrEqualTo(tester.getRect(grid).top),
              );
              expect(find.byType(AllDayStrip).hitTestable(), findsOneWidget);
              final hour =
                  tester.getSize(find.byType(TimeGridColumn).first).height / 24;
              expect(
                tester.getSize(grid).height,
                greaterThanOrEqualTo(2 * hour - 1),
              );

              // 길게 누르기 안내는 어느 크기에서든 정확히 한 번 — 위(길게) 또는 눈금 아래(짧게).
              await tester.fling(grid, const Offset(0, -3000), 5000);
              await tester.pumpAndSettle();
              expect(find.text(l10n.walkScheduleGridHint), findsOneWidget);
            },
          );
        }
      }
    }
  });

  group('숨긴 분류 안내', () {
    void hideDefault() =>
        repo.storedCategories = [defaultCategory.copyWith(visible: false)];

    for (final view in ScheduleView.values.where(
      // 할 일 보기는 일정을 그리지 않아 숨긴 분류 줄도 없다.
      (v) => v != ScheduleView.todo,
    )) {
      testWidgets('숨긴 분류에 일정이 있으면 머리 아래 한 줄 — 다시 보이면 거둔다(${view.name})', (
        tester,
      ) async {
        prefs.lastView = view;
        hideDefault();
        add('회의', DateTime(2026, 11, 25, 14));
        await pump(tester);
        final line = find.byType(HiddenCategoriesLine);
        expect(find.text('숨긴 분류 1개'), findsOneWidget);
        expect(find.text('분류 보기'), findsOneWidget);
        expect(
          tester.getRect(line).top,
          tester.getRect(find.byType(ScheduleHeader)).bottom,
        );
        // 일정이 없는 줄 알지 않게 — 첫 사용 안내와는 함께 나오지 않는다.
        expect(find.textContaining('첫 일정을 적어'), findsNothing);

        await useCase.saveCategory(defaultCategory);
        await tester.pumpAndSettle();
        expect(line, findsNothing);
        expect(find.textContaining('회의'), findsWidgets);
      });

      testWidgets('숨긴 분류가 비었으면 조용하다(${view.name})', (tester) async {
        prefs.lastView = view;
        hideDefault();
        await pump(tester);
        expect(find.byType(HiddenCategoriesLine), findsNothing);
        expect(find.textContaining('첫 일정을 적어'), findsOneWidget);
      });
    }

    testWidgets('[분류 보기]는 분류 관리 — 거기서 켜고 돌아오면 보인다', (tester) async {
      getIt.registerFactory(() => CategoriesCubit(useCase, SeqIds()));
      hideDefault();
      add('회의', DateTime(2026, 11, 25, 14));
      await pump(tester);
      await tester.tap(find.text('분류 보기'));
      await tester.pumpAndSettle();
      expect(find.byType(CategoriesPage), findsOneWidget);
      await tester.tap(find.text('내 일정'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(HiddenCategoriesLine), findsNothing);
      expect(find.widgetWithText(AppListTile, '회의'), findsOneWidget);
    });

    for (final view in [ScheduleView.week, ScheduleView.day]) {
      for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
        for (final (name, rows, failed) in [
          ('일정만', 0, false),
          ('종일 칸이 차도', 4, false),
          // 한 줄짜리 띠라야 이 크기에서 머리가 고정돼 있다 — 영어는 두 줄이다.
          if (locale.languageCode != 'en') ('알림 띠와 함께여도', 0, true),
        ]) {
          testWidgets(
            '탭 몸통 360×400 · 1.3배 — 날짜 머리를 밀어내지 않는다 ($name, ${view.name}, $locale)',
            (tester) async {
              prefs.lastView = view;
              repo.storedCategories = [
                defaultCategory,
                eventCategory('work', visible: false),
              ];
              repo.stored.add(
                scheduleEvent(
                  eventContent(
                    start: DateTime(2026, 11, 25, 9),
                    categoryId: 'work',
                  ),
                  id: 'hidden',
                ),
              );
              for (var i = 0; i < rows; i++) {
                add('종일 $i', DateTime(2026, 11, 25), allDay: true);
              }
              if (failed) {
                useCase.reminders.failure = Exception('not_armed');
                await useCase.saveCategory(eventCategory('gym'));
              }
              await pump(
                tester,
                locale: locale,
                size: const Size(360, 400),
                textScale: 1.3,
              );
              expect(tester.takeException(), isNull);
              final line = find.byType(HiddenCategoriesLine);
              expect(line, findsOneWidget);
              expect(
                find.byType(AppBanner),
                failed ? findsOneWidget : findsNothing,
              );
              final strip = find.byType(AllDayStrip);
              expect(strip.hitTestable(), findsOneWidget);
              expect(
                tester.getRect(strip).bottom,
                moreOrLessEquals(
                  tester.getRect(find.byKey(TimeGrid.scrollKey)).top,
                ),
              );
              expect(
                tester.getRect(find.byType(TimeGridHeaderCell).first).top,
                greaterThanOrEqualTo(tester.getRect(line).bottom),
              );
              // 눈금도 남는다.
              expect(
                tester.getSize(find.byKey(TimeGrid.scrollKey)).height,
                greaterThan(0),
              );
            },
          );
        }
      }
    }

    for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
      for (final view in ScheduleView.values.where(
        // 할 일 보기는 일정을 그리지 않아 숨긴 분류 줄도 없다.
        (v) => v != ScheduleView.todo,
      )) {
        for (final scale in [
          1.3,
          // 월 달력 칸은 2배에서 이 안내와 상관없이 넘친다(테스트 글꼴).
          if (view != ScheduleView.month) 2.0,
        ]) {
          testWidgets(
            '알림 띠 둘과 함께여도 넘치거나 잘리지 않는다($locale, ${view.name}, $scale)',
            (tester) async {
              prefs.lastView = view;
              hideDefault();
              notification.status = PermissionStatus.denied;
              await permissions.check();
              repo.stored.add(
                scheduleEvent(
                  eventContent(
                    start: DateTime(2036, 1, 1, 9),
                  ).copyWith(reminders: [10]),
                ),
              );
              useCase.reminders.failure = Exception('not_armed');
              await useCase.saveCategory(eventCategory('work', visible: false));
              await pump(
                tester,
                locale: locale,
                size: const Size(360, 400),
                textScale: scale,
              );
              expect(tester.takeException(), isNull);
              expect(find.byType(AppBanner), findsNWidgets(2));
              final l10n = lookupAppLocalizations(locale);
              final line = find.byType(HiddenCategoriesLine);
              for (final text in [
                l10n.walkScheduleHiddenCategories(1),
                l10n.walkScheduleHiddenCategoriesShow,
              ]) {
                final f = find.text(text);
                expect(f.hitTestable(), findsOneWidget);
                final p = tester.renderObject<RenderParagraph>(
                  find.descendant(of: f, matching: find.byType(RichText)),
                );
                expect(p.didExceedMaxLines, isFalse);
                expect(
                  p.size.width,
                  greaterThanOrEqualTo(
                    p.getMaxIntrinsicWidth(double.infinity) - 0.5,
                  ),
                  reason: '한 줄에 다 보인다',
                );
                final rect = tester.getRect(f);
                final bounds = tester.getRect(line);
                expect(rect.top, greaterThanOrEqualTo(bounds.top));
                expect(rect.bottom, lessThanOrEqualTo(bounds.bottom));
              }
            },
          );
        }
      }
    }
  });

  group('월', () {
    testWidgets('달 제목 · 달력 · 고른 날의 목록', (tester) async {
      add('회의', DateTime(2026, 11, 25, 14));
      add('다음 날', DateTime(2026, 11, 26, 14));
      await pump(tester);

      expect(find.text('2026년 11월'), findsOneWidget);
      expect(find.byType(MonthGrid), findsOneWidget);
      expect(find.text('11월 25일 (수)'), findsOneWidget);
      expect(find.text('14:00–15:00'), findsOneWidget);

      await tester.tap(cell(DateTime(2026, 11, 26)));
      await tester.pumpAndSettle();
      expect(find.text('11월 26일 (목)'), findsOneWidget);
      expect(find.text('다음 날'), findsNWidgets(2)); // 칸 + 행
      expect(find.text('회의'), findsOneWidget); // 칸만
    });

    testWidgets('고른 날에 일정이 없으면 빈 안내', (tester) async {
      add('다른 날', DateTime(2026, 11, 3, 9));
      await pump(tester);
      expect(find.text('이 날은 일정이 없어요'), findsOneWidget);
    });

    testWidgets('첫 사용이면 안내 글과 ＋ 안내 — 아무 일도 안 하는 버튼은 없다', (tester) async {
      await pump(tester);
      final placeholder = tester.widget<AppPlaceholder>(
        find.byType(AppPlaceholder),
      );
      expect(placeholder.message, '일정을 적어 두면 제때 알려 줘요');
      expect(placeholder.description, '＋ 를 눌러 첫 일정을 적어 보세요');
      expect(placeholder.icon, isNotNull);
      expect(placeholder.onAction, isNull);
    });

    testWidgets('공휴일은 고른 날 머리에도 이름', (tester) async {
      add('x', DateTime(2026, 11, 3));
      await pump(tester);
      await tester.tap(find.byTooltip('다음'));
      await tester.pumpAndSettle();
      await tester.tap(cell(DateTime(2026, 12, 25)));
      await tester.pumpAndSettle();
      expect(find.text('12월 25일 (금) · 성탄절'), findsOneWidget);
    });

    testWidgets('‹ › 와 밀기로 달을 넘기고 [오늘]로 돌아온다', (tester) async {
      await pump(tester);
      await tester.tap(find.byTooltip('다음'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 12월'), findsOneWidget);
      expect(cell(DateTime(2026, 12, 10)), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('2027년 1월'), findsOneWidget);
      expect(cubit.state.selectedDay, DateTime(2027));

      await tester.tap(find.byTooltip('이전'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 12월'), findsOneWidget);

      await tester.tap(find.text('오늘'));
      await tester.pumpAndSettle();
      expect(find.text('2026년 11월'), findsOneWidget);
      expect(find.text('11월 25일 (수)'), findsOneWidget);
      expect(cell(DateTime(2026, 11, 25)), findsOneWidget);
    });

    testWidgets('다음을 빠르게 눌러도 달력과 제목이 맞는다', (tester) async {
      await pump(tester);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byTooltip('다음'));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pumpAndSettle();
      expect(find.text('2027년 3월'), findsOneWidget);
      expect(cell(DateTime(2027, 3, 10)), findsOneWidget);
    });

    testWidgets('몇 년짜리 일정도 읽은 범위(앞뒤 한 달)의 날만 나눈다', (tester) async {
      add('유학', DateTime(2020), end: DateTime(2030), allDay: true);
      await pump(tester);
      final days = tester
          .widget<MonthGrid>(find.byType(MonthGrid))
          .byDay
          .keys
          .toList();
      expect(days.first, DateTime(2026, 10));
      expect(days.last, DateTime(2026, 12, 31));
    });

    testWidgets('주 시작 설정을 따른다', (tester) async {
      prefs.weekStart = DateTime.monday;
      await pump(tester);
      expect(
        tester.widget<MonthGrid>(find.byType(MonthGrid)).weekStart,
        DateTime.monday,
      );
    });
  });

  group('보기 전환', () {
    testWidgets('세그먼트 다섯 — 고르면 바뀌고 기억한다', (tester) async {
      add('회의', DateTime(2026, 11, 25, 14));
      await pump(tester);
      final segments = find.byType(SegmentedButton<ScheduleView>);
      for (final label in ['월', '주', '일', '목록', '할 일']) {
        expect(
          find.descendant(of: segments, matching: find.text(label)),
          findsOneWidget,
        );
      }

      await tester.tap(find.text('목록'));
      await tester.pumpAndSettle();
      expect(find.byType(MonthGrid), findsNothing);
      expect(prefs.lastView, ScheduleView.list);
      expect(find.text('회의'), findsOneWidget);
    });

    testWidgets('할 일 보기 — 일정 대신 할 일 목록, [오늘] · ‹ › · 새 일정 ＋ 없음', (
      tester,
    ) async {
      add('회의', DateTime(2026, 11, 25, 14));
      await pump(tester);
      await tapView(tester, '할 일');
      expect(prefs.lastView, ScheduleView.todo);
      expect(find.byType(TodoView), findsOneWidget);
      expect(find.text('회의'), findsNothing);
      expect(find.widgetWithText(AppButton, '오늘'), findsNothing);
      expect(find.byIcon(Icons.chevron_left), findsNothing);

      await pumpScheduleApp(
        tester,
        BlocProvider.value(value: cubit, child: const ScheduleNewEventButton()),
      );
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('주 · 일은 시간 눈금 — 고른 날을 지킨다', (tester) async {
      await pump(tester);
      await tester.tap(cell(DateTime(2026, 11, 27)));
      await tester.pumpAndSettle();
      await tapView(tester, '주');
      expect(column(DateTime(2026, 11, 22)), findsOneWidget);
      expect(column(DateTime(2026, 11, 28)), findsOneWidget);
      await tapView(tester, '일');
      expect(find.byType(TimeGridColumn), findsOneWidget);
      expect(column(DateTime(2026, 11, 27)), findsOneWidget);
      await tapView(tester, '월');
      expect(cubit.state.selectedDay, DateTime(2026, 11, 27));
    });
  });

  group('주 · 일', () {
    testWidgets('‹ › · 밀기 · [오늘]이 주 · 하루씩', (tester) async {
      prefs.lastView = ScheduleView.week;
      await pump(tester);
      expect(find.text('2026년 11월'), findsOneWidget);
      await tester.tap(find.byTooltip('다음'));
      await tester.pumpAndSettle();
      expect(column(DateTime(2026, 11, 29)), findsOneWidget);
      // 고른 날(12월 2일)의 달.
      expect(find.text('2026년 12월'), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(column(DateTime(2026, 12, 6)), findsOneWidget);
      expect(cubit.state.selectedDay, DateTime(2026, 12, 9));
      await tester.tap(find.text('오늘'));
      await tester.pumpAndSettle();
      expect(column(DateTime(2026, 11, 25)), findsOneWidget);

      await tapView(tester, '일');
      await tester.tap(find.byTooltip('이전'));
      await tester.pumpAndSettle();
      expect(column(DateTime(2026, 11, 24)), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(column(DateTime(2026, 11, 25)), findsOneWidget);
    });

    testWidgets('빠르게 넘겨도 눈금과 고른 날이 맞는다', (tester) async {
      prefs.lastView = ScheduleView.day;
      await pump(tester);
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byTooltip('다음'));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pumpAndSettle();
      expect(cubit.state.selectedDay, DateTime(2026, 11, 30));
      expect(column(DateTime(2026, 11, 30)), findsOneWidget);
    });

    testWidgets('[오늘]은 지금 시각으로도 돌아온다', (tester) async {
      prefs.lastView = ScheduleView.day;
      await pump(tester, size: const Size(400, 500));
      final line = find.byType(NowLine);
      final y = tester.getRect(line).center.dy;
      await tester.drag(find.byKey(TimeGrid.scrollKey), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.getRect(line).center.dy, isNot(moreOrLessEquals(y)));
      await tester.tap(find.text('오늘'));
      await tester.pumpAndSettle();
      expect(tester.getRect(line).center.dy, moreOrLessEquals(y, epsilon: 1));

      // 다른 날을 보다 돌아와도.
      await tester.tap(find.byTooltip('다음'));
      await tester.pumpAndSettle();
      await tester.drag(find.byKey(TimeGrid.scrollKey), const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('오늘'));
      await tester.pumpAndSettle();
      expect(tester.getRect(line).center.dy, moreOrLessEquals(y, epsilon: 1));
    });

    testWidgets('주 시작 설정을 따르고, 다시 보이면 새로 읽는다', (tester) async {
      prefs
        ..lastView = ScheduleView.week
        ..weekStart = DateTime.monday;
      final shown = await pump(tester);
      expect(column(DateTime(2026, 11, 22)), findsNothing);
      expect(column(DateTime(2026, 11, 29)), findsOneWidget);

      shown.value = false;
      await tester.pump();
      prefs.weekStart = DateTime.sunday;
      shown.value = true;
      await tester.pumpAndSettle();
      expect(column(DateTime(2026, 11, 22)), findsOneWidget);
      expect(column(DateTime(2026, 11, 29)), findsNothing);
    });

    testWidgets('보는 동안 자정을 넘기면 오늘을 다시 본다', (tester) async {
      prefs.lastView = ScheduleView.day;
      clock.value = DateTime(2026, 11, 25, 23, 59);
      await pump(tester);
      clock.value = DateTime(2026, 11, 26);
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(cubit.state.today, DateTime(2026, 11, 26));
      expect(column(DateTime(2026, 11, 26)), findsOneWidget);
    });

    group('길게 누르면', () {
      late EventContent? initial;

      setUp(() {
        initial = null;
        getIt
          ..registerSingleton<SchedulePreferences>(prefs)
          ..registerFactory(() => EventDetailCubit(useCase))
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

      void readEditor(WidgetTester tester) => initial = tester
          .widget<EventEditorPage>(find.byType(EventEditorPage))
          .initial;

      testWidgets('빈 시간이면 그 시각 1시간, 기본 알림으로 작성', (tester) async {
        prefs
          ..lastView = ScheduleView.day
          ..defaultTimedReminder = 30;
        await pump(tester, size: const Size(400, 1600));
        final rect = tester.getRect(column(DateTime(2026, 11, 25)));
        await tester.longPressAt(
          Offset(rect.center.dx, rect.top + rect.height / 24 * (14 + 40 / 60)),
        );
        await tester.pumpAndSettle();
        readEditor(tester);
        expect(initial!.start, DateTime(2026, 11, 25, 14, 30));
        expect(initial!.end, DateTime(2026, 11, 25, 15, 30));
        expect(initial!.reminders, [30]);
        expect(initial!.allDay, isFalse);
      });

      testWidgets('23:40 이면 23:30 부터 다음 날 0:30 까지', (tester) async {
        prefs.lastView = ScheduleView.day;
        await pump(tester, size: const Size(400, 1600));
        final rect = tester.getRect(column(DateTime(2026, 11, 25)));
        await tester.longPressAt(
          Offset(rect.center.dx, rect.top + rect.height / 24 * (23 + 40 / 60)),
        );
        await tester.pumpAndSettle();
        readEditor(tester);
        expect(initial!.start, DateTime(2026, 11, 25, 23, 30));
        expect(initial!.end, DateTime(2026, 11, 26, 0, 30));
      });

      testWidgets('종일 칸이면 그날 종일, 종일 기본 알림으로 작성', (tester) async {
        prefs
          ..lastView = ScheduleView.week
          ..defaultAllDayReminder = 1440;
        await pump(tester);
        final thu = tester.getRect(column(DateTime(2026, 11, 26)));
        final strip = tester.getRect(find.byType(AllDayStrip));
        await tester.longPressAt(Offset(thu.center.dx, strip.center.dy));
        await tester.pumpAndSettle();
        readEditor(tester);
        expect(initial!.allDay, isTrue);
        expect(initial!.start, DateTime(2026, 11, 26));
        expect(initial!.end, DateTime(2026, 11, 26));
        expect(initial!.reminders, [1440]);
      });

      testWidgets('일정이면 동작 시트, 누르기는 상세', (tester) async {
        prefs.lastView = ScheduleView.week;
        add('회의', DateTime(2026, 11, 25, 10));
        await pump(tester);
        await tester.longPress(find.byType(ScheduleBlock));
        await tester.pumpAndSettle();
        for (final action in ['고치기', '복제', '지우기']) {
          expect(find.text(action), findsOneWidget);
        }
        await tester.tapAt(const Offset(200, 20));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(ScheduleBlock));
        await tester.pumpAndSettle();
        final page = tester.widget<EventDetailPage>(
          find.byType(EventDetailPage),
        );
        expect(page.eventId, '회의');
        expect(page.occurrenceDay, DateTime(2026, 11, 25));
      });
    });
  });

  group('목록', () {
    setUp(() => prefs.lastView = ScheduleView.list);

    testWidgets('오늘부터 날짜 머리 + 행, 지난 것은 없다', (tester) async {
      add('지난 것', DateTime(2026, 11, 20, 9));
      add('오늘 것', DateTime(2026, 11, 25, 9));
      add('내일 것', DateTime(2026, 11, 26, 9));
      add('성탄', DateTime(2026, 12, 25), allDay: true);
      await pump(tester);

      expect(find.text('지난 것'), findsNothing);
      double y(Finder f) => tester.getCenter(f).dy;
      // [오늘] 버튼과 머리 '오늘'.
      final header = find.widgetWithText(AppSectionHeader, '오늘');
      expect(y(header), lessThan(y(find.text('오늘 것'))));
      expect(y(find.text('오늘 것')), lessThan(y(find.text('내일'))));
      expect(y(find.text('내일')), lessThan(y(find.text('내일 것'))));
      expect(find.text('12월 25일 (금) · 성탄절'), findsOneWidget);
      expect(find.text('1년 뒤까지의 일정이에요'), findsOneWidget);
    });

    testWidgets('어제부터 걸친 일정은 오늘부터 보인다', (tester) async {
      add(
        '워크숍',
        DateTime(2026, 11, 24),
        end: DateTime(2026, 11, 26),
        allDay: true,
      );
      await pump(tester);
      expect(find.text('종일 (1/3일)'), findsNothing);
      expect(find.text('종일 (2/3일)'), findsOneWidget);
      expect(find.text('종일 (3/3일)'), findsOneWidget);
    });

    testWidgets('위로 올리면 지난 일정을 한 달씩, 보던 자리는 그대로', (tester) async {
      add('11월 초', DateTime(2026, 11, 3, 9));
      add('10월', DateTime(2026, 10, 3, 9));
      add('오늘 것', DateTime(2026, 11, 25, 9));
      await pump(tester);
      expect(find.text('2026년 11월 일정 보기').hitTestable(), findsNothing);

      await tester.drag(find.text('오늘 것'), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(cubit.state.listFrom, DateTime(2026, 11));
      expect(find.text('10월'), findsNothing);

      await tester.drag(find.text('오늘 것'), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(find.text('11월 초').hitTestable(), findsOneWidget);
      expect(cubit.state.listFrom, DateTime(2026, 10));
      expect(
        tester.getCenter(find.text('11월 초')).dy,
        lessThan(tester.getCenter(find.text('오늘 것')).dy),
      );
    });

    testWidgets('버튼으로도 지난 일정을 읽고, [오늘]로 돌아온다', (tester) async {
      for (var i = 0; i < 30; i++) {
        add('앞날 $i', DateTime(2026, 11, 25 + i, 9));
      }
      await pump(tester);
      await tester.drag(find.text('앞날 0'), const Offset(0, 60));
      await tester.pumpAndSettle();
      final button = find.textContaining('일정 보기');
      final before = cubit.state.listFrom;
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(cubit.state.listFrom.isBefore(before), isTrue);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.tap(find.text('오늘').first);
      await tester.pumpAndSettle();
      expect(find.text('앞날 0').hitTestable(), findsOneWidget);
    });

    testWidgets('앞으로의 일정이 없으면 빈 안내와 지난 일정 버튼', (tester) async {
      add('지난 것', DateTime(2026, 11, 20, 9));
      await pump(tester);
      expect(find.text('다가오는 일정이 없어요'), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(find.text('지난 것'), findsOneWidget);
    });

    testWidgets('첫 사용이면 첫 안내, 지난 일정 버튼은 없다', (tester) async {
      await pump(tester);
      expect(find.text('일정을 적어 두면 제때 알려 줘요'), findsOneWidget);
      expect(find.text('＋ 를 눌러 첫 일정을 적어 보세요'), findsOneWidget);
      expect(find.textContaining('일정 보기'), findsNothing);
      expect(find.textContaining('길게 누르면'), findsNothing);
    });
  });

  for (final view in [ScheduleView.month, ScheduleView.list]) {
    group('행(${view.name})', () {
      setUp(() {
        prefs.lastView = view;
        getIt.registerFactory(() => EventDetailCubit(useCase));
      });

      // 월 보기는 달력 칸의 막대에도 같은 제목이 있다.
      Finder row(String title) => find.widgetWithText(AppListTile, title);

      testWidgets('누르면 상세, 길게 누르면 동작 시트', (tester) async {
        add('회의', DateTime(2026, 11, 25, 14));
        await pump(tester);
        await tester.tap(row('회의'));
        await tester.pumpAndSettle();
        final page = tester.widget<EventDetailPage>(
          find.byType(EventDetailPage),
        );
        expect(page.eventId, '회의');
        expect(page.occurrenceDay, DateTime(2026, 11, 25));
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        await tester.longPress(row('회의'));
        await tester.pumpAndSettle();
        for (final action in ['고치기', '복제', '지우기']) {
          expect(find.text(action), findsOneWidget);
        }
      });

      testWidgets('길게 누르기를 안내한다', (tester) async {
        add('회의', DateTime(2026, 11, 25, 14));
        await pump(tester);
        expect(find.text('일정을 길게 누르면 고치기 · 복제 · 지우기'), findsOneWidget);
      });
    });
  }

  testWidgets('읽지 못하면 오류 안내와 다시 시도', (tester) async {
    repo.failure = const FormatException('wall clock');
    await pump(tester);
    expect(find.text('일정을 불러오지 못했어요'), findsOneWidget);
    expect(find.byType(MonthGrid), findsNothing);
    expect(tester.takeException(), isNull);

    repo.failure = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(MonthGrid), findsOneWidget);
  });

  testWidgets('가려져 있으면 읽지 않고, 보이게 되면 읽는다', (tester) async {
    final shown = await pump(tester, active: false);
    expect(useCase.ranges, isEmpty);

    shown.value = true;
    await tester.pumpAndSettle();
    expect(useCase.ranges, hasLength(1));
  });

  testWidgets('다시 보이거나 앱이 돌아오면 오늘을 다시 본다', (tester) async {
    final shown = await pump(tester);
    shown.value = false;
    await tester.pump();
    clock.value = DateTime(2026, 11, 26, 8);
    await tester.pumpAndSettle();
    expect(cubit.state.today, DateTime(2026, 11, 25));

    shown.value = true;
    await tester.pumpAndSettle();
    expect(cubit.state.today, DateTime(2026, 11, 26));

    void resume() {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
    }

    clock.value = DateTime(2026, 11, 27, 8);
    resume();
    await tester.pumpAndSettle();
    expect(cubit.state.today, DateTime(2026, 11, 27));

    shown.value = false;
    clock.value = DateTime(2026, 11, 28, 8);
    await tester.pumpAndSettle();
    resume();
    await tester.pumpAndSettle();
    expect(cubit.state.today, DateTime(2026, 11, 27));
  });

  group('띠', () {
    const blocked = '알림이 꺼져 있어 일정을 알려 드릴 수 없어요';
    const failed = '알림을 걸지 못했어요';

    void addWithReminder() => repo.stored.add(
      scheduleEvent(
        eventContent(start: DateTime(2036, 1, 1, 9)).copyWith(reminders: [10]),
      ),
    );
    AppBanner banner(WidgetTester tester, String message) =>
        tester.widget<AppBanner>(find.widgetWithText(AppBanner, message));

    testWidgets('권한이 막혔으면 알리고 [설정 열기] — 허용하고 돌아오면 거둔다', (tester) async {
      notification.status = PermissionStatus.permanentlyDenied;
      addWithReminder();
      await pump(tester);
      expect(find.byType(AppBanner), findsNothing); // 아직 확인 중

      await permissions.check();
      await tester.pumpAndSettle();
      expect(banner(tester, blocked).tone, AppBannerTone.warning);
      await tester.tap(find.text('설정 열기'));
      expect(notification.settingsOpened, 1);
      expect(notification.requests, 0);

      notification.status = PermissionStatus.granted;
      await permissions.check();
      await tester.pumpAndSettle();
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('권한이 없어도 알림 붙은 일정이 없으면 조용하다', (tester) async {
      notification.status = PermissionStatus.denied;
      await permissions.check();
      add('회의', DateTime(2026, 11, 25, 14));
      await pump(tester);
      expect(find.byType(AppBanner), findsNothing);

      addWithReminder();
      repo.notify();
      await tester.pumpAndSettle();
      expect(find.text(blocked), findsOneWidget);
    });

    testWidgets('걸지 못했으면 다음에 될 때까지', (tester) async {
      await pump(tester);
      useCase.reminders.failure = Exception('not_armed');
      await useCase.saveCategory(eventCategory('work'));
      await tester.pumpAndSettle();
      expect(banner(tester, failed).tone, AppBannerTone.warning);

      useCase.reminders.failure = null;
      await useCase.syncReminders();
      await tester.pumpAndSettle();
      expect(find.byType(AppBanner), findsNothing);
    });

    for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
      for (final view in ScheduleView.values) {
        for (final dark in [false, true]) {
          testWidgets(
            '둘 다여도 360dp · 1.3배에서 넘치지 않고 달력이 보인다($locale, ${view.name}, dark: $dark)',
            (tester) async {
              prefs.lastView = view;
              notification.status = PermissionStatus.denied;
              await permissions.check();
              addWithReminder();
              useCase.reminders.failure = Exception('not_armed');
              await useCase.saveCategory(eventCategory('work'));
              await pump(
                tester,
                locale: locale,
                dark: dark,
                size: const Size(360, 420),
                textScale: 1.3,
              );
              expect(tester.takeException(), isNull);
              expect(find.byType(AppBanner), findsNWidgets(2));
              final header = tester.getRect(find.byType(ScheduleHeader));
              expect(header.bottom, lessThan(420 * 0.8));
            },
          );
        }
      }
    }
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    for (final view in ScheduleView.values) {
      testWidgets('360dp · 글자 1.3배에서 넘치지 않는다($locale, ${view.name})', (
        tester,
      ) async {
        prefs.lastView = view;
        for (var i = 0; i < 5; i++) {
          add('아주 긴 일정 제목이 들어갑니다 $i', DateTime(2026, 11, 25, 9 + i));
        }
        await pump(
          tester,
          locale: locale,
          size: const Size(360, 420),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        // 세그먼트 라벨이 잘리지 않고 제 칸(한 칸 = 전체의 1/보기 수) 안에 들어온다.
        final segments = find.byType(SegmentedButton<ScheduleView>);
        final labels = find.descendant(
          of: segments,
          matching: find.byType(Text),
        );
        final n = ScheduleView.values.length;
        expect(labels, findsNWidgets(n));
        final cellWidth = tester.getSize(segments).width / n;
        for (var i = 0; i < n; i++) {
          final paragraph = tester.renderObject<RenderParagraph>(labels.at(i));
          expect(
            paragraph.size.width,
            greaterThanOrEqualTo(
              paragraph.getMaxIntrinsicWidth(double.infinity) - 0.5,
            ),
            reason: '라벨 ${i + 1} 이 잘린다',
          );
          expect(tester.getRect(labels.at(i)).width, lessThan(cellWidth));
        }
      });
    }
  }

  for (final view in ScheduleView.values) {
    testWidgets('다크에서 그려진다(${view.name})', (tester) async {
      prefs.lastView = view;
      add('회의', DateTime(2026, 11, 25, 9));
      await pump(tester, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}

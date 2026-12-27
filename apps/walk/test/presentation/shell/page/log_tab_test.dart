import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/entry_filter.dart';
import 'package:walk/domain/diary/entity/story.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/domain/diary/usecase/diary_use_case.dart';
import 'package:walk/domain/diary/view/diary_view_mode.dart';
import 'package:walk/domain/diary/view/diary_view_preferences.dart';
import 'package:walk/domain/location/entity/map_period.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';
import 'package:walk/domain/settings/repository/settings_repository.dart';
import 'package:walk/domain/walk/usecase/walk_use_case.dart';
import 'package:walk/presentation/diary/page/diary_tab.dart';
import 'package:walk/presentation/diary/view/diary_calendar_view.dart';
import 'package:walk/presentation/diary/view/diary_folder_view.dart';
import 'package:walk/presentation/diary/widget/diary_feed.dart';
import 'package:walk/presentation/map/cubit/map_record_cubit.dart';
import 'package:walk/presentation/map/cubit/map_record_state.dart';
import 'package:walk/presentation/map/cubit/map_view_cubit.dart';
import 'package:walk/presentation/map/cubit/map_view_state.dart';
import 'package:walk/presentation/map/page/map_tab.dart';
import 'package:walk/presentation/shell/page/log_tab.dart';
import 'package:walk/presentation/shell/widget/top_tabs.dart';
import 'package:walk/presentation/walk/page/walk_home_page.dart';

import '../../../support/stub_tile_provider.dart';
import '../../settings/settings_harness.dart';
import '../widget/top_tabs_fit.dart';

class _MockRecord extends MockCubit<MapRecordState> implements MapRecordCubit {}

class _MockView extends MockCubit<MapViewState> implements MapViewCubit {}

class _MockDiaryUseCase extends Mock implements DiaryUseCase {}

class _FakeViewPrefs implements DiaryViewPreferences {
  @override
  DiaryViewMode mode = DiaryViewMode.feed;
  @override
  DiaryFolderGroup folderGroup = DiaryFolderGroup.month;
  @override
  Future<void> setMode(DiaryViewMode mode) async => this.mode = mode;
  @override
  Future<void> setFolderGroup(DiaryFolderGroup group) async =>
      folderGroup = group;
}

void main() {
  final h = SettingsHarness();
  late _MockRecord record;
  late _MockView view;

  setUpAll(loadRobotoForTest);
  setUpAll(() {
    SettingsHarness.registerFallbacks();
    registerFallbackValue(MapPeriod.day(DateTime(2026)));
    registerFallbackValue(const EntryFilter.all());
  });
  setUp(() async {
    await h.setUp();
    when(
      h.diaryRepo.watchStories,
    ).thenAnswer((_) => Stream.value(const <Story>[]));
    when(
      () => h.diaryRepo.watchEntries(any()),
    ).thenAnswer((_) => Stream.value(const []));
    final diary = _MockDiaryUseCase();
    when(diary.maintain).thenAnswer((_) async {});
    when(() => h.walk.permissionDeclinedThisSession).thenReturn(false);
    getIt
      ..registerSingleton<DiaryRepository>(h.diaryRepo)
      ..registerSingleton<DiaryUseCase>(diary)
      ..registerSingleton<WalkUseCase>(h.walk)
      ..registerSingleton<SettingsRepository>(h.settings)
      ..registerFactory<TileProvider>(StubTileProvider.new);
    record = _MockRecord();
    view = _MockView();
    whenListen(
      record,
      const Stream<MapRecordState>.empty(),
      initialState: const MapRecordState(
        status: RecorderStatus.off(),
        busy: false,
      ),
    );
    whenListen(
      view,
      const Stream<MapViewState>.empty(),
      initialState: MapViewState.empty(MapPeriod.day(DateTime(2026, 10, 10))),
    );
    when(record.load).thenAnswer((_) async {});
    when(view.refresh).thenAnswer((_) async {});
    when(() => view.show(any())).thenAnswer((_) async {});
  });
  tearDown(h.tearDown);

  /// 셸처럼 [section] 을 밖에서 쥐고 기록 탭을 그린다. 바뀐 상단 탭은 [changes] 에 쌓인다.
  Future<({ValueNotifier<LogSection> section, List<LogSection> changes})> pump(
    WidgetTester tester, {
    bool selected = true,
    bool covered = false,
    LogSection initial = LogSection.diary,
    Locale? locale,
  }) async {
    final section = ValueNotifier(initial);
    addTearDown(section.dispose);
    final changes = <LogSection>[];
    await h.pump(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<MapRecordCubit>.value(value: record),
          BlocProvider<MapViewCubit>.value(value: view),
        ],
        child: ValueListenableBuilder(
          valueListenable: section,
          builder: (context, value, _) {
            final tab = LogTab(
              selected: selected,
              covered: covered,
              section: value,
              onSectionChanged: (next) {
                changes.add(next);
                section.value = next;
              },
            );
            return locale == null
                ? tab
                : Localizations.override(
                    context: context,
                    locale: locale,
                    child: tab,
                  );
          },
        ),
      ),
    );
    return (section: section, changes: changes);
  }

  Finder appBarMenu() => find.descendant(
    of: find.byType(AppBar),
    matching: find.byIcon(Icons.more_vert),
  );

  testWidgets('제목 없이 앱바 자리에 텍스트 상단 탭 일기 · 지도 · 걷기', (tester) async {
    await pump(tester);

    // 하단 탭이 '기록' 을 말한다.
    expect(find.text('기록'), findsNothing);
    expect(topTabLabels(tester), ['일기', '지도', '걷기']);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byType(TopTabs)),
      findsOneWidget,
    );
    expect(find.byType(TabBar), findsNothing);
    expect(find.byType(DiaryTab), findsOneWidget);
  });

  testWidgets('일기 상단 탭: 🔍 와 ⋮(모든 스토리 · 휴지통 · 일기 설정)', (tester) async {
    await pump(tester);

    expect(find.byIcon(Icons.search), findsOneWidget);
    await tester.tap(appBarMenu());
    await tester.pumpAndSettle();
    expect(find.text('모든 스토리'), findsOneWidget);
    expect(find.text('휴지통'), findsOneWidget);
    expect(find.byKey(const Key('menu-settings-diary')), findsOneWidget);
    expect(find.byKey(const Key('menu-settings-app')), findsNothing);
  });

  group('일기 보기 모드(앱바)', () {
    Finder viewButton(IconData icon) =>
        find.descendant(of: find.byType(AppBar), matching: find.byIcon(icon));

    void entries(List<DiaryEntry> list) => when(
      () => h.diaryRepo.watchEntries(any()),
    ).thenAnswer((_) => Stream.value(list));

    DiaryEntry entry() => DiaryEntry(
      id: 'e1',
      storyId: Story.dailyId,
      body: '산책',
      occurredAt: DateTime(2026, 10, 10, 9),
      createdAt: DateTime(2026, 10, 10, 9),
      updatedAt: DateTime(2026, 10, 10, 9),
      media: const [],
      tags: const [],
    );

    testWidgets('본문에는 보기 전환 줄이 없고, 앱바 버튼으로 고르면 바뀌고 기억한다', (tester) async {
      final prefs = _FakeViewPrefs();
      getIt.registerSingleton<DiaryViewPreferences>(prefs);
      entries([entry()]);
      await pump(tester);
      await tester.pumpAndSettle();
      expect(find.byType(SegmentedButton<DiaryViewMode>), findsNothing);
      expect(find.byType(DiaryFeed), findsOneWidget);

      await tester.tap(find.byTooltip('보기 방식'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('달력'));
      await tester.pumpAndSettle();
      expect(find.byType(DiaryCalendarView), findsOneWidget);
      expect(prefs.mode, DiaryViewMode.calendar);
      // 버튼 아이콘이 지금 보기를 말한다.
      expect(viewButton(Icons.calendar_month_outlined), findsOneWidget);
    });

    testWidgets('마지막에 고른 보기로 연다', (tester) async {
      getIt.registerSingleton<DiaryViewPreferences>(
        _FakeViewPrefs()..mode = DiaryViewMode.folders,
      );
      entries([entry()]);
      await pump(tester);
      await tester.pumpAndSettle();
      expect(find.byType(DiaryFolderView), findsOneWidget);
      expect(viewButton(Icons.folder_outlined), findsOneWidget);
    });

    testWidgets('지도 · 걷기와 잠긴 일기에는 없다', (tester) async {
      final shell = await pump(tester);
      shell.section.value = LogSection.map;
      await tester.pumpAndSettle();
      expect(find.byTooltip('보기 방식'), findsNothing);

      await h.lockWithPin();
      await pump(tester);
      expect(find.byTooltip('보기 방식'), findsNothing);
    });
  });

  testWidgets('잠긴 동안 일기 상단 탭은 🔍 도 ⋮ 도 없다', (tester) async {
    await h.lockWithPin();
    await pump(tester);

    expect(find.byIcon(Icons.search), findsNothing);
    expect(appBarMenu(), findsNothing);
  });

  testWidgets('지도를 누르면 MapTab 이 보이고 ⋮ 에 지도 설정', (tester) async {
    final shell = await pump(tester);

    await tester.tap(find.text('지도'));
    await tester.pumpAndSettle();

    expect(shell.changes, [LogSection.map]);
    expect(find.byType(MapTab), findsOneWidget);
    expect(find.byIcon(Icons.search), findsNothing);
    await tester.tap(appBarMenu());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu-settings-map')), findsOneWidget);
    expect(find.byKey(const Key('menu-settings-app')), findsNothing);
  });

  testWidgets('잠긴 동안 지도는 ⋮ 가 없다', (tester) async {
    await h.lockWithPin();
    await pump(tester, initial: LogSection.map);

    expect(appBarMenu(), findsNothing);
  });

  testWidgets('보이는 상단 탭만 active — 일기 ↔ 지도', (tester) async {
    await pump(tester, initial: LogSection.map);
    expect(tester.widget<MapTab>(find.byType(MapTab)).active, isTrue);

    await tester.tap(find.text('일기'));
    await tester.pumpAndSettle();
    expect(tester.widget<DiaryTab>(find.byType(DiaryTab)).active, isTrue);
    expect(
      tester.widget<MapTab>(find.byType(MapTab, skipOffstage: false)).active,
      isFalse,
    );
  });

  testWidgets('하단 탭이 기록이 아니면 어느 상단 탭도 active 가 아니다', (tester) async {
    await pump(tester, selected: false);
    expect(tester.widget<DiaryTab>(find.byType(DiaryTab)).active, isFalse);
  });

  testWidgets('셸이 지도로 바꾸면(스토리 → 지도로 보기) 지도 상단 탭으로 넘어간다', (tester) async {
    final shell = await pump(tester);

    shell.section.value = LogSection.map;
    await tester.pumpAndSettle();

    expect(find.byType(MapTab), findsOneWidget);
    expect(shell.changes, isEmpty);
  });

  testWidgets('지도를 가로로 밀어도 일기로 넘어가지 않는다', (tester) async {
    final shell = await pump(tester, initial: LogSection.map);

    await tester.fling(find.byType(MapTab), const Offset(600, 0), 2000);
    await tester.pumpAndSettle();

    expect(shell.changes, isEmpty);
    expect(find.byType(MapTab).hitTestable(), findsOneWidget);
  });

  bool walkActive(WidgetTester tester) => tester
      .widget<WalkHomePage>(find.byType(WalkHomePage, skipOffstage: false))
      .active;

  testWidgets('걷기를 누르면 알리고 WalkHomePage 가 보인다 — 🔍 없이 ⋮ 에 걷기 설정', (
    tester,
  ) async {
    final shell = await pump(tester);

    await tester.tap(find.text('걷기'));
    await tester.pumpAndSettle();

    expect(shell.changes, [LogSection.walk]);
    expect(find.byType(WalkHomePage), findsOneWidget);
    expect(find.byIcon(Icons.search), findsNothing);
    await tester.tap(appBarMenu());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu-settings-walk')), findsOneWidget);
    expect(find.byKey(const Key('menu-settings-diary')), findsNothing);
    expect(find.byKey(const Key('menu-settings-app')), findsNothing);
  });

  testWidgets('걷기는 일기 잠금 밖 — 잠겨 있어도 보이고 ⋮ 에 걷기 설정', (tester) async {
    await h.lockWithPin();
    await pump(tester, initial: LogSection.walk);

    expect(find.byType(WalkHomePage).hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.search), findsNothing);
    await tester.tap(appBarMenu());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu-settings-walk')), findsOneWidget);
  });

  testWidgets('기록 탭이 보이고 걷기 상단 탭이며 가려지지 않았을 때만 WalkHomePage.active', (
    tester,
  ) async {
    await pump(tester, initial: LogSection.walk);
    expect(walkActive(tester), isTrue);

    await tester.tap(find.text('일기'));
    await tester.pumpAndSettle();
    expect(walkActive(tester), isFalse);
  });

  testWidgets('하단 탭이 기록이 아니면 걷기 상단 탭이어도 active 가 아니다', (tester) async {
    await pump(tester, selected: false, initial: LogSection.walk);
    expect(walkActive(tester), isFalse);
  });

  testWidgets('셸 위에 라우트가 얹혀 있으면 걷기 상단 탭이어도 active 가 아니다', (tester) async {
    await pump(tester, covered: true, initial: LogSection.walk);
    expect(walkActive(tester), isFalse);
  });

  testWidgets('가려져도 일기 · 지도의 active 는 selected 만 본다', (tester) async {
    await pump(tester, covered: true);
    expect(tester.widget<DiaryTab>(find.byType(DiaryTab)).active, isTrue);
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배에서 상단 탭 라벨이 잘리지 않는다($locale)', (tester) async {
      // 앱바 버튼이 가장 많은 일기(보기 · 🔍 · ⋮)로 본다.
      await pump(tester, locale: locale);
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expectTopTabsFit(tester);
    });
  }
}

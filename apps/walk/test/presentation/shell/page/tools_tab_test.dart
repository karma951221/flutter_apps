import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';
import 'package:walk/domain/chat/chat_settings.dart';
import 'package:walk/domain/translate/translate_photo_store.dart';
import 'package:walk/domain/translate/translate_settings.dart';
import 'package:walk/domain/translate/translation_repository.dart';
import 'package:walk/domain/translate/translator.dart';
import 'package:walk/presentation/translate/page/translate_search_page.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar.dart';
import 'package:walk/domain/alarm/permission/alarm_permissions.dart';
import 'package:walk/domain/alarm/usecase/alarm_use_case.dart';
import 'package:walk/domain/location/entity/map_period.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';
import 'package:walk/domain/settings/repository/settings_repository.dart';
import 'package:walk/domain/walk/usecase/walk_use_case.dart';
import 'package:walk/presentation/alarm/cubit/alarm_list_cubit.dart';
import 'package:walk/presentation/alarm/page/alarm_list_page.dart';
import 'package:walk/domain/gift/person/usecase/person_use_case.dart';
import 'package:walk/domain/gift/record/usecase/record_use_case.dart';
import 'package:walk/presentation/gift/home/page/gift_page.dart';
import 'package:walk/presentation/map/cubit/map_record_cubit.dart';
import 'package:walk/presentation/map/cubit/map_record_state.dart';
import 'package:walk/presentation/map/cubit/map_view_cubit.dart';
import 'package:walk/presentation/map/cubit/map_view_state.dart';
import 'package:walk/presentation/map/page/map_tab.dart';
import 'package:walk/presentation/schedule/cubit/categories_cubit.dart';
import 'package:walk/presentation/schedule/cubit/schedule_cubit.dart';
import 'package:walk/presentation/schedule/cubit/schedule_trash_cubit.dart';
import 'package:walk/presentation/schedule/page/categories_page.dart';
import 'package:walk/presentation/schedule/page/schedule_page.dart';
import 'package:walk/presentation/schedule/page/schedule_search_page.dart';
import 'package:walk/presentation/schedule/page/schedule_settings_page.dart';
import 'package:walk/presentation/schedule/page/schedule_trash_page.dart';
import 'package:walk/presentation/schedule/widget/month_grid.dart';
import 'package:walk/presentation/shell/page/tools_tab.dart';
import 'package:walk/presentation/shell/widget/top_tabs.dart';
import 'package:walk/domain/transit/entity/transit_point.dart';
import 'package:walk/domain/transit/usecase/transit_point_suggestions.dart';
import 'package:walk/presentation/transit/cubit/transit_cubit.dart';
import 'package:walk/presentation/transit/cubit/transit_state.dart';
import 'package:walk/presentation/weather/cubit/weather_cubit.dart';
import 'package:walk/domain/weather/weather_problem.dart';
import 'package:walk/presentation/weather/cubit/weather_state.dart';
import 'package:walk/presentation/weather/page/weather_page.dart';
import 'package:walk/presentation/walk/page/walk_home_page.dart';

import '../../../support/todo_fakes.dart';
import '../../../support/schedule_fakes.dart';
import '../../../support/stub_tile_provider.dart';
import '../../settings/settings_harness.dart';
import '../widget/top_tabs_fit.dart';
import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_model_registry.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/gift_fakes.dart' show TestApp;
import '../../../support/fake_chat_usage_log.dart';
import '../../../support/translate_fakes.dart';

class _MockAlarmUseCase extends Mock implements AlarmUseCase {}

class _MockRecord extends MockCubit<MapRecordState> implements MapRecordCubit {}

class _MockView extends MockCubit<MapViewState> implements MapViewCubit {}

class _MockTransit extends MockCubit<TransitState> implements TransitCubit {}

class _MockSuggestions extends Mock implements TransitPointSuggestions {}

class _MockWeather extends MockCubit<WeatherState> implements WeatherCubit {}

class _NoHolidays implements HolidayCalendar {
  @override
  String? nameOf(DateTime date) => null;

  @override
  HolidaySource get source =>
      const HolidaySource.bundled(firstYear: 2026, lastYear: 2027);
}

/// 상단 탭이 다섯(번역 2026-12-18 · 선물 2026-12-25)이라 en · 360dp · 1.3배에서 약 0.7배까지 준다. 사용자 결정으로
/// 도구 탭만 하한을 낮춘다(기록 탭은 기본 0.8 그대로).
const toolsTabsMinScale = 0.65;

void main() {
  final h = SettingsHarness();
  late AlarmListCubit alarms;
  late _MockRecord record;
  late _MockView view;
  late _MockWeather weather;
  late ScheduleCubit schedule;

  setUpAll(loadRobotoForTest);
  setUpAll(() {
    SettingsHarness.registerFallbacks();
    registerFallbackValue(
      const TransitPoint(
        lat: 37.5,
        lng: 126.9,
        label: '',
        source: TransitPointSource.currentLocation,
      ),
    );
    registerFallbackValue(MapPeriod.day(DateTime(2026)));
  });
  setUp(() async {
    await h.setUp();
    final useCase = _MockAlarmUseCase();
    when(useCase.list).thenAnswer((_) async => []);
    when(useCase.nextRings).thenAnswer((_) async => {});
    when(useCase.pause).thenAnswer((_) async => null);
    when(() => h.walk.permissionDeclinedThisSession).thenReturn(false);
    getIt
      ..registerSingleton<WalkUseCase>(h.walk)
      ..registerSingleton<SettingsRepository>(h.settings)
      ..registerFactory<TileProvider>(StubTileProvider.new);
    record = _MockRecord();
    view = _MockView();
    weather = _MockWeather();
    final transit = _MockTransit();
    whenListen(
      transit,
      const Stream<TransitState>.empty(),
      initialState: const TransitState(),
    );
    when(transit.start).thenAnswer((_) async {});
    when(() => transit.fillEmpty(any())).thenAnswer((_) async {});
    final suggestions = _MockSuggestions();
    when(suggestions.load).thenAnswer((_) async => const TransitSuggestions());
    getIt
      ..registerFactory<TransitCubit>(() => transit)
      ..registerSingleton<TransitPointSuggestions>(suggestions);
    whenListen(
      weather,
      const Stream<WeatherState>.empty(),
      initialState: const WeatherState.empty(WeatherProblem.offline),
    );
    when(weather.shown).thenAnswer((_) async {});
    when(weather.refresh).thenAnswer((_) async {});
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
    alarms = AlarmListCubit(
      useCase,
      AlarmPermissions(
        notification: h.notification,
        exactAlarm: h.exactAlarm,
        fullScreenIntent: h.fullScreen,
      ),
      getIt<Clock>(),
      _NoHolidays(),
    );
    await alarms.load();
    getIt.registerSingleton<HolidayCalendar>(_NoHolidays());
    schedule = ScheduleCubit(h.schedule, h.schedulePrefs, getIt<Clock>());
    // 일정 화면이 할 일을 함께 본다(2026-12-19).
    registerFakeTodos(getIt<Clock>());
    getIt
      ..registerFactory(() => CategoriesCubit(h.schedule, SeqIds()))
      ..registerFactory(() => ScheduleTrashCubit(h.schedule, getIt<Clock>()));
  });
  tearDown(() async {
    await alarms.close();
    await schedule.close();
    await h.tearDown();
  });

  /// 셸처럼 [section] 을 밖에서 쥐고 도구 탭을 그린다. 바뀐 상단 탭은 [changes] 에 쌓인다.
  Future<({ValueNotifier<ToolsSection> section, List<ToolsSection> changes})>
  pump(
    WidgetTester tester, {
    bool active = true,
    ToolsSection initial = ToolsSection.alarm,
    Locale? locale,
  }) async {
    final section = ValueNotifier(initial);
    addTearDown(section.dispose);
    final changes = <ToolsSection>[];
    await h.pump(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: alarms),
          BlocProvider<MapRecordCubit>.value(value: record),
          BlocProvider<MapViewCubit>.value(value: view),
          BlocProvider<WeatherCubit>.value(value: weather),
          BlocProvider.value(value: schedule),
        ],
        child: ValueListenableBuilder(
          valueListenable: section,
          builder: (context, value, _) {
            final tab = ToolsTab(
              active: active,
              section: value,
              onSectionChanged: (next) {
                changes.add(next);
                section.value = next;
              },
              onOpenAlarmSettings: () {},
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

  testWidgets('처음엔 알람 목록과 쉬기 아이콘', (tester) async {
    await pump(tester);

    // 제목은 없다 — 하단 탭이 '도구' 를 말한다.
    expect(find.text('도구'), findsNothing);
    expect(find.byType(AlarmListPage), findsOneWidget);
    expect(find.text('알람이 없어요'), findsOneWidget);
    expect(find.byIcon(Icons.bedtime_outlined), findsOneWidget);
  });

  testWidgets('일정 상단 탭을 누르면 알리고 SchedulePage 가 보이며, 쉬기 아이콘이 사라진다', (
    tester,
  ) async {
    final shell = await pump(tester);

    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();

    expect(shell.changes, [ToolsSection.schedule]);
    expect(find.byType(SchedulePage), findsOneWidget);
    expect(find.byType(MonthGrid), findsOneWidget);
    expect(find.byIcon(Icons.bedtime_outlined), findsNothing);
  });

  testWidgets('알람 화면을 가로로 밀어도 일정으로 넘어가지 않는다', (tester) async {
    final shell = await pump(tester);

    await tester.fling(find.text('알람이 없어요'), const Offset(-600, 0), 2000);
    await tester.pumpAndSettle();

    expect(shell.changes, isEmpty);
    expect(find.byIcon(Icons.bedtime_outlined), findsOneWidget);
    expect(find.byType(AlarmListPage).hitTestable(), findsOneWidget);
  });

  testWidgets('셸이 알람으로 다시 그리면 알람 상단 탭으로 돌아간다', (tester) async {
    final shell = await pump(tester, initial: ToolsSection.schedule);
    expect(find.byIcon(Icons.bedtime_outlined), findsNothing);

    shell.section.value = ToolsSection.alarm;
    await tester.pumpAndSettle();

    expect(find.byType(AlarmListPage).hitTestable(), findsOneWidget);
    expect(find.byIcon(Icons.bedtime_outlined), findsOneWidget);
    expect(shell.changes, isEmpty);
  });

  bool scheduleActive(WidgetTester tester) => tester
      .widget<SchedulePage>(find.byType(SchedulePage, skipOffstage: false))
      .active;

  testWidgets('도구 탭이 보이고 일정 상단 탭일 때만 SchedulePage.active', (tester) async {
    await pump(tester, initial: ToolsSection.schedule);
    expect(scheduleActive(tester), isTrue);

    await tester.tap(find.text('알람'));
    await tester.pumpAndSettle();
    expect(scheduleActive(tester), isFalse);
  });

  testWidgets('도구 탭이 가려져 있으면 일정 상단 탭이어도 active 가 아니다', (tester) async {
    await pump(tester, active: false, initial: ToolsSection.schedule);
    expect(scheduleActive(tester), isFalse);
  });

  testWidgets('알람 ⋮ 는 알람 기록 · 알람 설정(앱 설정은 설정 탭)', (tester) async {
    await pump(tester);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('울림 기록'), findsOneWidget);
    expect(find.byKey(const Key('menu-settings-alarm')), findsOneWidget);
    expect(find.byKey(const Key('menu-settings-app')), findsNothing);
    expect(find.byKey(const Key('menu-settings-walk')), findsNothing);
  });

  testWidgets('걷기는 도구에 없다 — 기록 탭으로 옮겼다', (tester) async {
    await pump(tester);

    expect(find.text('걷기'), findsNothing);
    expect(find.byType(WalkHomePage, skipOffstage: false), findsNothing);
  });

  testWidgets(
    '도구 상단 탭은 앱바 제목 자리의 텍스트 알람 · 일정 · 날씨 · 번역 · 선물 — 지도 · 걷기는 기록 탭에 있다',
    (tester) async {
      await pump(tester);
      expect(topTabLabels(tester), ['알람', '일정', '날씨', '번역', '선물']);
      // 기록 탭과 같은 모양 — 아이콘 · 탭바 없이 앱바 한 줄.
      expect(
        find.descendant(of: find.byType(TopTabs), matching: find.byType(Icon)),
        findsNothing,
      );
      expect(find.byType(TabBar), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(TopTabs),
        ),
        findsOneWidget,
      );
      expect(find.byType(MapTab, skipOffstage: false), findsNothing);
    },
  );

  testWidgets('길찾기 상단 탭은 없다', (tester) async {
    await pump(tester);

    expect(find.text('길찾기'), findsNothing);
  });

  testWidgets('360dp · 글자 1.3배에서 상단 탭이 넘치지 않는다', (tester) async {
    await pump(tester);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('날씨'), findsOneWidget);
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배에서 상단 탭 라벨이 잘리지 않는다($locale)', (tester) async {
      await pump(tester, locale: locale);
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expectTopTabsFit(tester, minScale: toolsTabsMinScale);
    });
  }

  testWidgets('360dp · 글자 1.3배에서 일정 본문이 넘치지 않는다', (tester) async {
    await pump(tester, initial: ToolsSection.schedule);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MonthGrid), findsOneWidget);
  });

  testWidgets('일정 달력을 밀어도 상단 탭은 그대로다', (tester) async {
    final shell = await pump(tester, initial: ToolsSection.schedule);

    await tester.fling(find.byType(MonthGrid), const Offset(-600, 0), 2000);
    await tester.pumpAndSettle();

    expect(shell.changes, isEmpty);
    expect(find.byType(MonthGrid).hitTestable(), findsOneWidget);
  });

  group('일정 🔍', () {
    Finder search() => find.byTooltip('일정 검색');

    testWidgets('일정 상단 탭에만 있고 ⋮ 왼쪽에 놓인다', (tester) async {
      await pump(tester);
      expect(search(), findsNothing);

      await pump(tester, initial: ToolsSection.schedule);
      expect(search(), findsOneWidget);
      expect(
        tester.getCenter(search()).dx,
        lessThan(tester.getCenter(find.byIcon(Icons.more_vert)).dx),
      );
    });

    testWidgets('다른 상단 탭에는 없다', (tester) async {
      final shell = await pump(tester, initial: ToolsSection.schedule);
      shell.section.value = ToolsSection.weather;
      await tester.pumpAndSettle();
      expect(search(), findsNothing);
    });

    testWidgets('누르면 일정 검색이 열린다', (tester) async {
      await pump(tester, initial: ToolsSection.schedule);
      await tester.tap(search());
      await tester.pumpAndSettle();
      expect(find.byType(ScheduleSearchPage), findsOneWidget);
    });

    for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
      testWidgets('360dp · 글자 1.3배에서 앱바 동작 둘이 들어간다($locale)', (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pump(tester, initial: ToolsSection.schedule, locale: locale);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final bar = tester.getRect(find.byType(AppBar));
        for (final f in [
          find.byIcon(Icons.search),
          find.byIcon(Icons.more_vert),
        ]) {
          expect(tester.getRect(f).right, lessThanOrEqualTo(bar.right));
        }
        // 상단 탭 · 두 동작이 겹치지 않는다.
        expect(
          tester.getRect(find.byIcon(Icons.search)).right,
          lessThanOrEqualTo(tester.getRect(find.byIcon(Icons.more_vert)).left),
        );
        expectTopTabsFit(tester, minScale: toolsTabsMinScale);
      });
    }
  });

  group('번역 상단 탭', () {
    setUp(() {
      final repo = FakeTranslationRepository();
      final settings = FakeTranslateSettings();
      final photos = FakeTranslatePhotoStore();
      final chat = FakeChatSettings();
      if (!getIt.isRegistered<ChatSettings>()) {
        getIt.registerSingleton<ChatSettings>(chat);
      }
      getIt
        ..registerSingleton<TranslationRepository>(repo)
        ..registerSingleton<TranslateSettings>(settings)
        ..registerSingleton<TranslatePhotoStore>(photos)
        ..registerSingleton<Translator>(
          Translator(
            FakeChatModelRegistry(const {}),
            getIt<ChatSettings>(),
            FakeChatModelCatalog(),
            settings,
            repo,
            photos,
            FakeChatUsageLog(),
            const IdGenerator(Uuid()),
            const Clock(),
          ),
        );
    });

    testWidgets('🔍 는 번역 찾기, ⋮ 는 번역 설정', (tester) async {
      await pump(tester, initial: ToolsSection.translate);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('translate-search')));
      await tester.pumpAndSettle();
      expect(find.byType(TranslateSearchPage), findsOneWidget);
      Navigator.of(tester.element(find.byType(TranslateSearchPage))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('번역 설정'));
      await tester.pumpAndSettle();
      expect(find.text('번역하는 방법'), findsOneWidget);
      // 사진 용량 줄(가짜 저장소는 0).
      await tester.drag(find.text('번역하는 방법'), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('translate-storage')), findsOneWidget);
    });

    for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
      testWidgets('360dp · 글자 1.3배에서 🔍 · ⋮ 가 들어간다($locale)', (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pump(tester, initial: ToolsSection.translate, locale: locale);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byIcon(Icons.search)).right,
          lessThanOrEqualTo(tester.getRect(find.byIcon(Icons.more_vert)).left),
        );
        expectTopTabsFit(tester, minScale: toolsTabsMinScale);
      });
    }
  });

  group('선물 상단 탭', () {
    late TestApp gift;
    setUp(() {
      gift = TestApp();
      getIt
        ..registerSingleton<PersonUseCase>(gift.people)
        ..registerSingleton<RecordUseCase>(gift.records);
      addTearDown(gift.close);
    });

    testWidgets('누르면 선물 화면과 사람을 등록하는 ⋮ 가 보인다', (tester) async {
      final shell = await pump(tester);
      await tester.tap(find.text('선물'));
      await tester.pumpAndSettle();
      expect(shell.section.value, ToolsSection.gift);
      expect(find.byType(GiftPage), findsOneWidget);
      expect(find.text('아직 등록한 사람이 없어요'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu-gift-import')), findsOneWidget);
      expect(find.byKey(const Key('menu-gift-create')), findsOneWidget);
    });
  });

  group('일정 ⋮', () {
    Future<void> openMenu(WidgetTester tester) async {
      await pump(tester, initial: ToolsSection.schedule);
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    testWidgets('휴지통 · 분류 관리 · 일정 설정 순서', (tester) async {
      await openMenu(tester);
      expect(
        [
          for (final item in tester.widgetList<PopupMenuItem<Object?>>(
            find.byWidgetPredicate((w) => w is PopupMenuItem),
          ))
            item.key,
        ],
        const [
          Key('menu-schedule-trash'),
          Key('menu-schedule-categories'),
          Key('menu-settings-schedule'),
        ],
      );
      expect(find.text('휴지통'), findsOneWidget);
      expect(find.text('분류 관리'), findsOneWidget);
      expect(find.text('일정 설정'), findsOneWidget);
    });

    testWidgets('휴지통', (tester) async {
      await openMenu(tester);
      await tap(tester, 'menu-schedule-trash');
      expect(find.byType(ScheduleTrashPage), findsOneWidget);
    });

    testWidgets('분류 관리', (tester) async {
      await openMenu(tester);
      await tap(tester, 'menu-schedule-categories');
      expect(find.byType(CategoriesPage), findsOneWidget);
    });

    testWidgets('일정 설정', (tester) async {
      await openMenu(tester);
      await tap(tester, 'menu-settings-schedule');
      expect(find.byType(ScheduleSettingsPage), findsOneWidget);
    });
  });

  testWidgets('날씨 상단 탭을 누르면 WeatherPage 가 보이고 shown 이 불린다', (tester) async {
    final shell = await pump(tester);

    await tester.tap(find.text('날씨'));
    await tester.pumpAndSettle();

    expect(shell.changes, [ToolsSection.weather]);
    expect(find.byType(WeatherPage), findsOneWidget);
    expect(tester.widget<WeatherPage>(find.byType(WeatherPage)).active, isTrue);
    verify(weather.shown).called(1);
  });

  testWidgets('날씨 탭은 설정이 없어 ⋮ 가 없다', (tester) async {
    await pump(tester, initial: ToolsSection.weather);

    expect(find.byIcon(Icons.more_vert), findsNothing);
  });
}

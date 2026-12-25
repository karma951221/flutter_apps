import '../../../support/gift_fakes.dart' show TestApp;
import '../../../support/todo_fakes.dart';
import '../../../support/fake_chat_model_registry.dart';
import '../../../support/fake_chat_usage_log.dart';
import '../../../support/translate_fakes.dart';
import '../../../support/fake_profile_repository.dart';
import '../../../support/fake_feed_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:walk/domain/gift/ledger/repository/last_event_type_store.dart';
import 'package:walk/domain/gift/ledger/usecase/ledger_use_case.dart';
import 'package:walk/presentation/gift/entry/page/entry_edit_page.dart';
import 'package:walk/presentation/gift/home/widget/gift_new_record_button.dart';
import 'package:walk/domain/shortcut/app_shortcuts.dart';
import 'package:walk/domain/translate/translate_photo_store.dart';
import 'package:walk/domain/translate/translate_settings.dart';
import 'package:walk/domain/translate/translation_repository.dart';
import 'package:walk/domain/translate/translator.dart';
import 'package:walk/presentation/diary/media_picker.dart';
import 'package:walk/presentation/translate/page/translate_page.dart';
import 'package:walk/domain/feed/feed_repository.dart';
import 'package:walk/core/di/ai_mode_module.dart';
import 'package:walk/presentation/ai_mode/widget/ai_mode_panel.dart';
import 'package:walk/presentation/feed/page/feed_tab.dart';
import 'dart:async';
import 'package:walk/domain/chat/chat_style_settings.dart';
import 'package:walk/domain/chat/suggest/chat_suggester.dart';
import 'package:walk/domain/profile/profile_repository.dart';
import 'package:walk/presentation/weather/cubit/weather_cubit.dart';
import 'package:walk/domain/weather/weather_problem.dart';
import 'package:walk/presentation/weather/cubit/weather_state.dart';
import 'package:walk/presentation/weather/page/weather_page.dart';
import 'package:walk/presentation/map/cubit/map_style_cubit.dart';
import 'package:walk/domain/chat/attachment/attachment_loader.dart';
import 'package:walk/domain/chat/attachment/attachment_rules.dart';
import 'package:walk/domain/chat/workspace/workspace.dart';
import '../../../support/fake_chat_suggester.dart';
import '../../../support/unused_chat_attachments.dart';

import 'package:bloc_test/bloc_test.dart';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission/permission.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/core/alarm_ring_listener.dart';
import 'package:walk/core/background/background_task.dart';
import 'package:walk/core/ring_screen.dart';
import 'package:walk/data/location/background_location_access.dart';
import 'package:walk/data/diary/prefs_diary_preferences.dart';
import 'package:walk/data/lock/prefs_lock_repository.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar_access.dart';
import 'package:walk/domain/alarm/permission/alarm_permissions.dart';
import 'package:walk/domain/alarm/usecase/alarm_use_case.dart';
import 'package:walk/domain/alarm/usecase/ring_archiver.dart';
import 'package:walk/domain/alarm/widget/next_alarm_widget.dart';
import 'package:walk/domain/chat/chat_model_catalog.dart';
import 'package:walk/domain/chat/usecase/chat_history_pruner.dart';
import 'package:walk/domain/diary/location/place_source.dart';
import 'package:walk/domain/diary/entity/entry_filter.dart';
import 'package:walk/domain/diary/repository/diary_preferences.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/domain/diary/usecase/diary_use_case.dart';
import 'package:walk/domain/location/entity/map_period.dart';
import 'package:walk/domain/location/entity/record_retention.dart';
import 'package:walk/domain/location/recorder/location_recorder.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';
import 'package:walk/domain/location/repository/location_preferences.dart';
import 'package:walk/domain/location/repository/location_repository.dart';
import 'package:walk/domain/lock/device_auth.dart';
import 'package:walk/domain/lock/lock_config.dart';
import 'package:walk/domain/lock/lock_repository.dart';
import 'package:walk/domain/settings/entity/app_settings.dart';
import 'package:walk/domain/settings/repository/settings_repository.dart';
import 'package:walk/domain/walk/entity/daily_activity.dart';
import 'package:walk/domain/walk/entity/health_access.dart';
import 'package:walk/domain/walk/entity/period_kind.dart';
import 'package:walk/domain/walk/usecase/walk_use_case.dart';
import 'package:walk/presentation/alarm/page/alarm_edit_page.dart';
import 'package:walk/presentation/alarm/page/alarm_list_page.dart';
import 'package:walk/presentation/chat/attachment/chat_file_picker.dart';
import 'package:walk/presentation/chat/page/chat_tab.dart';
import 'package:walk/presentation/chat/chat_open_requests.dart';
import 'package:walk/presentation/chat/wiki/page/wiki_page.dart';
import 'package:walk/domain/chat/memory/auto_memory.dart';
import 'package:walk/domain/chat/memory/memory_notices.dart';
import '../../chat/wiki/wiki_fakes.dart';
import 'package:walk/presentation/diary/page/diary_tab.dart';
import 'package:walk/presentation/commute/page/commute_tab.dart';
import 'package:walk/presentation/lock/media_pick_guard.dart';
import 'package:walk/presentation/lock/widget/pin_pad.dart';
import 'package:walk/presentation/map/cubit/map_view_cubit.dart';
import 'package:walk/presentation/map/cubit/map_view_state.dart';
import 'package:walk/presentation/map/page/map_tab.dart';
import 'package:walk/presentation/map/widget/story_picker_sheet.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/reminder/event_reminder_scheduler.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/presentation/schedule/cubit/event_detail_cubit.dart';
import 'package:walk/presentation/schedule/cubit/event_editor_cubit.dart';
import 'package:walk/presentation/schedule/cubit/schedule_cubit.dart';
import 'package:walk/presentation/schedule/page/event_detail_page.dart';
import 'package:walk/presentation/schedule/page/event_editor_page.dart';
import 'package:walk/presentation/schedule/page/schedule_page.dart';
import 'package:walk/presentation/schedule/widget/month_cell.dart';
import 'package:walk/presentation/schedule/widget/schedule_new_event_button.dart';
import 'package:walk/presentation/settings/cubit/theme_cubit.dart';
import 'package:walk/presentation/map/map_open_requests.dart';
import 'package:walk/domain/diary/entity/story.dart';
import 'package:walk/presentation/settings/page/alarm_settings_page.dart';
import 'package:walk/presentation/settings/page/settings_tab.dart';
import 'package:walk/presentation/settings/page/chat_settings_page.dart';
import 'package:walk/presentation/settings/page/map_settings_page.dart';
import 'package:walk/presentation/settings/page/walk_settings_page.dart';
import 'package:walk/presentation/settings/widget/row_highlight.dart';
import 'package:walk/presentation/shell/page/main_shell_page.dart';
import 'package:walk/presentation/shell/widget/system_bar_bottom_padding.dart';
import 'package:walk/presentation/shell/page/log_tab.dart';
import 'package:walk/presentation/shell/page/tools_tab.dart';
import 'package:walk/presentation/shell/widget/top_tabs.dart';
import 'package:walk/presentation/walk/cubit/step_goal_cubit.dart';
import 'package:walk/presentation/walk/page/walk_home_page.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_device_auth.dart';
import '../../../support/fake_map_style_preferences.dart';
import '../../../support/schedule_fakes.dart';
import '../../../support/stub_tile_provider.dart';
import 'package:walk/domain/chat/chat_history_settings.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_settings.dart';
import 'package:walk/domain/chat/chat_trace.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';
import 'package:walk/domain/chat/repository/wiki_repository.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/domain/chat/usecase/open_conversation.dart';
import '../../../support/fake_chat_history.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_chat_key_verifier.dart';
import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_wiki_repository.dart';
import 'package:walk/domain/chat/usecase/chat_key_verifier.dart';
import 'package:walk/domain/chat/usecase/chat_model_choice.dart';
import '../../../support/fake_chat_style_settings.dart';

class _MockAlarmUseCase extends Mock implements AlarmUseCase {}

class _MockArchiver extends Mock implements RingArchiver {}

class _MockPruner extends Mock implements ChatHistoryPruner {}

class _MockWalk extends Mock implements WalkUseCase {}

class _MockRequester extends Mock implements PermissionRequester {}

class _MockSettings extends Mock implements SettingsRepository {}

class _MockHolidays extends Mock implements HolidayRefresher {}

class _MockAccess extends Mock implements HolidayCalendarAccess {}

class _MockDiaryRepo extends Mock implements DiaryRepository {}

class _MockDiaryUseCase extends Mock implements DiaryUseCase {}

class _MockPlaceSource extends Mock implements PlaceSource {}

class _MockChatSession extends Mock implements ChatSession {
  _MockChatSession() {
    when(
      () => target,
    ).thenReturn((vendor: ChatVendor.anthropic, model: 'claude-test'));
    when(() => attachmentRoom).thenReturn((
      images: 12,
      docs: 5,
      docBytes: AttachmentRules.maxDocBytesPerConversation,
    ));
  }
}

class _MockChatHistory extends Mock implements ChatHistoryRepository {}

class _FakeCalendar implements HolidayCalendar {
  @override
  HolidaySource source = const HolidaySource.bundled(
    firstYear: 2026,
    lastYear: 2027,
  );

  @override
  String? nameOf(DateTime date) => null;
}

/// 다음 [take] 가 한 번 돌려줄 바로가기.
class _FakeShortcuts implements AppShortcuts {
  AppShortcut? next;

  @override
  Future<AppShortcut?> take() async {
    final s = next;
    next = null;
    return s;
  }
}

/// 위젯을 눌러 연 횟수만큼 [takeLaunch] 가 한 번씩 true.
class _FakeWidget implements NextAlarmWidget {
  var launches = 0;

  @override
  Future<void> show(List<WidgetRing> upcoming) async {}

  @override
  Future<bool> takeLaunch() async {
    if (launches == 0) return false;
    launches--;
    return true;
  }
}

class _MemorySettings implements SettingsRepository {
  AppSettings value = const AppSettings();
  var saves = 0;

  @override
  AppSettings load() => value;

  @override
  Future<void> save(AppSettings settings) async {
    saves++;
    value = settings;
  }
}

void main() {
  /// 일기 타임라인(잠금이 풀려 보이는 피드 · 빈 상태 안내).
  Finder diaryTimeline({bool skipOffstage = true}) => find.widgetWithText(
    AppPlaceholder,
    '아직 기록이 없어요',
    skipOffstage: skipOffstage,
  );

  late _MockAlarmUseCase alarms;
  late _MockArchiver archiver;
  late _MockPruner pruner;
  late _MockWalk walk;
  late _MockRequester notification;
  late _MockHolidays holidays;
  late _MockAccess calendarAccess;
  late _FakeCalendar calendar;
  late _MemorySettings memorySettings;
  late _FakeWidget homeWidget;
  late _MockDiaryUseCase diary;
  late _MockWeather weather;
  late PrefsLockRepository lockRepo;
  late MutableClock clock;
  late FakeScheduleRepository scheduleRepo;
  late FakeSchedulePreferences schedulePrefs;
  late SpyScheduleUseCase schedule;
  late RingScreen ringScreen;
  late FakeFeedRepository feedRepo;
  GlobalKey<NavigatorState>? navigatorKey;

  setUpAll(() {
    registerFallbackValue(PeriodKind.week);
    registerFallbackValue(const EntryFilter.all());
    registerFallbackValue(MapPeriod.day(DateTime(2026)));
  });
  setUp(() async {
    // 네이티브 디스패처 자리: 헤드리스 일이 없어 awaitIdle 에 바로 답한다.
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(backgroundChannel, (call) async => null);
    alarms = _MockAlarmUseCase();
    archiver = _MockArchiver();
    when(() => archiver.archive()).thenAnswer((_) async {});
    pruner = _MockPruner();
    when(() => pruner.prune()).thenAnswer((_) => Future.value());
    walk = _MockWalk();
    notification = _MockRequester();
    holidays = _MockHolidays();
    when(
      () => holidays.refresh(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    when(() => holidays.refresh()).thenAnswer((_) async {});
    when(() => holidays.refreshed).thenAnswer((_) => const Stream.empty());
    calendar = _FakeCalendar();
    calendarAccess = _MockAccess();
    when(calendarAccess.check).thenAnswer((_) async => PermissionStatus.denied);
    when(() => calendarAccess.refresher).thenReturn(holidays);
    memorySettings = _MemorySettings();
    homeWidget = _FakeWidget();
    final exactAlarm = _MockRequester();
    final fullScreen = _MockRequester();
    for (final r in [notification, exactAlarm, fullScreen]) {
      when(r.check).thenAnswer((_) async => PermissionStatus.granted);
    }
    when(alarms.list).thenAnswer((_) async => []);
    when(alarms.nextRings).thenAnswer((_) async => {});
    when(alarms.sync).thenAnswer((_) async {});
    when(alarms.timeZoneChanged).thenAnswer((_) async {});
    when(walk.access).thenAnswer((_) async => HealthAccess.permissionDenied);
    when(() => walk.permissionDeclinedThisSession).thenReturn(false);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    lockRepo = PrefsLockRepository(prefs);
    clock = MutableClock(DateTime.now());
    scheduleRepo = FakeScheduleRepository();
    schedulePrefs = FakeSchedulePreferences();
    schedule = SpyScheduleUseCase(scheduleRepo, clock);
    ringScreen = RingScreen();
    navigatorKey = null;
    diary = _MockDiaryUseCase();
    weather = _MockWeather();
    whenListen(
      weather,
      const Stream<WeatherState>.empty(),
      initialState: const WeatherState.empty(WeatherProblem.offline),
    );
    when(weather.shown).thenAnswer((_) async {});
    when(weather.resumed).thenAnswer((_) async {});
    when(weather.refresh).thenAnswer((_) async {});
    when(diary.maintain).thenAnswer((_) async {});
    when(diary.cleanOrphans).thenAnswer((_) async {});
    final diaryRepo = _MockDiaryRepo();
    when(diaryRepo.watchStories).thenAnswer((_) => Stream.value(const []));
    when(
      () => diaryRepo.watchEntries(any()),
    ).thenAnswer((_) => Stream.value(const []));
    final chatSettings = FakeChatSettings();
    feedRepo = FakeFeedRepository(posts: [fakeFeedPost(1)]);
    final chatVerifier = FakeChatKeyVerifier();
    final chatCatalog = FakeChatModelCatalog();
    getIt
      ..registerSingleton<DiaryUseCase>(diary)
      ..registerSingleton<ChatSettings>(chatSettings)
      ..registerSingleton<ProfileRepository>(FakeProfileRepository())
      ..registerSingleton<FeedRepository>(feedRepo)
      ..registerSingleton<ChatKeyVerifier>(chatVerifier)
      ..registerSingleton<ChatModelCatalog>(chatCatalog)
      ..registerSingleton<ChatModelChoice>(
        ChatModelChoice(chatSettings, chatCatalog, chatVerifier, const Clock()),
      )
      ..registerSingleton<ChatHistorySettings>(FakeChatHistorySettings())
      ..registerSingleton<ChatStyleSettings>(FakeChatStyleSettings())
      ..registerSingleton<ChatSuggester>(FakeChatSuggester())
      ..registerSingleton<DiaryRepository>(diaryRepo)
      ..registerSingleton<DiaryPreferences>(PrefsDiaryPreferences(prefs))
      ..registerSingleton<LockRepository>(lockRepo)
      ..registerSingleton<DeviceAuth>(FakeDeviceAuth())
      ..registerSingleton<MediaPickGuard>(MediaPickGuard());
    // 설정 화면을 열면 셸의 지도 기록 cubit 을 다시 걸어 만든다 — 만들 때 보관 기간만 읽는다.
    final locationPrefs = _MockLocationPrefs();
    when(() => locationPrefs.retention).thenReturn(RecordRetention.never);
    getIt
      ..registerSingleton<LocationRecorder>(_MockRecorder())
      ..registerSingleton<BackgroundLocationAccess>(_MockAlwaysAccess())
      ..registerSingleton<LocationPreferences>(locationPrefs)
      ..registerSingleton<LocationRepository>(_MockLocationRepository());
    getIt
      ..registerSingleton<MapOpenRequests>(MapOpenRequests())
      ..registerSingleton<Workspace>(const UnusedWorkspace())
      ..registerSingleton<AttachmentLoader>(const UnusedAttachmentLoader())
      ..registerSingleton<ChatFilePicker>(const NoopChatFilePicker())
      ..registerSingleton<ChatSession>(_MockChatSession())
      ..registerSingleton<ChatHistoryRepository>(_MockChatHistory())
      ..registerSingleton<WikiRepository>(FakeWikiRepository())
      ..registerSingleton<OpenConversation>(OpenConversation())
      ..registerSingleton<ChatTrace>(const NoopChatTrace())
      ..registerSingleton<PlaceSource>(_MockPlaceSource())
      ..registerFactory<WeatherCubit>(() => weather)
      ..registerFactory<ScheduleCubit>(
        () => ScheduleCubit(schedule, schedulePrefs, clock),
      )
      ..registerSingleton<SchedulePreferences>(schedulePrefs)
      ..registerSingleton<ScheduleUseCase>(schedule)
      ..registerSingleton<EventReminderScheduler>(schedule.reminders)
      ..registerSingleton<RingScreen>(ringScreen)
      ..registerFactory<EventDetailCubit>(() => EventDetailCubit(schedule))
      ..registerFactory<EventEditorCubit>(
        () => EventEditorCubit(
          schedule,
          schedulePrefs,
          clock,
          SeqIds(),
          fakeAlarmPermissions(),
        ),
      );
    getIt
      ..registerSingleton<AlarmUseCase>(alarms)
      ..registerSingleton<RingArchiver>(archiver)
      ..registerSingleton<ChatHistoryPruner>(pruner)
      ..registerSingleton<WalkUseCase>(walk)
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<HolidayRefresher>(holidays)
      ..registerSingleton<HolidayCalendar>(calendar)
      ..registerSingleton<HolidayCalendarAccess>(calendarAccess)
      ..registerSingleton<SettingsRepository>(memorySettings)
      ..registerSingleton<NextAlarmWidget>(homeWidget)
      ..registerSingleton<AlarmPermissions>(
        AlarmPermissions(
          notification: notification,
          exactAlarm: exactAlarm,
          fullScreenIntent: fullScreen,
        ),
      );
    // 일정 화면이 할 일을 함께 본다(2026-12-19).
    registerFakeTodos(clock);
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(backgroundChannel, null);
    return getIt.reset();
  });

  Future<StepGoalCubit> pump(
    WidgetTester tester, {
    SettingsRepository? settings,
  }) async {
    if (settings == null) {
      final mock = _MockSettings();
      when(mock.load).thenReturn(const AppSettings());
      settings = mock;
    }
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final theme = ThemeCubit(settings);
    addTearDown(theme.close);
    final goal = StepGoalCubit(settings);
    addTearDown(goal.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: theme),
          BlocProvider.value(value: goal),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorKey: navigatorKey,
          navigatorObservers: [appRouteObserver],
          home: const MainShellPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return goal;
  }

  bool onstage(Type page) =>
      find.byType(page).hitTestable().evaluate().isNotEmpty;

  /// 하단 탭을 이름으로 누른다(일기 빈 상태 안내도 같은 책 아이콘을 쓴다).
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// 도구 탭의 상단 탭을 이름으로 누른다.
  Future<void> tapToolsTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(of: find.byType(TopTabs), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  ToolsSection toolsSection(WidgetTester tester) => tester
      .widget<ToolsTab>(find.byType(ToolsTab, skipOffstage: false))
      .section;

  /// 보이는 앱바의 ⋮ 를 열고 [key] 항목을 누른다.
  Future<void> openMenu(WidgetTester tester, String key) async {
    await tester.tap(find.byIcon(Icons.more_vert).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('첫 탭은 도구 › 알람, 시작할 때 예약을 동기화한다', (tester) async {
    await pump(tester);

    expect(onstage(AlarmListPage), isTrue);
    expect(onstage(LogTab), isFalse);
    expect(onstage(WalkHomePage), isFalse);
    expect(toolsSection(tester), ToolsSection.alarm);
    verify(alarms.sync).called(1);
  });

  testWidgets('탭 아이콘은 선택 시 채워진 변형을 쓴다', (tester) async {
    await pump(tester);

    final destinations = tester
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .toList();
    IconData icon(Widget? w) => (w! as Icon).icon!;
    expect(icon(destinations[0].icon), Icons.handyman_outlined);
    expect(icon(destinations[0].selectedIcon), Icons.handyman);
    expect(icon(destinations[1].icon), Icons.auto_stories_outlined);
    expect(icon(destinations[1].selectedIcon), Icons.auto_stories);
    expect(icon(destinations[2].icon), Icons.auto_awesome_outlined);
    expect(icon(destinations[2].selectedIcon), Icons.auto_awesome);
    expect(icon(destinations[3].icon), Icons.dynamic_feed_outlined);
    expect(icon(destinations[3].selectedIcon), Icons.dynamic_feed);
  });

  testWidgets('하단 탭은 도구 · 기록 · ✨(AI) · 피드 · 설정 다섯이고 통근 탭은 없다', (tester) async {
    await pump(tester);

    final labels = [
      for (final d in tester.widgetList<NavigationDestination>(
        find.byType(NavigationDestination),
      ))
        d.label,
    ];
    expect(labels, ['도구', '기록', 'AI', '피드', '설정']);
    expect(find.byType(CommuteTab, skipOffstage: false), findsNothing);
    expect(ShellTab.values, [
      ShellTab.tools,
      ShellTab.log,
      ShellTab.feed,
      ShellTab.chat,
      ShellTab.settings,
    ]);
    expect(onstage(ToolsTab), isTrue);

    await tapTab(tester, '기록');
    expect(onstage(LogTab), isTrue);
    expect(diaryTimeline(), findsOneWidget);
  });

  testWidgets('피드 탭은 처음 고를 때 읽고, 숨은 동안은 본 글을 남기지 않는다', (tester) async {
    await pump(tester);
    expect(feedRepo.loadCalls, 0);

    // pumpAndSettle 은 시간을 흘려 '본 글' 1초를 넘길 수 있어 프레임만 넘긴다.
    Future<void> select(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    await select('피드');
    expect(onstage(FeedTab), isTrue);
    expect(feedRepo.loadCalls, 1);
    expect(find.text('글 1'), findsOneWidget);

    // 1초가 차기 전에 다른 탭으로 — 숨은 동안은 시간이 가도 남기지 않는다.
    await tester.pump(const Duration(milliseconds: 500));
    await select('도구');
    await tester.pump(const Duration(seconds: 3));
    expect(feedRepo.seen, isEmpty);

    // 돌아오면 처음부터 다시 읽지 않고(카드 그대로 · 이어 붙이기 확인만 한 번), 지금 장을 처음부터 다시 잰다.
    await select('피드');
    expect(feedRepo.loadCalls, 2);
    expect(find.byType(AppLoading), findsNothing);
    expect(find.text('글 1'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    expect(feedRepo.seen, isEmpty);
    await tester.pump(const Duration(milliseconds: 100));
    expect(feedRepo.seen.map((p) => p.postNo), ['1']);
    await tester.pumpAndSettle();
  });

  testWidgets('기록 › 일기: 스낵바가 떠도 ＋ 를 가리지 않는다(＋ 가 위로 비킨다)', (tester) async {
    await pump(tester);
    await tapTab(tester, '기록');
    final fab = find.byTooltip('새 기록');
    final before = tester.getRect(fab);

    // 휴지통으로 옮기기 · 되살리기처럼 위에 얹힌 화면에서 띄운 것과 같은(앱 전체) 메신저.
    AppSnackBar.show(
      tester.element(diaryTimeline()),
      message: '휴지통으로 옮겼어요',
      type: AppSnackBarType.success,
    );
    await tester.pumpAndSettle();

    final snack = tester.getRect(find.byType(SnackBar));
    final after = tester.getRect(fab);
    expect(after.overlaps(snack), isFalse, reason: '$after ∩ $snack');
    expect(after.right, before.right);
  });

  testWidgets('도구 › 알람: 앱바에서 띄운 스낵바도 하단 탭 바로 위에 앉고 ＋ 는 그 위로 비킨다', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(tester);
    final fab = find.byTooltip('알람 추가');
    expect(fab, findsOneWidget);
    final before = tester.getRect(fab);

    // 쉬기 저장 실패처럼 탭 바깥(도구 탭 앱바) context 로 띄운 것.
    AppSnackBar.show(
      tester.element(find.byTooltip('알람 쉬기')),
      message: '알람을 저장하지 못했어요',
      type: AppSnackBarType.error,
    );
    await tester.pumpAndSettle();

    final snack = tester.getRect(
      find
          .descendant(
            of: find.byType(AppSnackBarCard),
            matching: find.byType(Material),
          )
          .first,
    );
    final nav = tester.getRect(find.byType(NavigationBar));
    final after = tester.getRect(fab);
    expect(after.overlaps(snack), isFalse, reason: '$after ∩ $snack');
    expect(snack.overlaps(nav), isFalse, reason: '$snack ∩ $nav');
    expect(nav.top - snack.bottom, lessThanOrEqualTo(AppSpacing.md));
    expect(after.top, lessThan(before.top));
  });

  testWidgets('시작할 때 고아 미디어 청소를 한 번 부르고, 실패해도 화면은 뜬다', (tester) async {
    when(diary.cleanOrphans).thenAnswer((_) => Future.error(Exception('io')));
    await pump(tester);

    verify(diary.cleanOrphans).called(1);
    expect(tester.takeException(), isNull);
    expect(onstage(ToolsTab), isTrue);
  });

  Future<void> enableDiaryLock() async {
    await lockRepo.setSecret(LockMethod.pin, '1234');
    await lockRepo.saveConfig(const LockConfig(enabled: true));
  }

  group('일정 휴지통 정리', () {
    void trashed(String id, Duration ago) => scheduleRepo.stored.add(
      scheduleEvent(
        eventContent(title: id, start: DateTime(2026, 1, 1, 9)),
        id: id,
        deletedAt: clock.value.subtract(ago),
      ),
    );

    testWidgets('시작할 때 30일이 지난 것만 지운다', (tester) async {
      clock.value = DateTime(2026, 11, 25, 10);
      trashed('old', const Duration(days: 31));
      trashed('keep', const Duration(days: 29));
      await pump(tester);
      expect([for (final e in scheduleRepo.stored) e.id], ['keep']);
    });

    testWidgets('실패해도 알람 예약 · 목록은 그대로 다시 읽는다', (tester) async {
      scheduleRepo.writeFailure = Exception('db');
      await pump(tester);
      verify(alarms.sync).called(1);
      verify(alarms.list).called(greaterThanOrEqualTo(1));
      verify(archiver.archive).called(1);
      expect(tester.takeException(), isNull);
      expect(onstage(AlarmListPage), isTrue);
    });
  });

  testWidgets('일정 설정에서 한 주의 시작을 바꾸고 돌아오면 달력 첫 열이 바뀐다', (tester) async {
    clock.value = DateTime(2026, 11, 25, 10);
    await pump(tester);
    await tapToolsTab(tester, '일정');
    DateTime first() =>
        tester.widget<MonthCell>(find.byType(MonthCell).first).day;
    expect(first(), DateTime(2026, 11)); // 일요일

    await openMenu(tester, 'menu-settings-schedule');
    await tester.tap(find.text('월요일'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(onstage(SchedulePage), isTrue);
    expect(first(), DateTime(2026, 10, 26)); // 월요일
  });

  testWidgets('일기는 잠긴 채 시작하고, 풀었다가 백그라운드에 오래 있다 돌아오면 다시 잠긴다', (tester) async {
    await enableDiaryLock();
    await pump(tester);
    await tapTab(tester, '기록');
    expect(find.byType(PinPad), findsOneWidget);
    expect(diaryTimeline(skipOffstage: false), findsNothing);

    for (final d in '1234'.split('')) {
      await tester.tap(find.widgetWithText(TextButton, d));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(diaryTimeline(), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advance(const Duration(minutes: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(diaryTimeline(skipOffstage: false), findsNothing);
    expect(find.byType(PinPad), findsOneWidget);
  });

  testWidgets('백그라운드로 가면(hidden) 입력 포커스를 놓아 키보드를 닫는다', (tester) async {
    await pump(tester);
    final field = FocusNode();
    addTearDown(field.dispose);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(body: TextField(focusNode: field)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    field.requestFocus();
    await tester.pump();
    expect(field.hasFocus, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(field.hasFocus, isTrue, reason: '시스템 창(inactive)만으로는 놓지 않는다');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(field.hasFocus, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });

  testWidgets('하단 탭바는 시스템 내비 높이(viewPadding)를 아래 여백으로 쓴다', (tester) async {
    await pump(tester);

    final media = tester.widget<MediaQuery>(
      find
          .ancestor(
            of: find.byType(NavigationBar),
            matching: find.byType(MediaQuery),
          )
          .first,
    );
    // 테스트 뷰는 inset 이 없다 — 감싸기만 하고 값은 그대로다.
    expect(find.byType(SystemBarBottomPadding), findsOneWidget);
    expect(media.data.padding.bottom, media.data.viewPadding.bottom);
  });

  /// 안드로이드 뒤로가기. 아무도 받지 않으면 바인딩이 `SystemNavigator.pop`(앱 종료)을 부른다.
  Future<List<String>> recordSystemPops(WidgetTester tester) async {
    final pops = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') pops.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return pops;
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('뒤로가기: 다른 탭이면 기본 탭(도구)으로, 앱은 닫지 않는다', (tester) async {
    await pump(tester);
    final pops = await recordSystemPops(tester);
    await tapTab(tester, 'AI');
    expect(onstage(ChatTab), isTrue);

    await pressBack(tester);

    expect(onstage(AlarmListPage), isTrue);
    expect(pops, isEmpty);
  });

  /// 주고받기 화면이 주입받는 것을 메모리 DB 로 등록한다.
  void registerLedger() {
    final gift = TestApp();
    getIt
      ..registerSingleton<LedgerUseCase>(gift.ledger)
      ..registerSingleton<LastEventTypeStore>(gift.lastEventType);
    addTearDown(gift.close);
  }

  group('탭바 가운데 ✨', () {
    late _MockChatSession aiSession;

    setUp(() {
      aiSession = _MockChatSession();
      when(() => aiSession.stop()).thenReturn(const ChatStopResult.idle());
      getIt.registerSingleton<ChatSession>(
        aiSession,
        instanceName: aiModeSessionName,
      );
    });

    testWidgets('누르면 AI 모드 줄이 열리고(탭은 그대로), 닫기로 접힌다', (tester) async {
      await pump(tester);
      await tapTab(tester, '기록');

      await tapTab(tester, 'AI');
      expect(find.byType(AiModePanel), findsOneWidget);
      expect(onstage(LogTab), isTrue);

      // 줄은 탭바를 덮는다 — 닫기(X)나 뒤로가기로 접는다.
      await tester.tap(find.byTooltip('AI 모드 닫기'));
      await tester.pumpAndSettle();
      expect(find.byType(AiModePanel), findsNothing);
      expect(onstage(LogTab), isTrue);
    });

    testWidgets('주고받기를 보고 있으면 그 이름을 함께 보낸다', (tester) async {
      registerLedger();
      await pump(tester);
      await tapToolsTab(tester, '주고받기');
      await tapTab(tester, 'AI');
      final panel = tester.widget<AiModePanel>(find.byType(AiModePanel));
      expect(panel.screen(), '도구 › 주고받기');
    });

    testWidgets('줄의 [전체 화면]은 물어보기로, 뒤로가기는 들어오기 전 탭으로', (tester) async {
      await pump(tester);
      await tapTab(tester, '기록');
      await tapTab(tester, 'AI');

      await tester.tap(find.byTooltip('대화 기록 · 전체 화면'));
      await tester.pumpAndSettle();
      expect(onstage(ChatTab), isTrue);
      expect(find.byType(AiModePanel), findsNothing);

      await pressBack(tester);
      expect(onstage(LogTab), isTrue);
    });
  });

  testWidgets('뒤로가기: 기본 탭에서는 안내를 보이고 2초 안에 다시 누르면 닫는다', (tester) async {
    await pump(tester);
    final pops = await recordSystemPops(tester);

    await pressBack(tester);
    expect(find.text('한 번 더 누르면 종료돼요'), findsOneWidget);
    expect(pops, isEmpty);

    // 2초가 지나면 처음부터 — 다시 안내만 한다.
    clock.advance(const Duration(seconds: 3));
    await pressBack(tester);
    expect(pops, isEmpty);

    clock.advance(const Duration(seconds: 1));
    await pressBack(tester);
    expect(pops, hasLength(1));
  });

  testWidgets('뒤로가기: 키보드가 열려 있으면 입력 포커스만 놓고 탭은 그대로다', (tester) async {
    final settings = getIt<ChatSettings>() as FakeChatSettings;
    settings
      ..key = 'sk-ant-test'
      ..consentedVendor = ChatVendor.anthropic;
    (getIt<ChatKeyVerifier>() as FakeChatKeyVerifier).stored = (
      ChatVendor.anthropic,
      const ModelListResult.ok([
        ModelInfo(id: 'claude-test', displayName: 'Claude Test'),
      ]),
    );
    await pump(tester);
    final pops = await recordSystemPops(tester);
    await tapTab(tester, 'AI');
    final input = find.byType(TextField).hitTestable();
    expect(input, findsOneWidget);
    await tester.showKeyboard(input);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>(),
      isA<EditableTextState>(),
    );

    await pressBack(tester);

    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>(),
      isNot(isA<EditableTextState>()),
    );
    expect(onstage(ChatTab), isTrue);
    expect(pops, isEmpty);
  });

  testWidgets('일기가 잠겨 있어도 알람 울림 화면(셸 바깥 라우트)은 보인다', (tester) async {
    await enableDiaryLock();
    await pump(tester);
    await tapTab(tester, '기록');
    expect(find.byType(PinPad), findsOneWidget);

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('ringing')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ringing').hitTestable(), findsOneWidget);
    expect(find.byType(PinPad), findsNothing);
  });

  testWidgets('탭을 누르면 해당 화면으로 바뀐다 — 도구는 알람 상단 탭부터', (tester) async {
    await pump(tester);

    await tapTab(tester, '도구');
    expect(onstage(AlarmListPage), isTrue);
    expect(find.text('알람이 없어요'), findsOneWidget);
    expect(onstage(LogTab), isFalse);

    await tapTab(tester, 'AI');
    expect(onstage(ChatTab), isTrue);
    expect(onstage(AlarmListPage), isFalse);
  });

  /// 3초 동안 잘게 넘기며 본, [finders] 각각의 glow 불투명도 최댓값(같은 순서).
  Future<List<double>> peakGlows(
    WidgetTester tester,
    List<Finder> finders,
  ) async {
    final peaks = List.filled(finders.length, 0.0);
    const step = Duration(milliseconds: 50);
    for (var t = Duration.zero; t < const Duration(seconds: 3); t += step) {
      await tester.pump(step);
      for (var i = 0; i < finders.length; i++) {
        for (final e in finders[i].evaluate()) {
          final value = (e.widget as FadeTransition).opacity.value;
          if (value > peaks[i]) peaks[i] = value;
        }
      }
    }
    return peaks;
  }

  Future<double> peakGlow(WidgetTester tester, Finder finder) async =>
      (await peakGlows(tester, [finder])).single;

  const glowKey = Key('row-highlight-glow');

  /// 권한 행 [row] 를 감싼 RowHighlight 의 glow.
  Finder permissionGlow(String row) => find.descendant(
    of: find.ancestor(
      of: find.byKey(Key('settings-permission-$row')),
      matching: find.byType(RowHighlight),
    ),
    matching: find.byKey(glowKey),
  );

  testWidgets('물어보기 [설정 열기] → 물어보기 설정 화면이 열리고 연결 행이 glow', (tester) async {
    await pump(tester);
    await tapTab(tester, 'AI');

    await tester.tap(find.text('설정 열기'));
    final peak = await peakGlow(
      tester,
      find.descendant(
        of: find.byType(ChatSettingsPage),
        matching: find.byKey(glowKey),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChatSettingsPage), findsOneWidget);
    expect(
      tester
          .widget<ChatSettingsPage>(find.byType(ChatSettingsPage))
          .highlightConnection,
      isTrue,
    );
    expect(peak, greaterThan(0));
    expect(onstage(ChatTab), isFalse);
  });

  testWidgets('⋮ › 물어보기 설정으로 열면 glow 가 없다', (tester) async {
    await pump(tester);
    await tapTab(tester, 'AI');

    await tester.tap(find.byIcon(Icons.more_vert).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu-settings-chat')));
    final peak = await peakGlow(
      tester,
      find.descendant(
        of: find.byType(ChatSettingsPage),
        matching: find.byKey(glowKey),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChatSettingsPage), findsOneWidget);
    expect(
      tester
          .widget<ChatSettingsPage>(find.byType(ChatSettingsPage))
          .highlightConnection,
      isFalse,
    );
    expect(peak, 0);
  });

  testWidgets('설정 탭은 잠겨 있어도 열린다', (tester) async {
    await enableDiaryLock();
    await pump(tester);

    await tester.tap(find.byType(NavigationDestination).last);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsTab), findsOneWidget);
    expect(find.byKey(const Key('settings-diary-lock')), findsOneWidget);
  });

  testWidgets('시작할 때와 앱이 돌아올 때 울림 기록을 옮겨 담는다', (tester) async {
    await pump(tester);
    verify(() => archiver.archive()).called(1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    verify(() => archiver.archive()).called(1);
  });

  testWidgets('시작하면 대화 정리를 부른다', (tester) async {
    await pump(tester);

    verify(() => pruner.prune()).called(greaterThanOrEqualTo(1));
  });

  testWidgets('복귀하면 다시 동기화한다', (tester) async {
    await pump(tester);
    clearInteractions(alarms);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    verify(alarms.sync).called(1);
  });

  testWidgets('위에 얹힌 울림 화면이 걷히면 예약을 동기화한 뒤 목록을 다시 읽는다', (tester) async {
    await pump(tester);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const Text('ringing')),
      ),
    );
    await tester.pumpAndSettle();
    clearInteractions(alarms);

    navigator.pop();
    await tester.pumpAndSettle();

    verifyInOrder([alarms.sync, alarms.list]);
  });

  void resume(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  testWidgets('홈 화면 위젯을 눌러 열면 도구 탭의 알람으로 시작한다', (tester) async {
    homeWidget.launches = 1;
    await pump(tester);

    expect(onstage(AlarmListPage), isTrue);
    expect(onstage(LogTab), isFalse);
    expect(toolsSection(tester), ToolsSection.alarm);
  });

  testWidgets('일정 상단 탭을 보던 앱을 위젯으로 다시 열면(복귀) 도구 › 알람으로 바꾼다', (tester) async {
    await pump(tester);
    await tapTab(tester, '도구');
    await tapToolsTab(tester, '일정');
    expect(toolsSection(tester), ToolsSection.schedule);
    await tapTab(tester, '기록');

    homeWidget.launches = 1;
    resume(tester);
    await tester.pumpAndSettle();

    expect(onstage(AlarmListPage), isTrue);
    expect(toolsSection(tester), ToolsSection.alarm);
  });

  group('앱 바로가기(번역, D6)', () {
    late _FakeShortcuts shortcuts;

    setUp(() {
      shortcuts = _FakeShortcuts();
      final repo = FakeTranslationRepository();
      final settings = FakeTranslateSettings();
      final photos = FakeTranslatePhotoStore();
      getIt
        ..registerSingleton<AppShortcuts>(shortcuts)
        ..registerSingleton<TranslationRepository>(repo)
        ..registerSingleton<TranslateSettings>(settings)
        ..registerSingleton<TranslatePhotoStore>(photos)
        ..registerSingleton<MediaPicker>(MediaPicker(getIt<MediaPickGuard>()))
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

    testWidgets('바로가기로 열면 도구 › 번역(키가 없으면 키 안내)', (tester) async {
      shortcuts.next = AppShortcut.translate;
      await pump(tester);

      expect(toolsSection(tester), ToolsSection.translate);
      expect(onstage(TranslatePage), isTrue);
      expect(find.text('번역하려면 물어보기에 AI 키를 연결해 주세요'), findsOneWidget);
    });

    testWidgets('다른 탭 · 얹힌 화면에서 바로가기로 복귀하면 위 화면을 닫고 번역으로', (tester) async {
      await pump(tester);
      await tapTab(tester, '기록');
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('얹힌 화면')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      shortcuts.next = AppShortcut.translate;
      resume(tester);
      await tester.pumpAndSettle();

      expect(find.text('얹힌 화면'), findsNothing);
      expect(toolsSection(tester), ToolsSection.translate);
      expect(onstage(TranslatePage), isTrue);
    });

    testWidgets('바로가기 없이 복귀하면 그대로', (tester) async {
      await pump(tester);
      await tapTab(tester, '기록');
      resume(tester);
      await tester.pumpAndSettle();
      expect(onstage(TranslatePage), isFalse);
    });
  });

  testWidgets('위젯으로 열지 않은 복귀는 탭을 그대로 둔다', (tester) async {
    await pump(tester);
    await tapTab(tester, 'AI');

    resume(tester);
    await tester.pumpAndSettle();

    expect(onstage(ChatTab), isTrue);
  });

  testWidgets('도구에서 고른 상단 탭은 다른 탭에 다녀와도 그대로다', (tester) async {
    await pump(tester);
    await tapTab(tester, '도구');
    await tapToolsTab(tester, '일정');
    await tapTab(tester, '기록');
    await tapTab(tester, '도구');

    expect(toolsSection(tester), ToolsSection.schedule);
    expect(onstage(SchedulePage), isTrue);
  });

  bool walkActive(WidgetTester tester) => tester
      .widget<WalkHomePage>(find.byType(WalkHomePage, skipOffstage: false))
      .active;

  testWidgets('걷기는 기록 › 걷기 — 기록 탭 · 걷기 상단 탭 · 덮인 라우트 없음일 때만 active', (
    tester,
  ) async {
    await pump(tester);
    await tapTab(tester, '기록');
    await tapToolsTab(tester, '걷기');
    expect(onstage(WalkHomePage), isTrue);
    expect(walkActive(tester), isTrue);

    // 위에 얹힌 라우트(걷기 설정)가 가린다.
    await openMenu(tester, 'menu-settings-walk');
    expect(walkActive(tester), isFalse);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(walkActive(tester), isTrue);

    // 하단 탭이 기록이 아니다.
    await tapTab(tester, '도구');
    expect(walkActive(tester), isFalse);
    await tapTab(tester, '기록');
    expect(walkActive(tester), isTrue);

    // 상단 탭이 걷기가 아니다.
    await tapToolsTab(tester, '일기');
    expect(walkActive(tester), isFalse);
  });

  testWidgets('일기가 잠겨 있어도 기록 › 걷기는 PIN 없이 보인다', (tester) async {
    await enableDiaryLock();
    await pump(tester);
    await tapTab(tester, '기록');
    await tapToolsTab(tester, '걷기');

    expect(onstage(WalkHomePage), isTrue);
    expect(walkActive(tester), isTrue);
    expect(find.byType(PinPad).hitTestable(), findsNothing);
  });

  testWidgets('일기 ＋ 는 기록 › 일기에서만 — 기록 › 걷기 · 도구에는 없다', (tester) async {
    await pump(tester);
    expect(find.byType(DiaryNewEntryButton), findsNothing);

    await tapTab(tester, '기록');
    expect(find.byType(DiaryNewEntryButton), findsOneWidget);

    await tapToolsTab(tester, '걷기');
    expect(find.byType(DiaryNewEntryButton), findsNothing);

    await tapToolsTab(tester, '일기');
    expect(find.byType(DiaryNewEntryButton), findsOneWidget);
  });

  testWidgets('일정 ＋ 는 도구 › 일정에서만, 일기 ＋ 와 함께 나오지 않는다', (tester) async {
    await pump(tester);
    expect(find.byType(ScheduleNewEventButton), findsNothing);

    await tapToolsTab(tester, '일정');
    expect(find.byType(ScheduleNewEventButton), findsOneWidget);
    expect(find.byType(DiaryNewEntryButton), findsNothing);

    await tapTab(tester, '기록');
    expect(find.byType(ScheduleNewEventButton), findsNothing);
    expect(find.byType(DiaryNewEntryButton), findsOneWidget);

    await tapTab(tester, '도구');
    expect(find.byType(ScheduleNewEventButton), findsOneWidget);
    await tapToolsTab(tester, '날씨');
    expect(find.byType(ScheduleNewEventButton), findsNothing);
  });

  testWidgets('주고받기 ＋ 는 도구 › 주고받기에서만 나오고 기록 적기를 연다', (tester) async {
    registerLedger();
    await pump(tester);
    expect(find.byType(GiftNewRecordButton), findsNothing);

    await tapToolsTab(tester, '주고받기');
    expect(find.byType(GiftNewRecordButton), findsOneWidget);
    expect(find.byType(ScheduleNewEventButton), findsNothing);

    await tester.tap(find.byType(GiftNewRecordButton));
    await tester.pumpAndSettle();
    expect(find.byType(EntryEditPage), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    await tapToolsTab(tester, '날씨');
    expect(find.byType(GiftNewRecordButton), findsNothing);
  });

  testWidgets('일정 ＋ — 고른 날의 기본 시작부터 1시간, 기본 알림으로 작성 화면', (tester) async {
    clock.value = DateTime(2026, 11, 25, 10, 20);
    await pump(tester);
    await tapToolsTab(tester, '일정');
    final schedule = tester
        .element(find.byType(SchedulePage))
        .read<ScheduleCubit>();

    Future<EventContent?> initial() async {
      await tester.tap(find.byType(ScheduleNewEventButton));
      await tester.pumpAndSettle();
      final content = tester
          .widget<EventEditorPage>(find.byType(EventEditorPage))
          .initial;
      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();
      expect(find.byType(EventEditorPage), findsNothing);
      return content;
    }

    var content = await initial();
    expect(content?.start, DateTime(2026, 11, 25, 11));
    expect(content?.end, DateTime(2026, 11, 25, 12));
    expect(content?.reminders, [10]);

    await schedule.selectDay(DateTime(2026, 11, 28));
    await tester.pumpAndSettle();
    content = await initial();
    expect(content?.start, DateTime(2026, 11, 28, 9));
  });

  for (final view in [ScheduleView.month, ScheduleView.list]) {
    testWidgets('일정 ＋ 가 마지막 행을 가리지 않는다(${view.name})', (tester) async {
      schedulePrefs.lastView = view;
      final now = clock.value = DateTime(2026, 11, 25, 0, 20);
      for (var i = 0; i < 12; i++) {
        scheduleRepo.stored.add(
          scheduleEvent(
            eventContent(
              title: '일정 $i',
              start: DateTime(now.year, now.month, now.day, i),
            ),
            id: '$i',
          ),
        );
      }
      await pump(tester);
      await tapToolsTab(tester, '일정');
      final scroll = find.descendant(
        of: find.byType(SchedulePage),
        matching: find.byType(CustomScrollView),
      );
      await tester.drag(scroll, const Offset(0, -5000));
      await tester.pumpAndSettle();
      final last = tester.getRect(find.widgetWithText(AppListTile, '일정 11'));
      final button = tester.getRect(
        find.byType(FloatingActionButton).hitTestable(),
      );
      expect(last.overlaps(button), isFalse);
      expect(last.bottom, lessThanOrEqualTo(button.top));
    });
  }

  testWidgets('알람 권한 배너 → 알람 설정 화면의 거부된 권한 행이 glow, 돌아오면 권한을 다시 읽는다', (
    tester,
  ) async {
    when(notification.check).thenAnswer((_) async => PermissionStatus.denied);
    await pump(tester);
    await tapTab(tester, '도구');
    expect(find.text('알람이 울리지 않을 수 있어요'), findsOneWidget);

    await tester.tap(find.text('알람이 울리지 않을 수 있어요'));
    final [denied, granted] = await peakGlows(tester, [
      permissionGlow('notification'),
      permissionGlow('exact-alarm'),
    ]);
    await tester.pumpAndSettle();
    expect(find.byType(AlarmSettingsPage), findsOneWidget);
    expect(
      tester
          .widget<AlarmSettingsPage>(find.byType(AlarmSettingsPage))
          .highlightPermissions,
      isTrue,
    );
    expect(denied, greaterThan(0));
    expect(granted, 0);
    expect(find.text('허용 필요 ›'), findsOneWidget);

    // 알람 설정 화면에서 시스템 설정으로 나가 알림을 허용하고 돌아왔다.
    when(notification.check).thenAnswer((_) async => PermissionStatus.granted);
    clearInteractions(alarms);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    verifyInOrder([alarms.sync, alarms.list]);
    expect(onstage(AlarmListPage), isTrue);
    expect(find.text('알람이 울리지 않을 수 있어요'), findsNothing);
  });

  testWidgets('알람 설정 화면을 연 채 복귀하면 권한 행을 다시 읽는다', (tester) async {
    when(notification.check).thenAnswer((_) async => PermissionStatus.denied);
    await pump(tester);
    await tapTab(tester, '도구');
    await openMenu(tester, 'menu-settings-alarm');
    expect(find.text('허용 필요 ›'), findsOneWidget);

    // 시스템 설정에서 알림을 허용하고 돌아왔다.
    when(notification.check).thenAnswer((_) async => PermissionStatus.granted);
    resume(tester);
    await tester.pumpAndSettle();

    expect(find.text('허용 필요 ›'), findsNothing);
    expect(find.text('허용됨'), findsNWidgets(3));
  });

  testWidgets('알람 설정 화면: 출처 · 캘린더 권한을 읽고, 시스템 설정에서 허용하고 돌아오면 다시 읽는다', (
    tester,
  ) async {
    await pump(tester);
    await tapTab(tester, '도구');
    await openMenu(tester, 'menu-settings-alarm');
    expect(find.text('내장 표 2026–2027'), findsOneWidget);
    expect(find.text('캘린더 허용 필요 ›'), findsOneWidget);
    clearInteractions(alarms);

    when(
      calendarAccess.check,
    ).thenAnswer((_) async => PermissionStatus.granted);
    when(() => holidays.refresh(force: true)).thenAnswer((_) async {
      calendar.source = const HolidaySource.device(calendarName: '대한민국의 휴일');
    });
    resume(tester);
    await tester.pumpAndSettle();

    expect(find.text('폰 캘린더: 대한민국의 휴일'), findsOneWidget);
    expect(find.text('캘린더 허용됨'), findsOneWidget);
    verify(() => holidays.refresh(force: true)).called(1);
  });

  testWidgets('시작 시 sync 가 끝난 뒤 목록을 읽는다', (tester) async {
    final syncing = Completer<void>();
    when(alarms.sync).thenAnswer((_) => syncing.future);
    await pump(tester);
    // sync 가 끝나기 전에 읽은 목록(첫 화면용)은 지난 1회성이 아직 켜진 목록일 수 있다.
    clearInteractions(alarms);

    syncing.complete();
    await tester.pumpAndSettle();

    verify(alarms.list).called(1);
  });

  testWidgets('예약 동기화가 실패해도 목록은 읽는다', (tester) async {
    await pump(tester);
    clearInteractions(alarms);
    when(alarms.sync).thenThrow(Exception('scheduler'));

    resume(tester);
    await tester.pumpAndSettle();

    verifyInOrder([alarms.sync, alarms.list]);
  });

  testWidgets('시작할 때 예약 동기화가 실패해도 목록 탭은 빈 목록을 보인다', (tester) async {
    when(alarms.sync).thenThrow(Exception('scheduler'));
    await pump(tester);

    await tapTab(tester, '도구');

    expect(find.text('알람이 없어요'), findsOneWidget);
  });

  /// 네이티브(시간대 변경 수신기)가 메인 엔진에 `resync` 를 부른 것처럼 보낸다. 응답 봉투를 돌려준다.
  Future<ByteData?> platformResync(WidgetTester tester) {
    const codec = StandardMethodCodec();
    final reply = Completer<ByteData?>();
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'walk/background',
      codec.encodeMethodCall(const MethodCall('resync')),
      reply.complete,
    );
    return reply.future;
  }

  testWidgets('네이티브가 resync 를 부르면 예약을 새 시간대로 다시 건 뒤 목록을 다시 읽고 응답한다', (
    tester,
  ) async {
    await pump(tester);
    clearInteractions(alarms);

    final reply = platformResync(tester);
    await tester.pumpAndSettle();

    verifyInOrder([alarms.timeZoneChanged, alarms.list]);
    final envelope = await reply;
    expect(envelope, isNotNull);
    expect(const StandardMethodCodec().decodeEnvelope(envelope!), isNull);
  });

  testWidgets('시작 · resync 때 공휴일 캐시를 먼저 새로 읽고(하루 한 번은 캐시가 판단) 예약을 채운다', (
    tester,
  ) async {
    await pump(tester);
    verifyInOrder([() => holidays.refresh(), alarms.sync]);
    clearInteractions(holidays);
    clearInteractions(alarms);

    final reply = platformResync(tester);
    await tester.pumpAndSettle();

    verifyInOrder([() => holidays.refresh(), alarms.timeZoneChanged]);
    expect(await reply, isNotNull);
  });

  testWidgets('공휴일 캐시 읽기가 실패해도 예약을 채운다', (tester) async {
    when(() => holidays.refresh()).thenThrow(Exception('calendar'));
    await pump(tester);
    verify(alarms.sync).called(1);
  });

  testWidgets('resync 중 동기화가 실패해도 목록을 읽고 응답한다', (tester) async {
    await pump(tester);
    clearInteractions(alarms);
    when(alarms.timeZoneChanged).thenThrow(Exception('scheduler'));

    final reply = platformResync(tester);
    await tester.pumpAndSettle();

    verifyInOrder([alarms.timeZoneChanged, alarms.list]);
    expect(await reply, isNotNull);
  });

  testWidgets('셸이 사라지면 resync 핸들러를 걷는다', (tester) async {
    await pump(tester);
    await tester.pumpWidget(const SizedBox());
    clearInteractions(alarms);

    final reply = platformResync(tester);
    await tester.pump();

    expect(await reply, isNull);
    verifyNever(alarms.timeZoneChanged);
  });

  group('일정 알림', () {
    final day = DateTime(2026, 11, 26);

    void addEvent(String id) => scheduleRepo.stored.add(
      scheduleEvent(
        eventContent(
          title: id,
          start: DateTime(2026, 11, 26, 9),
        ).copyWith(reminders: [10]),
        id: id,
      ),
    );
    void tapNotification(String id) =>
        schedule.reminders.open = (eventId: id, day: day);
    NavigatorState navigator(WidgetTester tester) =>
        tester.state<NavigatorState>(find.byType(Navigator).first);
    Finder detail(String id) => find.descendant(
      of: find.byType(EventDetailPage),
      matching: find.text(id),
    );
    Future<void> comeBack(WidgetTester tester) async {
      resume(tester);
      await tester.pumpAndSettle();
    }

    setUp(() => clock.value = DateTime(2026, 11, 25, 10));

    group('맞추기', () {
      testWidgets('시작 · 복귀할 때 알람 sync 가 끝난 뒤', (tester) async {
        final gate = Completer<void>();
        when(alarms.sync).thenAnswer((_) => gate.future);
        addEvent('a');
        await pump(tester);
        expect(schedule.syncs, 0);

        gate.complete();
        await tester.pumpAndSettle();
        expect(schedule.syncs, 1);
        expect(schedule.reminders.plans.single.future.single.eventId, 'a');

        await comeBack(tester);
        expect(schedule.syncs, 2);
      });

      testWidgets('얹힌 것이 닫힐 때는 맞추지 않는다 — 알람과 권한 띠는 다시 본다', (tester) async {
        addEvent('a');
        await pump(tester);
        expect(schedule.reminders.plans, hasLength(1));
        clearInteractions(alarms);
        clearInteractions(notification);

        for (final open in <Future<Object?> Function(BuildContext)>[
          (c) => Navigator.of(
            c,
          ).push<void>(MaterialPageRoute(builder: (_) => const Scaffold())),
          (c) => showDialog<void>(context: c, builder: (_) => const Text('창')),
        ]) {
          final nav = navigator(tester);
          unawaited(open(nav.context));
          await tester.pumpAndSettle();
          nav.pop();
          await tester.pumpAndSettle();
        }
        expect(schedule.syncs, 1);
        expect(schedule.reminders.plans, hasLength(1));
        verify(alarms.sync).called(2);
        verify(notification.check).called(greaterThanOrEqualTo(2));

        await comeBack(tester);
        expect(schedule.reminders.plans, hasLength(2));
      });

      testWidgets('알람 sync 가 실패해도 일정은 맞춘다', (tester) async {
        when(alarms.sync).thenThrow(Exception('scheduler'));
        await pump(tester);
        expect(schedule.syncs, 1);
      });

      testWidgets('timeZoneChanged resyncs schedule after alarms', (
        tester,
      ) async {
        await pump(tester);
        final before = schedule.syncs;
        final gate = Completer<void>();
        when(alarms.timeZoneChanged).thenAnswer((_) => gate.future);

        final reply = platformResync(tester);
        await tester.pump();
        expect(schedule.syncs, before);
        gate.complete();
        await tester.pumpAndSettle();
        expect(schedule.syncs, before + 1);
        expect(await reply, isNotNull);
      });

      testWidgets('resync 중 일정이 실패해도 알람 목록을 읽고 응답한다', (tester) async {
        await pump(tester);
        clearInteractions(alarms);
        schedule.syncFailure = Exception('not_armed');

        final reply = platformResync(tester);
        await tester.pumpAndSettle();

        verifyInOrder([alarms.timeZoneChanged, alarms.list]);
        final envelope = await reply;
        expect(const StandardMethodCodec().decodeEnvelope(envelope!), isNull);
      });

      testWidgets('resync 는 일정까지 맞춘 뒤에 응답한다(먼저 답하면 프로세스가 멈출 수 있다)', (
        tester,
      ) async {
        await pump(tester);
        final gate = schedule.reminders.gate = Completer<void>();
        var replied = false;
        unawaited(platformResync(tester).then((_) => replied = true));
        await tester.pump();
        await tester.pump();
        expect(replied, isFalse);
        gate.complete();
        await tester.pumpAndSettle();
        expect(replied, isTrue);
      });
    });

    group('눌러 열기', () {
      testWidgets('앱이 꺼져 있었으면 — 시작하며 도구 › 일정 + 상세', (tester) async {
        addEvent('회의');
        tapNotification('회의');
        await pump(tester);
        expect(detail('회의'), findsOneWidget);

        navigator(tester).pop();
        await tester.pumpAndSettle();
        expect(onstage(SchedulePage), isTrue);
        expect(toolsSection(tester), ToolsSection.schedule);
        expect(find.byType(EventDetailPage), findsNothing);
      });

      testWidgets('다른 탭을 보던 중이면 탭을 바꾸고 상세', (tester) async {
        addEvent('회의');
        await pump(tester);
        await tapTab(tester, 'AI');
        tapNotification('회의');
        await comeBack(tester);
        expect(detail('회의'), findsOneWidget);

        navigator(tester).pop();
        await tester.pumpAndSettle();
        expect(onstage(SchedulePage), isTrue);
      });

      testWidgets('한 번 누르면 한 번만 — 복귀를 또 해도, 닫은 뒤에도 다시 열지 않는다', (tester) async {
        addEvent('회의');
        tapNotification('회의');
        await pump(tester);
        await comeBack(tester);
        await comeBack(tester);
        expect(
          find.byType(EventDetailPage, skipOffstage: false),
          findsOneWidget,
        );
        navigator(tester).pop();
        await tester.pumpAndSettle();
        await comeBack(tester);
        expect(find.byType(EventDetailPage), findsNothing);
      });

      testWidgets('얹힌 화면은 걷지 않고 그 위에 상세 — 탭은 아래에서 바뀐다', (tester) async {
        addEvent('회의');
        await pump(tester);
        await tapTab(tester, '기록');
        unawaited(
          navigator(tester).push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('얹힌 화면')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // 시트가 열려 있어도 그대로 둔다.
        unawaited(
          showAppSheet<void>(
            context: tester.element(find.text('얹힌 화면')),
            builder: (_) => const AppSheetScaffold(title: '시트', children: []),
          ),
        );
        await tester.pumpAndSettle();
        tapNotification('회의');
        await comeBack(tester);
        expect(detail('회의'), findsOneWidget);

        navigator(tester).pop();
        await tester.pumpAndSettle();
        expect(find.text('시트'), findsOneWidget);
        navigator(tester).pop();
        await tester.pumpAndSettle();
        expect(find.text('얹힌 화면'), findsOneWidget);
        navigator(tester).pop();
        await tester.pumpAndSettle();
        expect(onstage(SchedulePage), isTrue);
      });

      testWidgets('저장하지 않은 알람 편집이 살아 있다', (tester) async {
        addEvent('회의');
        await pump(tester);
        unawaited(
          navigator(tester).push(
            MaterialPageRoute<void>(
              builder: (_) => AlarmEditPage(
                initial: Alarm.draft().copyWith(repeat: const {Weekday.mon}),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('화'));
        await tester.enterText(find.byType(TextField).first, '아직 안 적은 알람');
        await tester.pumpAndSettle();
        final before = tester.state(find.byType(AlarmEditPage));

        tapNotification('회의');
        await comeBack(tester);
        expect(detail('회의'), findsOneWidget);
        navigator(tester).pop();
        await tester.pumpAndSettle();

        expect(tester.state(find.byType(AlarmEditPage)), same(before));
        expect(find.text('아직 안 적은 알람'), findsOneWidget);
      });

      testWidgets('지워진 일정이면 탭만 바꾸고 알린다 — 얹힌 화면은 그대로', (tester) async {
        await pump(tester);
        await tapTab(tester, '기록');
        unawaited(
          navigator(tester).push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('얹힌 화면')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        tapNotification('없음');
        await comeBack(tester);
        expect(find.text('지워진 일정이에요'), findsOneWidget);
        expect(find.byType(EventDetailPage), findsNothing);
        expect(find.text('얹힌 화면'), findsOneWidget);

        navigator(tester).pop();
        await tester.pumpAndSettle();
        expect(onstage(SchedulePage), isTrue);
      });

      testWidgets('꺼져 있던 앱에서 지워진 일정이어도 안내가 보인다', (tester) async {
        tapNotification('없음');
        await pump(tester);
        expect(onstage(SchedulePage), isTrue);
        expect(find.text('지워진 일정이에요'), findsOneWidget);
      });

      testWidgets('휴지통의 일정도 지워진 일정이다', (tester) async {
        scheduleRepo.stored.add(
          scheduleEvent(
            eventContent(start: DateTime(2026, 11, 26, 9)),
            id: 'trashed',
            deletedAt: DateTime(2026, 11, 24),
          ),
        );
        tapNotification('trashed');
        await pump(tester);
        expect(find.text('지워진 일정이에요'), findsOneWidget);
      });

      testWidgets('일정을 읽지 못하면 상세가 다시 시도를 보인다', (tester) async {
        addEvent('회의');
        tapNotification('회의');
        scheduleRepo.failure = Exception('db');
        await pump(tester);
        expect(find.byType(EventDetailPage), findsOneWidget);
        expect(find.text('지워진 일정이에요'), findsNothing);
      });

      testWidgets('알람 일이 오래 걸려도 기다리지 않고 연다', (tester) async {
        final gate = Completer<void>();
        when(alarms.sync).thenAnswer((_) => gate.future);
        addEvent('회의');
        tapNotification('회의');
        await pump(tester);
        expect(detail('회의'), findsOneWidget);
        gate.complete();
        await tester.pumpAndSettle();
      });

      group('알람이 울리는 동안', () {
        late StreamController<Set<int>> ringing;
        late AlarmRingListener listener;

        /// 앱(`WalkApp`)처럼 울림 화면을 띄우고 걷는다.
        void listen(WidgetTester tester) {
          ringing = StreamController<Set<int>>();
          final key = GlobalKey<NavigatorState>();
          navigatorKey = key;
          listener = AlarmRingListener(
            navigatorKey: key,
            ringing: ringing.stream,
            screen: ringScreen,
            routeFor: (id) => MaterialPageRoute<void>(
              builder: (_) => PopScope(
                canPop: false,
                child: Scaffold(body: Text('울림 $id')),
              ),
            ),
          )..start();
          addTearDown(listener.dispose);
          addTearDown(ringing.close);
        }

        Future<void> ring(WidgetTester tester, Set<int> ids) async {
          ringing.add(ids);
          await tester.pumpAndSettle();
        }

        Finder ringPage(int id) => find.text('울림 $id').hitTestable();
        Finder details() => find.byType(EventDetailPage, skipOffstage: false);

        testWidgets('누르면 들고 있다가 끝나면 한 번 연다', (tester) async {
          addEvent('회의');
          listen(tester);
          await pump(tester);
          await ring(tester, {1});
          tapNotification('회의');
          await comeBack(tester);
          await comeBack(tester);
          expect(ringPage(1), findsOneWidget);
          expect(details(), findsNothing);

          await ring(tester, {});
          expect(detail('회의'), findsOneWidget);
          navigator(tester).pop();
          await tester.pumpAndSettle();
          expect(onstage(SchedulePage), isTrue);
          await comeBack(tester);
          expect(details(), findsNothing);
        });

        testWidgets('울림 화면이 스스로 닫혀도(끄기 · 미루기) 연다', (tester) async {
          addEvent('회의');
          listen(tester);
          await pump(tester);
          await ring(tester, {1});
          tapNotification('회의');
          await comeBack(tester);

          navigator(tester).pop();
          await tester.pumpAndSettle();
          expect(detail('회의'), findsOneWidget);
          await ring(tester, {});
          expect(details(), findsOneWidget);
        });

        testWidgets('꺼진 앱에서 누른 뒤 시작하며 울려도 덮지 않는다', (tester) async {
          addEvent('회의');
          listen(tester);
          // 첫 프레임 전에 울림이 온다.
          ringing.add({1});
          tapNotification('회의');
          await pump(tester);
          expect(ringPage(1), findsOneWidget);
          expect(details(), findsNothing);
          await ring(tester, {});
          expect(detail('회의'), findsOneWidget);
        });

        testWidgets('누른 일정을 읽는 사이 울리기 시작하면 들고 있다', (tester) async {
          addEvent('회의');
          listen(tester);
          await pump(tester);
          final gate = scheduleRepo.eventGate = Completer<void>();
          tapNotification('회의');
          resume(tester);
          await tester.pump();
          await ring(tester, {1});
          gate.complete();
          await tester.pumpAndSettle();
          expect(ringPage(1), findsOneWidget);
          expect(details(), findsNothing);
          await ring(tester, {});
          expect(details(), findsOneWidget);
        });

        testWidgets('이미 연 상세 위에 울리면 울림이 위다 — 끝나도 다시 열지 않는다', (tester) async {
          addEvent('회의');
          listen(tester);
          tapNotification('회의');
          await pump(tester);
          expect(detail('회의'), findsOneWidget);
          await ring(tester, {1});
          expect(ringPage(1), findsOneWidget);
          await ring(tester, {});
          expect(details(), findsOneWidget);
        });

        testWidgets('더 새로 누른 것이 이긴다', (tester) async {
          addEvent('회의');
          addEvent('저녁');
          listen(tester);
          await pump(tester);
          await ring(tester, {1});
          tapNotification('회의');
          await comeBack(tester);
          tapNotification('저녁');
          await comeBack(tester);
          await ring(tester, {});
          expect(detail('저녁'), findsOneWidget);
          expect(details(), findsOneWidget);
        });

        testWidgets('여러 알람이면 모두 끝난 뒤', (tester) async {
          addEvent('회의');
          listen(tester);
          await pump(tester);
          await ring(tester, {1});
          await ring(tester, {1, 2});
          tapNotification('회의');
          await comeBack(tester);
          await ring(tester, {1});
          expect(details(), findsNothing);
          await ring(tester, {});
          expect(details(), findsOneWidget);
        });

        testWidgets('사이에 다른 화면이 얹혀 있어도 울림이 끝나면 연다', (tester) async {
          addEvent('회의');
          listen(tester);
          await pump(tester);
          unawaited(
            navigator(tester).push(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: Text('얹힌 화면')),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await ring(tester, {1});
          tapNotification('회의');
          await comeBack(tester);
          expect(details(), findsNothing);
          await ring(tester, {});
          expect(detail('회의'), findsOneWidget);
          navigator(tester).pop();
          await tester.pumpAndSettle();
          expect(find.text('얹힌 화면'), findsOneWidget);
        });

        testWidgets('울리는 동안 지워진 일정이면 끝난 뒤 알린다', (tester) async {
          listen(tester);
          await pump(tester);
          await ring(tester, {1});
          tapNotification('없음');
          await comeBack(tester);
          expect(find.text('지워진 일정이에요'), findsNothing);
          await ring(tester, {});
          expect(find.text('지워진 일정이에요'), findsOneWidget);
        });
      });

      testWidgets('읽기에 실패해도 시작은 그대로다', (tester) async {
        schedule.reminders.openFailure = PlatformException(code: 'failed');
        await pump(tester);
        expect(onstage(AlarmListPage), isTrue);
        verify(alarms.sync).called(1);
        expect(tester.takeException(), isNull);
      });
    });
  });

  /// 네이티브(미리 알림 액션 수신기)가 메인 엔진에 `reminderAction` 을 부른 것처럼 보낸다.
  Future<ByteData?> platformReminderAction(WidgetTester tester, int packageId) {
    const codec = StandardMethodCodec();
    final reply = Completer<ByteData?>();
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'walk/background',
      codec.encodeMethodCall(
        MethodCall('reminderAction', {
          'action': 'skip',
          'packageId': packageId,
        }),
      ),
      reply.complete,
    );
    return reply.future;
  }

  testWidgets('네이티브가 reminderAction 을 부르면 그 회차를 건너뛰고 목록을 다시 읽은 뒤 true 로 응답한다', (
    tester,
  ) async {
    when(() => alarms.skipOccurrence(any())).thenAnswer((_) async {});
    await pump(tester);
    clearInteractions(alarms);

    final reply = platformReminderAction(tester, 1203);
    await tester.pumpAndSettle();

    verifyInOrder([() => alarms.skipOccurrence(1203), alarms.list]);
    final envelope = await reply;
    expect(const StandardMethodCodec().decodeEnvelope(envelope!), isTrue);
  });

  testWidgets('reminderAction 의 건너뛰기가 실패하면 목록은 읽고 false 로 응답한다(알림을 남긴다)', (
    tester,
  ) async {
    when(() => alarms.skipOccurrence(any())).thenThrow(Exception('scheduler'));
    await pump(tester);
    clearInteractions(alarms);

    final reply = platformReminderAction(tester, 1203);
    await tester.pumpAndSettle();

    verify(alarms.list).called(1);
    final envelope = await reply;
    expect(const StandardMethodCodec().decodeEnvelope(envelope!), isFalse);
  });

  testWidgets('걸음 목표를 낮춰 달성해도 걷기를 열 때 한 번만 축하한다', (tester) async {
    final settings = memorySettings;
    when(walk.access).thenAnswer((_) async => HealthAccess.granted);
    when(walk.today).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 6240)),
    );
    when(
      () => walk.period(any(), any()),
    ).thenAnswer((_) async => const Err(Failure.unknown()));
    var celebrations = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate' &&
            call.arguments == 'HapticFeedbackType.mediumImpact') {
          celebrations++;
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
    final goal = await pump(tester, settings: settings);
    // 설정 탭 › 걷기 설정 — 걷기 화면은 가려져 있다.
    await tapTab(tester, '설정');
    await tester.tap(find.byKey(const Key('settings-open-walk')));
    await tester.pumpAndSettle();
    expect(find.byType(WalkSettingsPage), findsOneWidget);

    // 걷기 설정의 목표 시트가 고른 값을 반영한 것과 같다.
    await goal.select(6000);
    await tester.pumpAndSettle();

    expect(celebrations, 0);
    expect(settings.value.goalCelebratedOn, isNull);
    expect(settings.value.stepGoal, 6000);

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.pop();
    await tester.pumpAndSettle();
    expect(celebrations, 0);
    await tapTab(tester, '기록');
    await tapToolsTab(tester, '걷기');

    expect(celebrations, 1);
    expect(settings.value.goalCelebratedOn, DateTime(2026, 9, 23));
    expect(settings.value.stepGoal, 6000);
  });

  testWidgets('기록 › 걷기 ⋮ › 걷기 설정에서 목표를 낮춰 달성하면 돌아왔을 때 한 번 축하한다', (
    tester,
  ) async {
    final settings = memorySettings;
    when(walk.access).thenAnswer((_) async => HealthAccess.granted);
    when(walk.today).thenAnswer(
      (_) async => Ok(DailyActivity(date: DateTime(2026, 9, 23), steps: 6240)),
    );
    when(
      () => walk.period(any(), any()),
    ).thenAnswer((_) async => const Err(Failure.unknown()));
    var celebrations = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate' &&
            call.arguments == 'HapticFeedbackType.mediumImpact') {
          celebrations++;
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
    final goal = await pump(tester, settings: settings);
    // 걷기 화면을 보고 있다 — 아직 목표에 못 미친다.
    await tapTab(tester, '기록');
    await tapToolsTab(tester, '걷기');
    expect(celebrations, 0);

    // 그 화면 ⋮ › 걷기 설정 — 셸 위에 얹혀 걷기 화면을 가린다.
    await openMenu(tester, 'menu-settings-walk');
    expect(find.byType(WalkSettingsPage), findsOneWidget);

    // 걷기 설정의 목표 시트가 고른 값을 반영한 것과 같다.
    await goal.select(6000);
    await tester.pumpAndSettle();

    expect(celebrations, 0);
    expect(settings.value.goalCelebratedOn, isNull);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    expect(celebrations, 1);
    expect(settings.value.goalCelebratedOn, DateTime(2026, 9, 23));
  });

  group('헤드리스 작업 기다리기(awaitIdle)', () {
    late List<String> calls;
    late Completer<void> idle;

    void answerAwaitIdle(WidgetTester tester, {bool never = false}) {
      calls = [];
      idle = Completer<void>();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        backgroundChannel,
        (call) async {
          calls.add(call.method);
          if (call.method == 'awaitIdle') {
            if (never) return Completer<Object?>().future;
            await idle.future;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          backgroundChannel,
          null,
        ),
      );
    }

    testWidgets('시작 sync 는 네이티브가 헤드리스 작업이 끝났다고 답한 뒤에 한다', (tester) async {
      answerAwaitIdle(tester);
      await pump(tester);

      expect(calls, ['awaitIdle']);
      verifyNever(alarms.sync);
      verifyNever(() => holidays.refresh());

      idle.complete();
      await tester.pumpAndSettle();

      verifyInOrder([() => holidays.refresh(), alarms.sync, alarms.list]);
    });

    testWidgets('복귀 sync 도 awaitIdle 응답 뒤에 한다', (tester) async {
      answerAwaitIdle(tester);
      idle.complete();
      await pump(tester);
      clearInteractions(alarms);
      idle = Completer<void>();

      resume(tester);
      await tester.pumpAndSettle();
      expect(calls, ['awaitIdle', 'awaitIdle']);
      verifyNever(alarms.sync);

      idle.complete();
      await tester.pumpAndSettle();
      verify(alarms.sync).called(1);
    });

    testWidgets('응답이 없으면 시간 한도(backgroundIdleTimeout) 뒤 그냥 sync 한다', (
      tester,
    ) async {
      answerAwaitIdle(tester, never: true);
      final start = tester.binding.clock.now();
      final syncedAfter = <Duration>[];
      when(alarms.sync).thenAnswer((_) async {
        syncedAfter.add(tester.binding.clock.now().difference(start));
      });
      await pump(tester);
      await tester.pump(backgroundIdleTimeout);
      await tester.pumpAndSettle();

      expect(syncedAfter, hasLength(1));
      expect(syncedAfter.single, greaterThanOrEqualTo(backgroundIdleTimeout));
    });

    testWidgets('네이티브 resync 는 awaitIdle 을 묻지 않는다(디스패처가 그 일을 돌리는 중이다)', (
      tester,
    ) async {
      answerAwaitIdle(tester);
      idle.complete();
      await pump(tester);
      calls.clear();

      final reply = platformResync(tester);
      await tester.pumpAndSettle();

      expect(calls, isEmpty);
      expect(await reply, isNotNull);
    });
  });

  group('지도 상단 탭', () {
    late _MockMapView mapView;
    late _MockRecorder recorder;

    setUp(() {
      mapView = _MockMapView();
      recorder = _MockRecorder();
      final access = _MockAlwaysAccess();
      final prefs = _MockLocationPrefs();
      whenListen(
        mapView,
        const Stream<MapViewState>.empty(),
        initialState: MapViewState.empty(MapPeriod.day(DateTime(2026, 10, 10))),
      );
      when(mapView.refresh).thenAnswer((_) async {});
      when(() => mapView.show(any())).thenAnswer((_) async {});
      when(
        () => recorder.status(),
      ).thenAnswer((_) async => const RecorderStatus.off());
      when(access.check).thenAnswer((_) async => AlwaysAccess.denied);
      when(access.hasActivityRecognition).thenAnswer((_) async => false);
      when(access.hasNotification).thenAnswer((_) async => false);
      when(() => prefs.retention).thenReturn(RecordRetention.never);
      final locations = _MockLocationRepository();
      when(locations.hasAnyPoint).thenAnswer((_) async => true);
      getIt
        ..unregister<LocationRecorder>()
        ..unregister<BackgroundLocationAccess>()
        ..unregister<LocationPreferences>()
        ..unregister<LocationRepository>();
      getIt
        ..registerFactory<MapViewCubit>(() => mapView)
        ..registerSingleton<LocationRecorder>(recorder)
        ..registerSingleton<BackgroundLocationAccess>(access)
        ..registerSingleton<LocationPreferences>(prefs)
        ..registerSingleton<LocationRepository>(locations)
        ..registerFactory<TileProvider>(StubTileProvider.new)
        ..registerSingleton<MapStyleCubit>(
          MapStyleCubit(FakeMapStylePreferences()),
          dispose: (c) => c.close(),
        );
    });

    testWidgets('지도를 보던 중 복귀하면 기록 상태와 지도를 다시 읽는다', (tester) async {
      await pump(tester);
      await tapTab(tester, '기록');
      await tapToolsTab(tester, '지도');
      expect(onstage(MapTab), isTrue);
      clearInteractions(mapView);
      clearInteractions(recorder);

      resume(tester);
      await tester.pumpAndSettle();

      verify(mapView.refresh).called(1);
      verify(() => recorder.status()).called(1);
    });

    /// 기록 › 일기에서 잠금을 푼 뒤 기록 › 지도로 간다.
    Future<void> openMapUnlocked(WidgetTester tester) async {
      await enableDiaryLock();
      await pump(tester);
      await tapTab(tester, '기록');
      for (final d in '1234'.split('')) {
        await tester.tap(find.widgetWithText(TextButton, d));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      await tapTab(tester, '기록');
      await tapToolsTab(tester, '지도');
    }

    /// 백그라운드에 오래 있다 돌아와 다시 잠근다.
    Future<void> relockByBackground(WidgetTester tester) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      clock.advance(const Duration(minutes: 2));
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('스토리 고르기를 연 채 다시 잠기면 시트가 닫힌다', (tester) async {
      await openMapUnlocked(tester);
      // 기간은 지도 위 알약 → 기간 시트에서 고른다(2026-12-06).
      await tester.tap(find.byKey(const Key('map-period-label')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map-period-story')));
      await tester.pumpAndSettle();
      expect(find.byType(StoryPickerSheet), findsOneWidget);

      await relockByBackground(tester);

      expect(find.byType(StoryPickerSheet, skipOffstage: false), findsNothing);
      expect(find.byType(PinPad).hitTestable(), findsOneWidget);
    });

    testWidgets('지도 ⋮ 를 연 채 다시 잠기면 메뉴가 닫힌다', (tester) async {
      await openMapUnlocked(tester);
      await tester.tap(find.byIcon(Icons.more_vert).hitTestable());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu-settings-map')), findsOneWidget);

      await relockByBackground(tester);

      expect(find.byKey(const Key('menu-settings-map')), findsNothing);
      expect(find.byKey(const Key('menu-settings-app')), findsNothing);
    });

    testWidgets('지도 설정에서 돌아오면 기록 상태와 지도를 다시 읽는다', (tester) async {
      await pump(tester);
      await tapTab(tester, '기록');
      await tapToolsTab(tester, '지도');
      await openMenu(tester, 'menu-settings-map');
      expect(find.byType(MapSettingsPage), findsOneWidget);
      clearInteractions(mapView);
      clearInteractions(recorder);

      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      expect(onstage(MapTab), isTrue);
      verify(mapView.refresh).called(1);
      verify(() => recorder.status()).called(1);
    });

    final trip = Story(
      id: 'jeju',
      title: '제주 여행',
      status: StoryStatus.open,
      startedAt: DateTime(2026, 10, 6),
      createdAt: DateTime(2026, 10, 6),
    );

    testWidgets('스토리 뷰어의 지도 요청이 오면 기록 › 지도로 가서 그 스토리를 읽는다', (tester) async {
      await pump(tester);
      expect(onstage(MapTab), isFalse);

      getIt<MapOpenRequests>().open(trip);
      await tester.pumpAndSettle();

      expect(onstage(MapTab), isTrue);
      verify(() => mapView.show(MapPeriod.story(trip))).called(1);
    });

    testWidgets('셸 위에 얹힌 화면(스토리 페이지 등)에서 온 요청이면 그 화면을 닫고 지도를 보인다', (
      tester,
    ) async {
      await pump(tester);
      // 스토리 페이지 → 뷰어 순서로 얹혔다. 뷰어는 스스로 닫고 요청한다.
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('스토리 페이지')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('스토리 페이지'), findsOneWidget);

      getIt<MapOpenRequests>().open(trip);
      await tester.pumpAndSettle();

      expect(find.text('스토리 페이지'), findsNothing);
      expect(onstage(MapTab), isTrue);
      verify(() => mapView.show(MapPeriod.story(trip))).called(1);
    });

    testWidgets('잠겨 있어도 기록 › 지도로 옮겨 가고 PIN 을 묻는다', (tester) async {
      await enableDiaryLock();
      await pump(tester);

      getIt<MapOpenRequests>().open(trip);
      await tester.pumpAndSettle();

      expect(find.byType(PinPad).hitTestable(), findsOneWidget);
      verify(() => mapView.show(MapPeriod.story(trip))).called(1);
    });

    testWidgets('일기 상단 탭을 보던 중 복귀하면 지도는 읽지 않는다', (tester) async {
      await pump(tester);
      await tapTab(tester, '기록');
      await tapToolsTab(tester, '지도');
      await tapToolsTab(tester, '일기');
      clearInteractions(mapView);

      resume(tester);
      await tester.pumpAndSettle();

      verifyNever(mapView.refresh);
    });
  });

  group('날씨 상단 탭', () {
    testWidgets('도구 상단 탭은 알람 · 일정 · 날씨 · 번역 · 주고받기', (tester) async {
      await pump(tester);
      final labels = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(TopTabs),
              matching: find.byType(Text),
            ),
          )
          .map((t) => t.data)
          .toList();
      expect(labels, ['알람', '일정', '날씨', '번역', '주고받기']);
    });

    testWidgets('날씨 상단 탭을 누르면 WeatherPage 가 보이고 shown 이 불린다', (tester) async {
      await pump(tester);
      verifyNever(weather.shown);

      await tapToolsTab(tester, '날씨');

      expect(onstage(WeatherPage), isTrue);
      expect(toolsSection(tester), ToolsSection.weather);
      verify(weather.shown).called(1);
    });

    testWidgets('날씨 탭은 ⋮ 가 없다', (tester) async {
      await pump(tester);
      await tapToolsTab(tester, '날씨');

      expect(find.byIcon(Icons.more_vert).hitTestable(), findsNothing);
    });

    testWidgets('날씨를 보던 중 복귀하면 resumed 를 부른다', (tester) async {
      await pump(tester);
      await tapToolsTab(tester, '날씨');

      resume(tester);
      await tester.pumpAndSettle();

      verify(weather.resumed).called(1);
    });

    testWidgets('시스템 창이 닫혀 inactive → resumed 만 오면 부르지 않는다', (tester) async {
      await pump(tester);
      await tapToolsTab(tester, '날씨');
      clearInteractions(weather);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      verifyNever(weather.resumed);
    });

    testWidgets('백그라운드(hidden)를 거쳐 복귀하면 한 번만 부른다', (tester) async {
      await pump(tester);
      await tapToolsTab(tester, '날씨');

      resume(tester);
      await tester.pumpAndSettle();
      // 이어진 inactive → resumed 는 hidden 을 거치지 않았으니 부르지 않는다.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      verify(weather.resumed).called(1);
    });

    testWidgets('다른 상단 탭을 보던 중 복귀하면 부르지 않는다', (tester) async {
      await pump(tester);
      await tapToolsTab(tester, '날씨');
      await tapToolsTab(tester, '알람');

      resume(tester);
      await tester.pumpAndSettle();

      verifyNever(weather.resumed);
    });
  });

  group('자동 기억 알림 · 실행(2026-12-16)', () {
    late _MockAutoMemory auto;
    late MemoryNotices notices;
    late MemoryWikiRepository memoryWiki;
    final canRuns = <bool Function()>[];

    setUp(() async {
      canRuns.clear();
      auto = _MockAutoMemory();
      when(() => auto.onAppActive(canRun: any(named: 'canRun'))).thenAnswer((
        invocation,
      ) async {
        canRuns.add(invocation.namedArguments[#canRun] as bool Function());
      });
      notices = MemoryNotices();
      memoryWiki = MemoryWikiRepository([wikiNote(1, title: '카페 취향')]);
      await getIt.unregister<WikiRepository>();
      getIt
        ..registerSingleton<WikiRepository>(memoryWiki)
        ..registerSingleton<AutoMemory>(auto)
        ..registerSingleton<MemoryNotices>(notices)
        ..registerSingleton<ChatOpenRequests>(ChatOpenRequests());
      when(() => getIt<ChatSession>().busy).thenReturn(false);
      when(() => getIt<ChatSession>().target).thenReturn(null);
    });
    tearDown(() => memoryWiki.close());

    testWidgets('시작할 때 일기 자동 기억 · 취향 프로필을 부르고, 잠기면 canRun 이 false', (
      tester,
    ) async {
      await enableDiaryLock();
      await pump(tester);

      verify(() => auto.onAppActive(canRun: any(named: 'canRun'))).called(1);
      expect(canRuns.single(), isFalse);

      await tapTab(tester, '기록');
      for (final d in '1234'.split('')) {
        await tester.tap(find.widgetWithText(TextButton, d));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      // 풀리면 다시 부른다(하루 · 주 규칙은 각자 본다).
      verify(() => auto.onAppActive(canRun: any(named: 'canRun'))).called(1);
      expect(canRuns.last(), isTrue);
    });

    testWidgets('셸 위 화면이 채워 연 대화(ChatSeed) — 위 화면을 닫고 물어보기 탭으로', (
      tester,
    ) async {
      await pump(tester);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('번역 결과')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      getIt<ChatOpenRequests>().seed(
        const ChatSeed(files: [], questions: ['안 매운 것만 골라 줘']),
      );
      await tester.pumpAndSettle();

      expect(find.text('번역 결과'), findsNothing);
      expect(onstage(ChatTab), isTrue);
      // 질문 칩 · 첨부는 탭이 그린다(chat_tab_test 의 ChatSeed 묶음).
    });

    testWidgets('기억한 결과는 잠깐 모아 "위키에 n개 기억했어요" 하나로, [보기]는 위키를 연다', (
      tester,
    ) async {
      await pump(tester);

      notices
        ..report(const MemorizeOutcome(created: 1))
        ..report(const MemorizeOutcome(updated: 1));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('위키에 2개 기억했어요'), findsOneWidget);
      expect(notices.pending.isEmpty, isTrue);

      await tester.tap(find.text('보기'));
      await tester.pumpAndSettle();

      expect(find.byType(WikiPage), findsOneWidget);
      expect(find.text('카페 취향'), findsOneWidget);
    });

    testWidgets('잠긴 동안 · 답하는 중에는 미뤘다가 풀리면 알린다', (tester) async {
      await enableDiaryLock();
      await pump(tester);

      notices.report(const MemorizeOutcome(created: 3));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('위키에 3개 기억했어요'), findsNothing);
      expect(notices.pending.total, 3);

      await tapTab(tester, '기록');
      when(() => getIt<ChatSession>().busy).thenReturn(true);
      for (final d in '1234'.split('')) {
        await tester.tap(find.widgetWithText(TextButton, d));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('위키에 3개 기억했어요'), findsNothing);

      when(() => getIt<ChatSession>().busy).thenReturn(false);
      await tapTab(tester, '도구');
      expect(find.text('위키에 3개 기억했어요'), findsOneWidget);
    });
  });
}

class _MockAutoMemory extends Mock implements AutoMemory {}

class _MockMapView extends MockCubit<MapViewState> implements MapViewCubit {}

class _MockWeather extends MockCubit<WeatherState> implements WeatherCubit {}

class _MockRecorder extends Mock implements LocationRecorder {}

class _MockAlwaysAccess extends Mock implements BackgroundLocationAccess {}

class _MockLocationPrefs extends Mock implements LocationPreferences {}

class _MockLocationRepository extends Mock implements LocationRepository {}

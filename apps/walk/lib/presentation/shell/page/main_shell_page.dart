import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../core/background/background_task.dart';
import '../../../core/di/ai_mode_module.dart';
import '../../../core/ring_screen.dart';
import '../../../domain/shortcut/app_shortcuts.dart';
import '../../../domain/translate/translator.dart';
import '../../../domain/alarm/holiday/holiday_calendar.dart';
import '../../../domain/alarm/holiday/holiday_calendar_access.dart';
import '../../../domain/alarm/permission/alarm_permissions.dart';
import '../../../domain/alarm/usecase/alarm_use_case.dart';
import '../../../domain/alarm/usecase/ring_archiver.dart';
import '../../../domain/alarm/widget/next_alarm_widget.dart';
import '../../../domain/ai_action/ai_action.dart';
import '../../../domain/ai_action/ai_action_changes.dart';
import '../../../domain/ai_action/ai_screen.dart';
import '../../../domain/ai_action/speech_input.dart';
import '../../../domain/chat/chat_history_settings.dart';
import '../../../domain/chat/memory/auto_memory.dart';
import '../../../domain/chat/memory/memory_notices.dart';
import '../../../domain/chat/usecase/chat_history_pruner.dart';
import '../../../domain/chat/usecase/chat_model_choice.dart';
import '../../../domain/diary/ai_action/ai_diary_access.dart';
import '../../../domain/chat/usecase/chat_session.dart';
import '../../../domain/diary/repository/diary_preferences.dart';
import '../../../domain/diary/repository/diary_repository.dart';
import '../../../domain/diary/usecase/diary_use_case.dart';
import '../../../data/location/background_location_access.dart';
import '../../../domain/location/recorder/location_recorder.dart';
import '../../../domain/location/repository/location_preferences.dart';
import '../../../domain/location/repository/location_repository.dart';
import '../../../domain/lock/device_auth.dart';
import '../../../domain/lock/lock_repository.dart';
import '../../../domain/schedule/reminder/event_reminder_scheduler.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../../domain/settings/repository/settings_repository.dart';
import '../../../domain/walk/usecase/walk_use_case.dart';
import '../../ai_mode/cubit/ai_mode_cubit.dart';
import '../../ai_mode/cubit/ai_mode_state.dart';
import '../../ai_mode/widget/ai_mode_panel.dart';
import '../../alarm/cubit/alarm_list_cubit.dart';
import '../../alarm/page/alarm_list_page.dart';
import '../../chat/chat_back_controller.dart';
import '../../chat/chat_open_requests.dart';
import '../../chat/page/chat_tab.dart';
import '../../chat/wiki/memory_notice_presenter.dart';
import '../../chat/wiki/open_wiki.dart';
import '../../diary/page/diary_tab.dart';
import '../../gift/home/widget/gift_new_record_button.dart';
import '../../feed/page/feed_tab.dart';
import '../../lock/cubit/diary_lock_cubit.dart';
import '../../lock/cubit/diary_lock_state.dart';
import '../../map/cubit/map_record_cubit.dart';
import '../../map/cubit/map_view_cubit.dart';
import '../../map/map_open_requests.dart';
import '../../../domain/location/entity/map_period.dart';
import '../../../domain/diary/entity/story.dart';
import '../../lock/media_pick_guard.dart';
import '../../settings/cubit/diary_settings_cubit.dart';
import '../../settings/cubit/holiday_settings_cubit.dart';
import '../../settings/cubit/settings_permissions_cubit.dart';
import '../../settings/open_settings.dart';
import '../../translate/translate_flow.dart';
import '../../settings/cubit/connection_status_cubit.dart';
import '../../settings/cubit/theme_cubit.dart';
import '../../settings/page/settings_tab.dart';
import '../../profile/cubit/profile_cubit.dart';
import '../../schedule/cubit/schedule_cubit.dart';
import '../../schedule/page/event_detail_page.dart';
import '../../schedule/widget/schedule_new_event_button.dart';
import '../../../domain/profile/profile_repository.dart';
import '../../../domain/chat/chat_settings.dart';
import '../../walk/cubit/step_goal_cubit.dart';
import '../../weather/cubit/weather_cubit.dart';
import '../widget/system_bar_bottom_padding.dart';
import 'log_tab.dart';
import 'tools_tab.dart';

/// 하단 탭 순서. 첫 탭(시작 탭)은 [tools] — 앞으로 할 일에 쓰는 알람 · 일정 · 날씨를
/// 상단 탭([ToolsSection])으로 묶는다. [log] 는 지나온 하루 — 일기 · 지도 · 걷기를
/// 상단 탭([LogSection])으로 묶는다. [feed] 는 웃긴 글을 세로로 넘겨 보는 피드([FeedTab]).
/// 물어보기는 덜 써서 그 뒤, 앱 전역 설정([SettingsTab])이 맨 끝이다.
enum ShellTab { tools, log, feed, chat, settings }

/// 하단 탭 셸. 탭마다 자기 `Scaffold` · `AppBar` 를 둔다. 앱 전역 설정은 마지막 탭([SettingsTab])이고,
/// 기능 설정은 각 탭 앱바 ⋮ 가 여는 화면([openSettings])이다 — 설정 탭에도 바로가기가 있다.
///
/// 알람 예약 동기화(`AlarmUseCase.sync`)는 여기 한 곳에서 한다 — 시작과 복귀(resumed),
/// 그리고 앱이 떠 있을 때 네이티브 `BackgroundDispatcher`(시간대 변경 · 하루 한 번 작업 ·
/// 미리 알림 액션)가 [backgroundChannel] 로 부르는 `resync` · `reminderAction`. 그 앞에 공휴일 캐시(`HolidayRefresher`)를 갱신한다.
/// 시작 · 복귀 · `resync` 에서는 알람 다음에 일정 알림(`ScheduleUseCase.syncReminders`)도 맞춘다.
/// 알람 목록 · 설정 권한 · 공휴일 설정 cubit 을 소유해, 복귀하거나 위에 얹힌
/// 화면(편집 · 울림 · 설정)이 걷힐 때 다시 읽는다.
///
/// 일기 잠금([DiaryLockCubit])도 여기 하나를 두고 `BlocProvider` 로 내린다 — 기록 · 물어보기 탭의
/// 게이트와 설정 화면(잠금 설정 뒤 `configChanged`)이 같은 것을 본다. 앱 생명주기(pause · resume)를 넘겨
/// 백그라운드 경과로 다시 잠근다. 알람 울림 화면은 셸 바깥 라우트라 일기 잠금과 무관하다.
/// 시작할 때 일기 고아 미디어 청소([DiaryUseCase.cleanOrphans])를 한 번, 기다리지 않고 부른다.
///
/// 자동 기억(2026-12-16): 시작 · 복귀 · 잠금이 풀릴 때 [AutoMemory.onAppActive](일기 자동 기억 ·
/// 취향 프로필)를 기다리지 않고 부르고, 위키에 남긴 결과([MemoryNotices])는 알릴 수 있을 때
/// "위키에 n개 기억했어요 [보기]" 스낵바 하나로 묶어 알린다([MemoryNoticePresenter]).
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> with RouteAware {
  final _alarmUseCase = getIt<AlarmUseCase>();
  final _holidays = getIt<HolidayRefresher>();
  final _homeWidget = getIt<NextAlarmWidget>();
  final _schedule = getIt<ScheduleUseCase>();
  final _eventReminders = getIt<EventReminderScheduler>();
  final _ringScreen = getIt<RingScreen>();

  /// 눌렀지만 아직 열지 않은 일정 알림의 회차.
  ({String eventId, DateTime day})? _heldReminder;
  late final _alarms = AlarmListCubit(
    _alarmUseCase,
    getIt<AlarmPermissions>(),
    getIt<Clock>(),
    getIt<HolidayCalendar>(),
  );
  late final _holidaySettings = HolidaySettingsCubit(
    getIt<SettingsRepository>(),
    getIt<HolidayCalendar>(),
    getIt<HolidayCalendarAccess>(),
    _alarmUseCase,
  );
  late final _permissions = SettingsPermissionsCubit(
    getIt<AlarmPermissions>(),
    getIt<WalkUseCase>(),
  );
  late final _diaryLock = DiaryLockCubit(
    getIt<LockRepository>(),
    getIt<DeviceAuth>(),
    getIt<Clock>(),
    getIt<MediaPickGuard>(),
  );
  late final _diarySettings = DiarySettingsCubit(
    getIt<LockRepository>(),
    getIt<DiaryPreferences>(),
    getIt<DiaryRepository>(),
  );
  late final _profile = ProfileCubit(getIt<ProfileRepository>());
  late final _connections = ConnectionStatusCubit(getIt<ChatSettings>());
  late final AppLifecycleListener _lifecycle;
  final _clock = getIt<Clock>();

  /// 물어보기 탭이 뒤로가기를 먼저 받는다(대화 → 첫 화면).
  final _chatBack = ChatBackController();

  /// 자동 기억 결과를 조용한 스낵바로 알린다. 테스트 셸에 [MemoryNotices] 가 없으면 null.
  MemoryNoticePresenter? _memoryNotice;
  StreamSubscription<DiaryLockState>? _lockChanges;

  /// 기본 탭에서 뒤로가기를 처음 누른 시각. [_exitWindow] 안에 다시 누르면 앱을 닫는다.
  DateTime? _exitArmedAt;
  static const _exitWindow = Duration(seconds: 2);

  /// 지도 cubit 둘. 지도 탭 · 지도 설정이 처음 읽을 때 만들어지고(`BlocProvider.create`) 닫는 것도
  /// 그 provider 가 한다. 앱이 앞에 올 때 다시 읽으려고 잡아 둔다.
  MapRecordCubit? _mapRecord;
  MapViewCubit? _mapView;

  /// 날씨 cubit. 날씨 탭이 처음 읽을 때 만들어지고 닫는 것도 provider 가 한다. 복귀할 때 알리려고 잡아 둔다.
  WeatherCubit? _weather;
  ShellTab _tab = ShellTab.tools;

  StreamSubscription<AiActionArea>? _aiChanges;

  /// AI 모드가 일기를 읽고 쓸 수 있는지 — 일기 잠금을 따라 채운다.
  late final AiDiaryAccess? _aiDiaryAccess = getIt.isRegistered<AiDiaryAccess>()
      ? getIt<AiDiaryAccess>()
      : null;
  StreamSubscription<DiaryLockState>? _aiDiaryLock;
  StreamSubscription<AiScreen>? _aiScreens;

  /// AI 모드의 `screen_open`. 탭 · 상단 탭은 바꾸고, 기능 설정은 설정 화면을 얹는다(AI 줄은 그대로 —
  /// 돌아오면 이어서 시킨다).
  void _openAiScreen(AiScreen screen) {
    if (!mounted) return;
    void tools(ToolsSection section) => setState(() {
      _tab = ShellTab.tools;
      _toolsSection = section;
    });
    void log(LogSection section) => setState(() {
      _tab = ShellTab.log;
      _logSection = section;
    });
    void settings(SettingsTarget target) => unawaited(
      openSettings(_providerContext ?? context, target, highlight: true),
    );
    switch (screen) {
      case AiScreen.alarm:
        tools(ToolsSection.alarm);
      case AiScreen.schedule:
        tools(ToolsSection.schedule);
      case AiScreen.weather:
        tools(ToolsSection.weather);
      case AiScreen.diary:
        log(LogSection.diary);
      case AiScreen.map:
        log(LogSection.map);
      case AiScreen.walk:
        log(LogSection.walk);
      case AiScreen.feed:
        _select(ShellTab.feed);
      case AiScreen.chat:
        _openChat();
      case AiScreen.settings:
        _select(ShellTab.settings);
      case AiScreen.alarmSettings:
        settings(SettingsTarget.alarm);
      case AiScreen.scheduleSettings:
        settings(SettingsTarget.schedule);
      case AiScreen.diarySettings:
        settings(SettingsTarget.diary);
      case AiScreen.walkSettings:
        settings(SettingsTarget.walk);
      case AiScreen.mapSettings:
        settings(SettingsTarget.map);
      case AiScreen.chatSettings:
        settings(SettingsTarget.chat);
      case AiScreen.backup:
        settings(SettingsTarget.backup);
    }
  }

  /// AI 모드(화면 아래 입력 줄). AI 모드 세션이 등록되지 않은 셸(테스트)에서는 없다.
  late final AiModeCubit? _aiMode =
      getIt.isRegistered<ChatSession>(instanceName: aiModeSessionName)
      ? AiModeCubit(
          getIt<ChatSession>(instanceName: aiModeSessionName),
          getIt<ChatSettings>(),
          getIt<ChatModelChoice>(),
          history: getIt.isRegistered<ChatHistorySettings>()
              ? getIt<ChatHistorySettings>()
              : null,
          diaryAccess: _aiDiaryAccess,
          sharedChanges: getIt.isRegistered<AiActionChanges>()
              ? getIt<AiActionChanges>()
              : null,
        )
      : null;

  /// 도구 탭에서 고른 상단 탭. 앱이 떠 있는 동안 기억하고, 새로 켜면 알람이다.
  ToolsSection _toolsSection = ToolsSection.alarm;

  /// 기록 탭에서 고른 상단 탭. 앱이 떠 있는 동안 기억하고, 새로 켜면 일기다.
  LogSection _logSection = LogSection.diary;
  ModalRoute<void>? _route;
  StreamSubscription<Story>? _mapRequests;

  /// 셸 위 화면(번역 결과)이 물어보기 대화를 열어 달라고 했다.
  StreamSubscription<void>? _chatTabRequests;

  /// 지도 cubit 들이 있는 아래 context — 스토리 뷰어의 요청(`MapOpenRequests`)이 cubit 을 만들며 읽는다.
  BuildContext? _providerContext;

  /// 셸 위에 다른 라우트(설정 · 편집 · 시트 등)가 얹혀 있는지. 걷기 화면(기록 › 걷기)은 가려진 동안
  /// 달성을 판정하지 않는다 — 걷기 설정에서 목표를 낮춰도 돌아왔을 때 축하한다. 그래서 기록 탭에는
  /// `LogTab.covered` 로 따로 넘긴다.
  ///
  /// 기록 탭의 `selected` · 물어보기 탭의 `active` 에는 섞지 않는다 — 그 탭은
  /// `active` 로 잠길 때 자기 시트를 닫을지 정하고(`DiaryLockGate.dismissPopups`), 위에 얹힌
  /// 화면이 걷힐 때 앱바를 펼치거나 다시 읽지 않아야 한다(물어보기는 자기 `didPopNext` 로 다시
  /// 읽는다). 이 탭에서 띄운 시트 · 메뉴도 셸에는 얹힌 화면이다.
  bool _covered = false;

  /// 앱이 정말 백그라운드로 갔다 왔는지(`hidden` 을 거쳤는지). 권한 · 위치 정확도 같은 시스템 창이
  /// 위에 얹혔다 닫히면 inactive → resumed 만 오는데, 그때까지 복귀로 치면 날씨가 실패 → 재시도 →
  /// 창 다시 뜸을 반복한다.
  bool _wentBackground = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: _diaryLock.onPaused,
      onHide: _onHide,
      onResume: _onResume,
    );
    backgroundChannel.setMethodCallHandler(_onBackgroundCall);
    _ringScreen.addListener(_onRingScreen);
    _diaryLock.start();
    _mapRequests = getIt<MapOpenRequests>().requests.listen(_openMapForStory);
    if (getIt.isRegistered<ChatOpenRequests>()) {
      _chatTabRequests = getIt<ChatOpenRequests>().tabRequests.listen(
        (_) => _openChatTab(),
      );
    }
    if (getIt.isRegistered<MemoryNotices>()) {
      _memoryNotice = MemoryNoticePresenter(
        getIt<MemoryNotices>(),
        canShow: _canShowMemoryNotice,
        show: _showMemoryNotice,
      )..start();
    }
    _lockChanges = _diaryLock.stream.listen(_onLockChanged);
    // 앱 시작 청소는 화면을 막지 않는다. 실패해도 다음 시작에 다시 한다.
    unawaited(getIt<DiaryUseCase>().cleanOrphans().catchError((Object _) {}));
    // 지난번에 받던 중 끊긴 번역을 정리한다(시작 한 번 — 복귀 때는 받는 중일 수 있다).
    if (getIt.isRegistered<Translator>()) {
      unawaited(getIt<Translator>().settleInterrupted());
    }
    _alarms.load();
    // AI 모드가 알람을 바꾸면 목록을 다시 읽는다 — 알람 목록은 저장소 변화를 듣지 않는다.
    // 물어보기 탭과 AI 모드가 같이 낸다.
    _aiChanges =
        (getIt.isRegistered<AiActionChanges>()
                ? getIt<AiActionChanges>().changes
                : _aiMode?.changes)
            ?.listen((area) {
              switch (area) {
                case AiActionArea.alarm:
                  _alarms.load();
                // 걸음 목표는 앱 위(MaterialApp 위)의 cubit 이 들고 있다.
                case AiActionArea.walk:
                  if (mounted) context.read<StepGoalCubit>().reload();
                // 테마도 앱 위 cubit 이다.
                case AiActionArea.settings:
                  if (mounted) context.read<ThemeCubit>().reload();
                case AiActionArea.event ||
                    AiActionArea.todo ||
                    AiActionArea.diary ||
                    AiActionArea.feed:
                  break; // 저장소 변화를 화면이 스스로 듣는다.
              }
            });
    _aiDiaryAccess?.unlocked = _diaryLock.state is LockUnlocked;
    _aiDiaryLock = _diaryLock.stream.listen(
      (lock) => _aiDiaryAccess?.unlocked = lock is LockUnlocked,
    );
    _aiScreens = getIt.isRegistered<AiScreenRequests>()
        ? getIt<AiScreenRequests>().requests.listen(_openAiScreen)
        : null;
    _refresh(syncSchedule: true);
  }

  /// 스토리 뷰어의 "지도로 보기". 잠겨 있어도 옮겨 간다 — 지도의 잠금 게이트가 PIN 을 묻고,
  /// 풀리면 지도 탭이 이 기간을 이어 읽는다.
  ///
  /// 뷰어는 스스로 닫히지만 스토리 페이지 · 검색 · 모아 보기 · 위키 노트에서 열렸으면 그 화면이
  /// 셸을 가리고 있다 — 셸 라우트가 맨 위가 될 때까지 걷어 낸다.
  void _openMapForStory(Story story) {
    if (!mounted) return;
    final shellRoute = _route;
    if (shellRoute != null) {
      Navigator.of(this.context).popUntil((route) => route == shellRoute);
    }
    setState(() {
      _tab = ShellTab.log;
      _logSection = LogSection.map;
    });
    final context = _providerContext;
    if (context == null) return;
    unawaited(context.read<MapViewCubit>().show(MapPeriod.story(story)));
  }

  /// 셸 위 화면들을 닫고 물어보기 탭으로 — 대화를 여는 일은 탭이 [ChatOpenRequests] 로 받는다.
  void _openChatTab() {
    if (!mounted) return;
    final shellRoute = _route;
    if (shellRoute != null) {
      Navigator.of(context).popUntil((route) => route == shellRoute);
    }
    _select(ShellTab.chat);
  }

  /// 백그라운드로 간다. 입력 포커스를 놓아 키보드를 닫는다 — 키보드가 열린 채 나갔다 오면
  /// 엔진이 받은 IME inset 이 키보드 높이로 남아(stale), 물어보기 입력 줄이 화면 중간에 뜨는
  /// 일이 있었다(실기기 QA). 돌아와서 다시 누르면 키보드가 열린다.
  void _onHide() {
    _wentBackground = true;
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _onResume() {
    _diaryLock.onResumed();
    _refresh(syncSchedule: true);
    _memoryNotice?.poke();
    _refreshMap();
    // 시스템 창(권한 · 위치 정확도)이 닫힌 inactive → resumed 는 복귀가 아니다 — 날씨는 다시 읽지 않는다.
    final backgrounded = _wentBackground;
    _wentBackground = false;
    if (backgrounded) _refreshWeather();
  }

  /// 날씨 상단 탭이 보이면 복귀를 알린다(10분 규칙은 cubit 이 판단한다).
  /// 백그라운드를 다녀온 복귀([_onResume])에서만 부른다.
  void _refreshWeather() {
    final visible =
        _tab == ShellTab.tools &&
        _toolsSection == ToolsSection.weather &&
        !_covered;
    if (!visible) return;
    unawaited(_weather?.resumed());
  }

  /// 지도 상단 탭이 보이면 기록 상태(권한을 뺏겼을 수 있다)를 읽고 inbox 를 수거해 다시 그린다.
  /// 잠긴 동안은 지도가 트리에 없다 — 풀리면 지도 탭이 직접 읽는다.
  void _refreshMap() {
    final visible =
        _tab == ShellTab.log &&
        _logSection == LogSection.map &&
        !_covered &&
        _diaryLock.state is LockUnlocked;
    if (!visible) return;
    unawaited(_mapRecord?.load());
    unawaited(_mapView?.refresh());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route != _route) {
      if (_route != null) appRouteObserver.unsubscribe(this);
      _route = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    backgroundChannel.setMethodCallHandler(null);
    _ringScreen.removeListener(_onRingScreen);
    unawaited(_mapRequests?.cancel());
    unawaited(_chatTabRequests?.cancel());
    unawaited(_lockChanges?.cancel());
    _memoryNotice?.dispose();
    appRouteObserver.unsubscribe(this);
    _lifecycle.dispose();
    _alarms.close();
    _permissions.close();
    _holidaySettings.close();
    _diaryLock.close();
    _diarySettings.close();
    _profile.close();
    _connections.close();
    unawaited(_aiChanges?.cancel());
    unawaited(_aiDiaryLock?.cancel());
    unawaited(_aiScreens?.cancel());
    unawaited(_aiMode?.close());
    super.dispose();
  }

  @override
  void didPushNext() => setState(() => _covered = true);

  /// 편집 · 울림 · 설정 화면이 닫혔다 — 알람이 바뀌었거나 권한을 허용했을 수 있다.
  /// 알림 버튼으로 울림을 끈 경우에도 여기로 오므로 예약부터 다시 채운다. 일정 알림은 채우지 않는다 —
  /// 일정을 쓰는 길이 모두 스스로 맞추고([ScheduleUseCase]), 메뉴 · 시트가 닫힐 때마다 전부 다시 걸면 느리다.
  @override
  void didPopNext() {
    setState(() => _covered = false);
    _memoryNotice?.poke();
    unawaited(_refresh(syncSchedule: false));
    // 지도 설정(모두 지우기 · 기록 켜기) · 스토리 뷰어에서 돌아왔다 — 지도가 보이면 다시 읽는다.
    _refreshMap();
  }

  /// 시작 · 복귀([syncSchedule] 이 true) · 얹힌 화면이 걷힐 때. 예약을 채운 뒤(지난 1회성이 꺼진 뒤) 목록을
  /// 읽는다.
  ///
  /// 그 앞에 헤드리스 엔진의 일(미리 알림 [이번만 끄기] 등)이 끝나기를 기다린다 — 알림을 누르고
  /// 바로 앱을 열면, 헤드리스가 `skippedAt` 을 쓰기 직전 상태로 sync 해 건너뛴 회차를 다시 걸 수 있다.
  /// 네이티브 일(`resync` · `reminderAction`)은 기다리지 않는다 — 디스패처가 그 일을 돌리는 중이다.
  ///
  /// 홈 화면 위젯을 눌러 열었으면(시작 · 복귀) 먼저 도구 › 알람으로 바꾼다. 일정 알림을 눌러 열었으면
  /// 그 회차의 상세를 연다 — 뒤의 일을 기다리지 않는다.
  Future<void> _refresh({required bool syncSchedule}) async {
    await _openFromHomeWidget();
    await _openFromShortcut();
    unawaited(_openFromEventReminder());
    await awaitBackgroundIdle();
    await _reload(_alarmUseCase.sync);
    if (syncSchedule) {
      unawaited(syncScheduleQuietly(_schedule.syncReminders));
    }
    // 네이티브 울림 기록(200줄)을 앱 DB 로 옮긴다. 화면을 막지 않고, 실패해도 다음에 다시 한다.
    unawaited(getIt<RingArchiver>().archive().catchError((Object _) {}));
    // 보관 기간이 지난 대화 · 13개월 지난 사용량을 지운다. 화면을 막지 않는다.
    unawaited(getIt<ChatHistoryPruner>().prune());
    // 일기 자동 기억(하루 한 번) · 취향 프로필(일주일 한 번) — 시작 · 복귀에만.
    if (syncSchedule) _runAutoMemory();
    unawaited(_purgeScheduleTrash());
  }

  /// 30일이 지난 휴지통 일정을 지운다. 실패해도 다음 시작 · 복귀에 다시 한다.
  ///
  /// 일정 DB 에 쓰는 일이라 헤드리스 엔진에서는 부르지 않는다.
  Future<void> _purgeScheduleTrash() async {
    try {
      await _schedule.purgeTrash();
    } on Object catch (e, s) {
      log('purge trash failed', name: 'schedule', error: e, stackTrace: s);
    }
  }

  Future<void> _reload(Future<void> Function() reschedule) async {
    _permissions.check();
    try {
      // 공휴일 캐시(폰 캘린더)는 하루 한 번만 실제로 읽는다 — 시작 · 하루 sync 때 갱신된다.
      // 실패해도 예약은 채운다(지난 캐시나 내장 표로 판정).
      await _holidays.refresh();
    } on Object {
      // refresh 는 던지지 않지만, 던져도 알람 예약을 막지 않는다.
    }
    try {
      await reschedule();
    } on Object {
      // 부르는 쪽이 기다리지 않는다(시작 · 복귀 · 화면 복귀) — 예외를 올리면 잡을 곳이 없다.
      // 예약은 다음 복귀에 다시 채우고, 목록은 저장된 대로 보인다.
    }
    await _alarms.load();
    // 공휴일 출처는 위 캐시 갱신 뒤에 읽는다. 시스템 설정에서 캘린더를 허용하고 돌아왔으면
    // 여기서 다시 읽고 예약을 맞춘다.
    await _holidaySettings.check();
  }

  /// 네이티브 `BackgroundDispatcher` 가 앱이 떠 있을 때 부른다.
  ///
  /// - `resync`: 시간대가 바뀌었거나 하루 한 번 작업이다 — 지금 시간대의 벽시계로 예약을 다시 걸고
  ///   ([AlarmUseCase.timeZoneChanged] 는 시간대가 그대로면 같은 예약을 다시 걸 뿐이다) 목록을
  ///   읽고, 남은 시간 안에서 일정 알림을 맞춘 뒤 응답한다(일정의 실패는 응답에 영향이 없다).
  /// - `reminderAction`(`{action: 'skip', packageId}`): 미리 알림의 [이번만 끄기] · [다음 알람
  ///   건너뛰기] — 그 회차를 건너뛰고 목록을 읽은 뒤 성공 여부로 응답한다. `false` 면 네이티브가
  ///   알림을 남겨 다시 누를 수 있게 한다.
  Future<Object?> _onBackgroundCall(MethodCall call) async {
    switch (call.method) {
      case 'resync':
        final run = Stopwatch()..start();
        await _reload(_alarmUseCase.timeZoneChanged);
        await syncScheduleInBudget(
          _schedule.syncReminders,
          elapsed: () => run.elapsed,
        );
        return null;
      case 'reminderAction':
        final packageId = switch (call.arguments) {
          {'action': 'skip', 'packageId': final int id} => id,
          _ => throw PlatformException(
            code: 'bad_args',
            message: '${call.arguments}',
          ),
        };
        var ok = false;
        await _reload(() async {
          await _alarmUseCase.skipOccurrence(packageId);
          ok = true;
        });
        return ok;
      default:
        throw MissingPluginException();
    }
  }

  Future<void> _openFromHomeWidget() async {
    final bool launched;
    try {
      launched = await _homeWidget.takeLaunch();
    } on Object {
      return;
    }
    if (launched && mounted) {
      setState(() {
        _tab = ShellTab.tools;
        _toolsSection = ToolsSection.alarm;
      });
    }
  }

  /// 앱 바로가기로 열었으면(시작 · 복귀) — 번역이면 위 화면을 닫고 도구 › 번역으로 가서 카메라를 연다(D6).
  Future<void> _openFromShortcut() async {
    if (!getIt.isRegistered<AppShortcuts>()) return;
    final shortcut = await getIt<AppShortcuts>().take();
    if (shortcut == null || !mounted) return;
    switch (shortcut) {
      case AppShortcut.translate:
        final shellRoute = _route;
        if (shellRoute != null) {
          Navigator.of(context).popUntil((route) => route == shellRoute);
        }
        setState(() {
          _tab = ShellTab.tools;
          _toolsSection = ToolsSection.translate;
        });
        // 키가 없으면 startTranslate 가 아무것도 하지 않고, 탭이 키 안내를 보인다.
        unawaited(startTranslate(context, camera: true));
    }
  }

  /// 일정 알림을 눌러 열었으면 그 회차를 연다([_openHeldReminder]). 네이티브는 한 번만 준다
  /// ([EventReminderScheduler.takeOpen]) — 더 새로 누른 것이 들고 있던 것을 대신한다.
  Future<void> _openFromEventReminder() async {
    final ({String eventId, DateTime day})? open;
    try {
      open = await _eventReminders.takeOpen();
    } on Object {
      return;
    }
    if (open == null) return;
    _heldReminder = open;
    await _openHeldReminder();
  }

  /// 들고 있는 회차([_heldReminder])를 연다 — 탭을 도구 › 일정으로 바꾸고 지금 보이는 화면 위에 상세를 얹는다.
  /// 얹힌 화면은 걷지 않는다(저장하지 않은 값이 있을 수 있다). 지워진 일정이면 알리기만 한다.
  ///
  /// 알람 울림 화면이 떠 있으면 덮지 않고 들고 있다가, 걷히면([RingScreen]) 한 번 연다.
  Future<void> _openHeldReminder() async {
    final open = _heldReminder;
    if (open == null || _ringScreen.value) return;
    final (:eventId, :day) = open;
    var gone = false;
    try {
      gone = await _schedule.occurrence(eventId, day) == null;
    } on Object catch (e, s) {
      // 상세가 다시 읽어 보고 오류를 알린다.
      log('event failed', name: 'schedule', error: e, stackTrace: s);
    }
    // 읽는 사이 울리기 시작했거나, 더 새로 눌렀거나, 이미 열었다.
    if (!mounted || _ringScreen.value || _heldReminder != open) return;
    _heldReminder = null;
    setState(() {
      _tab = ShellTab.tools;
      _toolsSection = ToolsSection.schedule;
    });
    if (gone) {
      AppSnackBar.info(
        context,
        message: AppLocalizations.of(context).walkScheduleGone,
      );
      return;
    }
    unawaited(
      EventDetailPage.open(context, eventId: eventId, occurrenceDay: day),
    );
  }

  void _onRingScreen() => unawaited(_openHeldReminder());

  void _select(ShellTab tab) {
    // 물어보기 탭은 자기 입력 줄이 있다 — AI 모드 줄을 겹쳐 두지 않는다.
    if (tab == ShellTab.chat) unawaited(_aiMode?.dismiss());
    setState(() => _tab = tab);
    _memoryNotice?.poke();
  }

  /// 일기 자동 기억 · 취향 프로필을 돌린다(각자 하루 · 일주일 규칙을 본다). 잠긴 동안은 일기를
  /// 보내지 않는다 — 풀리면 [_onLockChanged] 가 다시 부른다. 화면을 막지 않는다.
  void _runAutoMemory() {
    if (!getIt.isRegistered<AutoMemory>()) return;
    unawaited(
      getIt<AutoMemory>().onAppActive(
        canRun: () => mounted && _diaryLock.state is LockUnlocked,
      ),
    );
  }

  void _onLockChanged(DiaryLockState state) {
    if (state is! LockUnlocked) return;
    _runAutoMemory();
    _memoryNotice?.poke();
  }

  /// 앱이 앞에 있고 · 위에 얹힌 화면이 없고 · 잠겨 있지 않고 · 답하는 중이 아닐 때.
  bool _canShowMemoryNotice() {
    if (!mounted || _covered || _diaryLock.state is! LockUnlocked) return false;
    final life = WidgetsBinding.instance.lifecycleState;
    if (life != null && life != AppLifecycleState.resumed) return false;
    return !(getIt.isRegistered<ChatSession>() && getIt<ChatSession>().busy);
  }

  /// "위키에 n개 기억했어요 [보기]" — 저절로 닫힌다.
  void _showMemoryNotice(MemorizeOutcome outcome) {
    final l10n = AppLocalizations.of(context);
    AppSnackBar.show(
      context,
      message: l10n.walkChatMemorySaved(outcome.total),
      actionLabel: l10n.walkChatMemoryView,
      onAction: () => unawaited(_openWikiFromNotice()),
      persist: false,
    );
  }

  /// 스낵바 [보기] — 위키를 잠금 아래로 연다. 메모에서 [대화 보기]를 고르면 물어보기 탭에서 그 대화를 연다.
  Future<void> _openWikiFromNotice() async {
    final context = _providerContext;
    if (context == null || !context.mounted) return;
    final id = await openWikiPage(context);
    if (id == null || !mounted) return;
    _select(ShellTab.chat);
    if (getIt.isRegistered<ChatOpenRequests>()) {
      getIt<ChatOpenRequests>().open(id);
    }
  }

  /// AI 모드에 보내는 "지금 화면" 한 줄. 모델이 "이거 · 여기" 를 풀 때 쓴다(모델용 — 현지화하지 않는다).
  String _aiScreen() => switch (_tab) {
    ShellTab.tools =>
      '도구 › ${switch (_toolsSection) {
        ToolsSection.alarm => '알람',
        ToolsSection.schedule => '일정',
        ToolsSection.weather => '날씨',
        ToolsSection.translate => '번역',
        ToolsSection.gift => '주고받기',
      }}',
    ShellTab.log =>
      '기록 › ${switch (_logSection) {
        LogSection.diary => '일기',
        LogSection.map => '지도',
        LogSection.walk => '걷기',
      }}',
    ShellTab.feed => '피드',
    ShellTab.chat => '물어보기',
    ShellTab.settings => '설정',
  };

  /// AI 모드 키가 없을 때 [연결하기]. 돌아오면 다시 확인한다.
  Future<void> _openAiSettings() async {
    await openSettings(
      _providerContext ?? context,
      SettingsTarget.chat,
      highlight: true,
    );
    await _aiMode?.recheck();
  }

  /// 탭바 칸 ↔ 탭. 가운데 칸(null)은 탭이 아니라 ✨(AI 모드 입력 줄)다 — 물어보기는 ✨ 의 전체 화면이다.
  static const _navTabs = [
    ShellTab.tools,
    ShellTab.log,
    null,
    ShellTab.feed,
    ShellTab.settings,
  ];

  /// 지금 탭의 탭바 칸. 물어보기(✨ 전체 화면)는 가운데 칸.
  int get _navIndex => switch (_tab) {
    ShellTab.tools => 0,
    ShellTab.log => 1,
    ShellTab.chat => 2,
    ShellTab.feed => 3,
    ShellTab.settings => 4,
  };

  void _onNav(int index) {
    if (_navTabs[index] case final tab?) {
      _select(tab);
      return;
    }
    final ai = _aiMode;
    // AI 모드가 없는 셸(테스트)이면 전체 화면(물어보기)으로.
    if (ai == null) {
      _openChat();
      return;
    }
    if (_tab == ShellTab.chat) return;
    // ✨ 를 다시 누르면 접는다.
    unawaited(ai.state.open ? ai.dismiss() : ai.open());
  }

  /// 물어보기로 들어가기 전 탭 — 뒤로가기가 여기로 돌아간다.
  ShellTab _beforeChat = ShellTab.tools;

  /// ✨ 의 전체 화면(물어보기 — 대화 기록 · 위키 · 작업 폴더 · 첨부).
  void _openChat() {
    if (_tab != ShellTab.chat) _beforeChat = _tab;
    _select(ShellTab.chat);
  }

  /// 셸(루트 라우트)의 뒤로가기. 루트라 그냥 두면 앱이 바로 닫힌다 — 차례로
  ///
  /// 1. 키보드가 열려 있으면(inset 이 있고 입력에 포커스) 포커스만 놓는다. 보통은 IME 가 먼저 받아
  ///    여기까지 오지 않지만, 오면 키보드만 닫는다.
  /// 2. 물어보기 탭이 쓰면 거기서 끝([ChatBackController] — 대화를 닫고 첫 화면으로).
  /// 3. 기본 탭([ShellTab.tools])이 아니면 기본 탭으로.
  /// 4. 기본 탭이면 "한 번 더 누르면 종료" 안내, [_exitWindow] 안에 다시 누르면 닫는다.
  void _onBack() {
    final focus = FocusManager.instance.primaryFocus;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (keyboardOpen &&
        focus?.context?.findAncestorStateOfType<EditableTextState>() != null) {
      focus!.unfocus();
      return;
    }
    if (_aiMode case final ai? when ai.state.open) {
      _exitArmedAt = null;
      unawaited(ai.dismiss());
      return;
    }
    if (_tab == ShellTab.chat && _chatBack.handleBack()) {
      _exitArmedAt = null;
      return;
    }
    // ✨ 전체 화면(물어보기)은 들어오기 전 탭으로 돌아간다.
    if (_tab == ShellTab.chat) {
      _exitArmedAt = null;
      _select(_beforeChat);
      return;
    }
    if (_tab != ShellTab.tools) {
      _exitArmedAt = null;
      _select(ShellTab.tools);
      return;
    }
    final now = _clock.now();
    final armed = _exitArmedAt;
    if (armed != null && now.difference(armed) < _exitWindow) {
      _exitArmedAt = null;
      unawaited(SystemNavigator.pop());
      return;
    }
    _exitArmedAt = now;
    AppSnackBar.info(
      context,
      message: AppLocalizations.of(context).walkShellExitHint,
      duration: _exitWindow,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _alarms),
          BlocProvider.value(value: _permissions),
          BlocProvider.value(value: _holidaySettings),
          BlocProvider.value(value: _diaryLock),
          BlocProvider.value(value: _diarySettings),
          BlocProvider.value(value: _profile),
          BlocProvider.value(value: _connections),
          // 지도 탭과 지도 설정이 같은 기록 상태를 본다. 처음 읽을 때 만든다.
          BlocProvider(
            create: (_) => _mapRecord = MapRecordCubit(
              getIt<LocationRecorder>(),
              getIt<BackgroundLocationAccess>(),
              getIt<LocationPreferences>(),
              getIt<LocationRepository>(),
            ),
          ),
          BlocProvider(create: (_) => _mapView = getIt<MapViewCubit>()),
          BlocProvider(create: (_) => _weather = getIt<WeatherCubit>()),
          BlocProvider(create: (_) => getIt<ScheduleCubit>()),
          // 기능의 ＋ 가 AI 먼저 열 때 읽는다(`openAiFirst`).
          if (_aiMode case final ai?) BlocProvider.value(value: ai),
        ],
        child: Stack(
          children: [
            Scaffold(
              // 설정 화면은 셸 cubit 을 읽어 다시 건다 — 그 cubit 아래 context 가 필요하다.
              body: Builder(
                builder: (context) {
                  _providerContext = context;
                  return IndexedStack(
                    index: _tab.index,
                    children: [
                      ToolsTab(
                        active: _tab == ShellTab.tools && !_covered,
                        section: _toolsSection,
                        onSectionChanged: (section) =>
                            setState(() => _toolsSection = section),
                        onOpenAlarmSettings: () => unawaited(
                          openSettings(
                            context,
                            SettingsTarget.alarm,
                            highlight: true,
                          ),
                        ),
                      ),
                      LogTab(
                        selected: _tab == ShellTab.log,
                        covered: _covered,
                        section: _logSection,
                        onSectionChanged: (section) =>
                            setState(() => _logSection = section),
                      ),
                      // 숨은 동안 · 위에 화면이 얹힌 동안은 읽지 않고 '본 글' 도 남기지 않는다.
                      FeedTab(active: _tab == ShellTab.feed && !_covered),
                      ChatTab(
                        active: _tab == ShellTab.chat,
                        back: _chatBack,
                        onOpenSettings: () => unawaited(
                          openSettings(
                            context,
                            SettingsTarget.chat,
                            highlight: true,
                          ),
                        ),
                      ),
                      SettingsTab(
                        active: _tab == ShellTab.settings && !_covered,
                      ),
                    ],
                  );
                },
              ),
              // 알람 · 일기 · 일정 · 주고받기의 ＋ 는 탭이 아니라 여기 둔다 — 스낵바(앱 전체 메신저)는 이 Scaffold 의
              // 맨 아래(하단 탭 위)에 뜨고, 같은 Scaffold 의 ＋ 만 그 위로 비킨다.
              floatingActionButton: switch (_tab) {
                ShellTab.tools when _toolsSection == ToolsSection.alarm =>
                  const AlarmNewButton(),
                ShellTab.log when _logSection == LogSection.diary =>
                  const DiaryNewEntryButton(),
                ShellTab.tools when _toolsSection == ToolsSection.schedule =>
                  const ScheduleNewEventButton(),
                ShellTab.tools when _toolsSection == ToolsSection.gift =>
                  const GiftNewRecordButton(),
                _ => null,
              },
              // 아래 여백은 viewPadding(시스템 내비 높이) 기준 — IME inset 이 남아도 시스템 바와 겹치지 않는다.
              bottomNavigationBar: SystemBarBottomPadding(
                child: NavigationBar(
                  selectedIndex: _navIndex,
                  onDestinationSelected: _onNav,
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.handyman_outlined),
                      selectedIcon: const Icon(Icons.handyman),
                      label: l10n.walkShellTabTools,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.auto_stories_outlined),
                      selectedIcon: const Icon(Icons.auto_stories),
                      label: l10n.walkShellTabLog,
                    ),
                    // 가운데 ✨ — 누르면 AI 모드 입력 줄(탭이 아니다). 물어보기 전체 화면에 있으면 채운다.
                    NavigationDestination(
                      icon: const Icon(Icons.auto_awesome_outlined),
                      selectedIcon: const Icon(Icons.auto_awesome),
                      label: l10n.walkShellTabAi,
                      tooltip: l10n.walkAiModeOpen,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.dynamic_feed_outlined),
                      selectedIcon: const Icon(Icons.dynamic_feed),
                      label: l10n.walkShellTabFeed,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings),
                      label: l10n.walkShellTabSettings,
                    ),
                  ],
                ),
              ),
            ),
            // AI 모드 입력 줄 — 셸 전체(탭바 포함) 위, 키보드 바로 위에 붙는다. 모달이 아니라 뒤 화면은 그대로다.
            if (_aiMode case final ai?)
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.viewInsetsOf(context).bottom,
                child: BlocProvider.value(
                  value: ai,
                  child: BlocBuilder<AiModeCubit, AiModeState>(
                    buildWhen: (a, b) => a.open != b.open,
                    builder: (context, state) => state.open
                        ? AiModePanel(
                            screen: _aiScreen,
                            onOpenChat: _openChat,
                            speech: getIt.isRegistered<SpeechInput>()
                                ? getIt<SpeechInput>()
                                : null,
                            onOpenSettings: () => unawaited(_openAiSettings()),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

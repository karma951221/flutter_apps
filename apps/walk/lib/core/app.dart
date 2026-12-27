import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../domain/settings/entity/app_settings.dart';
import '../domain/settings/repository/settings_repository.dart';
import '../presentation/alarm/page/alarm_ringing_page.dart';
import '../presentation/settings/cubit/app_palette_cubit.dart';
import '../presentation/settings/cubit/theme_cubit.dart';
import '../presentation/shell/page/main_shell_page.dart';
import '../presentation/theme/walk_theme.dart';
import '../presentation/walk/cubit/step_goal_cubit.dart';
import 'alarm_ring_listener.dart';
import 'ring_screen.dart';

/// 울림 화면을 화면 밖(알람 스트림)에서 띄우려고 전역으로 둔다.
final walkNavigatorKey = GlobalKey<NavigatorState>();

class WalkApp extends StatefulWidget {
  const WalkApp({super.key});

  @override
  State<WalkApp> createState() => _WalkAppState();
}

class _WalkAppState extends State<WalkApp> {
  late final _theme = ThemeCubit(getIt<SettingsRepository>());
  late final _palette = AppPaletteCubit(getIt<SettingsRepository>());
  late final _goal = StepGoalCubit(getIt<SettingsRepository>());
  late final _ringListener = AlarmRingListener(
    navigatorKey: walkNavigatorKey,
    isRinging: AlarmRingListener.packageIsRinging,
    screen: getIt<RingScreen>(),
    routeFor: (packageId) => MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => AlarmRingingPage(packageId: packageId),
    ),
  );

  @override
  void initState() {
    super.initState();
    _ringListener.start();
  }

  @override
  void dispose() {
    _ringListener.dispose();
    _theme.close();
    _palette.close();
    _goal.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _theme),
        BlocProvider.value(value: _palette),
        BlocProvider.value(value: _goal),
      ],
      child: Builder(
        builder: (context) {
          final mode = context.watch<ThemeCubit>().state;
          final palette = context.watch<AppPaletteCubit>().state;
          return MaterialApp(
            navigatorKey: walkNavigatorKey,
            navigatorObservers: [appRouteObserver],
            onGenerateTitle: (context) =>
                AppLocalizations.of(context).walkAppTitle,
            theme: WalkTheme.light(palette),
            darkTheme: WalkTheme.dark(palette),
            themeMode: themeModeOf(mode),
            // 앱 색 · 라이트 ↔ 다크 모두 이 전환을 탄다.
            themeAnimationStyle: AppMotion.enabled(context)
                ? const AnimationStyle(
                    duration: AppMotion.long,
                    curve: AppMotion.recolor,
                  )
                : AnimationStyle.noAnimation,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            debugShowCheckedModeBanner: false,
            home: const MainShellPage(),
          );
        },
      ),
    );
  }
}

ThemeMode themeModeOf(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => ThemeMode.system,
  AppThemeMode.light => ThemeMode.light,
  AppThemeMode.dark => ThemeMode.dark,
};

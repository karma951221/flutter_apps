import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';

import '../presentation/session/cubit/session_cubit.dart';
import '../presentation/theme/modak_theme.dart';
import 'router/app_router.dart';

/// 모닥 앱 셸 — 앱 전역 [SessionCubit] 을 내려 주고, 라우터(인증 게이트)를 단다.
/// DI 조립이 끝난 뒤에만 만든다(bootstrap).
class ModakApp extends StatefulWidget {
  const ModakApp({super.key});

  @override
  State<ModakApp> createState() => _ModakAppState();
}

class _ModakAppState extends State<ModakApp> {
  late final SessionCubit _session = getIt<SessionCubit>();
  late final GoRouter _router = createRouter(session: _session);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _session,
      child: MaterialApp.router(
        title: '모닥',
        theme: ModakTheme.light(),
        darkTheme: ModakTheme.dark(),
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    );
  }
}

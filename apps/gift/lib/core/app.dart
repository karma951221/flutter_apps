import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';

import '../presentation/theme/gift_theme.dart';
import 'router/app_router.dart';

/// 선물장부 앱 셸. DI 조립이 끝난 뒤에만 만든다(bootstrap).
class GiftApp extends StatefulWidget {
  const GiftApp({super.key});

  /// v1 은 한국어만 낸다. 화면 문구가 한국어라 기기 언어를 따르면 실패 문구만 다른 말이 된다.
  static const locale = Locale('ko');

  @override
  State<GiftApp> createState() => _GiftAppState();
}

class _GiftAppState extends State<GiftApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: '선물장부',
    theme: GiftTheme.light(),
    darkTheme: GiftTheme.dark(),
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locale: GiftApp.locale,
    supportedLocales: const [GiftApp.locale],
    routerConfig: _router,
  );
}

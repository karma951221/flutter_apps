import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../presentation/theme/modak_theme.dart';

/// 모닥 앱 셸. 1단계는 화면 없이 기능만이라(기획서 §8) 가운데 이름만 둔다 —
/// 라우터 · 스플래시 · 로그인은 2단계에서 붙인다.
class ModakApp extends StatelessWidget {
  const ModakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '모닥',
      theme: ModakTheme.light(),
      darkTheme: ModakTheme.dark(),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('ko'), Locale('en'), Locale('ja')],
      home: const Scaffold(body: Center(child: Text('모닥'))),
    );
  }
}

import 'package:flutter/material.dart';

import '../presentation/startup/connection_failed_app.dart';
import 'app.dart';
import 'di/injection.dart';
import 'supabase/supabase_initializer.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await _start());
}

/// Supabase 초기화 → DI 조립 → 앱. 초기화가 실패하면 다시 시도 화면을 띄우고,
/// 다시 시도가 성공하면 그때 DI 를 조립해 앱으로 바꾼다(기획서 §4).
Future<Widget> _start() async {
  final client = await initializeSupabase();
  if (client == null) {
    return ConnectionFailedApp(
      onRetry: () async {
        if (await initializeSupabase() == null) return false;
        await configureDependencies();
        runApp(const ModakApp());
        return true;
      },
    );
  }
  await configureDependencies();
  return const ModakApp();
}

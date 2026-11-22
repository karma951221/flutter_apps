import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../theme/modak_theme.dart';

/// Supabase 초기화가 실패했을 때의 앱 — "연결할 수 없어요 · 다시 시도"(기획서 §4).
///
/// 이 시점엔 DI · l10n 이 없어 문구를 한국어로 적는다. v1 은 한국어만 낸다(design.md 결정 기록).
/// [onRetry] 가 true 를 돌려주면 bootstrap 이 이미 앱을 바꿨다. false 면 그대로 남는다.
class ConnectionFailedApp extends StatelessWidget {
  const ConnectionFailedApp({super.key, required this.onRetry});

  final Future<bool> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ModakTheme.light(),
      darkTheme: ModakTheme.dark(),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ko'),
      supportedLocales: const [Locale('ko')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: ConnectionFailedPage(onRetry: onRetry),
    );
  }
}

class ConnectionFailedPage extends StatefulWidget {
  const ConnectionFailedPage({super.key, required this.onRetry});

  final Future<bool> Function() onRetry;

  @override
  State<ConnectionFailedPage> createState() => _ConnectionFailedPageState();
}

class _ConnectionFailedPageState extends State<ConnectionFailedPage> {
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    final recovered = await widget.onRetry();
    if (!recovered && mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '연결할 수 없어요',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton.primary(
                  label: '다시 시도',
                  isLoading: _retrying,
                  onPressed: _retrying ? null : _retry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

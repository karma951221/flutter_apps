import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:modak/presentation/session/cubit/session_cubit.dart';
import 'package:modak/presentation/theme/modak_theme.dart';

/// 페이지를 라우터 없이 띄운다. [session] 을 넘기면 앱 루트처럼 위에서 내려 준다.
///
/// [disableAnimations] 는 시스템 '애니메이션 줄이기' 를 흉내 낸다.
Future<void> pumpApp(
  WidgetTester tester,
  Widget home, {
  SessionCubit? session,
  bool disableAnimations = false,
  bool settle = true,
}) async {
  Widget app = MaterialApp(
    theme: ModakTheme.light(),
    locale: const Locale('ko'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: disableAnimations
        ? (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          )
        : null,
    home: home,
  );
  if (session != null) app = BlocProvider.value(value: session, child: app);
  await tester.pumpWidget(app);
  if (settle) await tester.pumpAndSettle();
}

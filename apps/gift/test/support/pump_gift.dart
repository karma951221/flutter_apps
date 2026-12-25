import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift/core/app.dart';
import 'package:gift/core/di/register_module.dart';
import 'package:gift/core/router/app_router.dart';
import 'package:gift/domain/person/usecase/person_use_case.dart';
import 'package:gift/domain/record/usecase/record_use_case.dart';
import 'package:gift/presentation/theme/gift_theme.dart';
import 'package:l10n/l10n.dart';
import 'package:permission/permission.dart';

import 'fakes.dart';

/// 진짜 라우터와 메모리 DB 로 앱을 띄운다. 연락처와 권한만 가짜다.
Future<TestApp> pumpGift(
  WidgetTester tester, {
  String location = GiftPaths.home,
  Future<void> Function(TestApp app)? seed,
  FakePermissionSource? permission,
  ThemeData? theme,
}) async {
  // 흔한 폰 크기. 기본 800x600 은 아래 버튼이 가린다.
  tester.view.physicalSize = const Size(400, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final app = TestApp();
  await seed?.call(app);
  getIt
    ..registerSingleton<Clock>(app.clock)
    ..registerSingleton<PersonUseCase>(app.people)
    ..registerSingleton<RecordUseCase>(app.records)
    ..registerSingleton<PermissionRequester>(
      PermissionRequester(permission ?? FakePermissionSource()),
      instanceName: contactsPermission,
    );
  final router = createRouter(initialLocation: location);
  addTearDown(() async {
    router.dispose();
    await getIt.reset();
    await app.close();
  });
  await tester.pumpWidget(
    MaterialApp.router(
      theme: theme ?? GiftTheme.light(),
      locale: GiftApp.locale,
      supportedLocales: const [GiftApp.locale],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

Finder field(String label) => find.widgetWithText(TextField, label);

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

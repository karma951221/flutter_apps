import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/gift/ledger/repository/last_event_type_store.dart';
import 'package:walk/domain/gift/ledger/usecase/ledger_use_case.dart';
import 'package:walk/domain/gift/note/usecase/note_use_case.dart';
import 'package:walk/domain/gift/person/contacts_permission.dart';
import 'package:walk/domain/gift/person/usecase/person_use_case.dart';
import 'package:walk/domain/gift/record/usecase/record_use_case.dart';
import 'package:walk/presentation/gift/home/page/gift_page.dart';
import 'package:walk/presentation/gift/home/page/give_and_take_page.dart';
import 'package:walk/presentation/gift/home/widget/gift_menu.dart';
import 'package:walk/presentation/gift/home/widget/gift_new_record_button.dart';
import 'package:walk/presentation/theme/walk_theme.dart';

import 'gift_fakes.dart';

/// 메모리 DB 로 선물 화면을 띄운다. 앱바의 ⋮ 와 ＋ 는 셸처럼 밖에서 단다. 연락처와 권한만 가짜다.
/// [open] 이 있으면 그 화면까지 열고 돌려준다.
Future<TestApp> pumpGift(
  WidgetTester tester, {
  Future<Object?> Function(BuildContext context)? open,
  Future<void> Function(TestApp app)? seed,
  FakePermissionSource? permission,
  Locale locale = const Locale('ko'),
  Size size = const Size(400, 860),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final app = await _register(seed: seed, permission: permission);
  await tester.pumpWidget(
    MaterialApp(
      theme: WalkTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        appBar: AppBar(actions: const [GiftMenu()]),
        floatingActionButton: const GiftNewRecordButton(),
        body: const GiftPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (open != null) {
    open(tester.element(find.byType(GiftPage))).ignore();
    await tester.pumpAndSettle();
  }
  return app;
}

/// 주고받기 첫 화면. 앱바와 ＋ 는 도구 탭 · 셸의 것이라 여기에는 없다.
Future<TestApp> pumpGiveAndTake(
  WidgetTester tester, {
  Future<void> Function(TestApp app)? seed,
  Locale locale = const Locale('ko'),
  Size size = const Size(400, 860),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final app = await _register(seed: seed);
  await tester.pumpWidget(
    MaterialApp(
      theme: WalkTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const Scaffold(body: GiveAndTakePage()),
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

/// 메모리 DB 를 만들어 [seed] 를 채우고 화면이 주입받는 것을 등록한다.
Future<TestApp> _register({
  Future<void> Function(TestApp app)? seed,
  FakePermissionSource? permission,
}) async {
  final app = TestApp();
  await seed?.call(app);
  getIt
    ..registerSingleton<Clock>(app.clock)
    ..registerSingleton<PersonUseCase>(app.people)
    ..registerSingleton<RecordUseCase>(app.records)
    ..registerSingleton<NoteUseCase>(app.notes)
    ..registerSingleton<LedgerUseCase>(app.ledger)
    ..registerSingleton<LastEventTypeStore>(app.lastEventType)
    ..registerSingleton<PermissionRequester>(
      PermissionRequester(permission ?? FakePermissionSource()),
      instanceName: contactsPermission,
    );
  addTearDown(() async {
    await getIt.reset();
    await app.close();
  });
  return app;
}

Finder field(String label) => find.widgetWithText(TextField, label);

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// 앱바의 ⋮ 를 열고 [item] 을 고른다.
Future<void> tapMenu(WidgetTester tester, String item) async {
  await tester.tap(find.byIcon(Icons.more_vert).last);
  await tester.pumpAndSettle();
  await tapText(tester, item);
}

Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).last);
  await tester.pumpAndSettle();
}

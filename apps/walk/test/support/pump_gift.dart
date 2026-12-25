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

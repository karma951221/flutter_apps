import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/usecase/series_edit.dart';
import 'package:walk/presentation/schedule/widget/edit_scope_dialog.dart';

import '../schedule_test_app.dart';

void main() {
  EditScope? picked;
  var closed = false;

  Future<void> open(
    WidgetTester tester,
    Set<EditScope> scopes, {
    Locale locale = const Locale('ko'),
    bool dark = false,
    double textScale = 1,
  }) async {
    picked = null;
    closed = false;
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AppButton.primary(
          label: '열기',
          onPressed: () => unawaited(
            EditScopeDialog.show(
              context,
              title: '어디까지 고칠까요?',
              scopes: scopes,
            ).then((v) {
              picked = v;
              closed = true;
            }),
          ),
        ),
      ),
      locale: locale,
      dark: dark,
      textScale: textScale,
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  const labels = {
    EditScope.thisOne: '이 일정만',
    EditScope.following: '이후 모두',
    EditScope.all: '모두',
  };

  for (final scopes in [
    EditScope.values.toSet(),
    {EditScope.thisOne, EditScope.all},
    {EditScope.following, EditScope.all},
  ]) {
    testWidgets('고를 수 있는 것만 — $scopes', (tester) async {
      await open(tester, scopes);
      for (final MapEntry(key: scope, value: text) in labels.entries) {
        expect(
          find.text(text),
          scopes.contains(scope) ? findsOneWidget : findsNothing,
        );
      }
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      for (final scope in scopes) {
        await open(tester, scopes);
        await tester.tap(find.text(labels[scope]!));
        await tester.pumpAndSettle();
        expect(picked, scope);
      }
    });
  }

  testWidgets('취소하거나 바깥을 누르면 null', (tester) async {
    await open(tester, EditScope.values.toSet());
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect((closed, picked), (true, null));

    await open(tester, EditScope.values.toSet());
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    expect((closed, picked), (true, null));
  });

  testWidgets('줄마다 누를 수 있는 것으로 읽힌다', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, EditScope.values.toSet());
    for (final text in labels.values) {
      expect(
        tester.getSemantics(find.text(text)),
        isSemantics(label: text, hasTapAction: true),
      );
    }
    handle.dispose();
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배 · 다크에서 넘치지 않는다($locale)', (tester) async {
      await open(
        tester,
        EditScope.values.toSet(),
        locale: locale,
        dark: true,
        textScale: 1.3,
      );
      expect(find.byType(AppListTile), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });
  }
}

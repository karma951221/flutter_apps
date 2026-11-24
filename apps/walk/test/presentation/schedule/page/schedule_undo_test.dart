import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/presentation/schedule/page/schedule_undo.dart';

import '../schedule_test_app.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Future<bool> Function() undo, {
    Locale locale = const Locale('ko'),
  }) async {
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AppButton.primary(
          label: '열기',
          onPressed: () => showScheduleUndo(
            Navigator.of(context).context,
            message: '일정을 고쳤어요',
            undo: undo,
          ),
        ),
      ),
      locale: locale,
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  testWidgets('눌러야 되돌린다 — 되면 말없이 닫힌다', (tester) async {
    var undone = 0;
    await show(tester, () async {
      undone++;
      return true;
    });
    expect(undone, 0);
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('5초 동안 보인다', (tester) async {
    await show(tester, () async => true);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('되돌리기'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('되돌리기'), findsNothing);
  });

  testWidgets('그사이 바뀌었으면 알린다', (tester) async {
    await show(tester, () async => false);
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('그사이 일정이 바뀌어 되돌리지 않았어요'), findsOneWidget);
  });

  testWidgets('던지면 알린다', (tester) async {
    await show(tester, () async => throw Exception('disk'));
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('되돌리지 못했어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

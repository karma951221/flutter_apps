import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/presentation/schedule/widget/category_color_picker.dart';

import '../schedule_test_app.dart';

void main() {
  Future<List<int>> pump(
    WidgetTester tester, {
    int selected = 2,
    Locale locale = const Locale('ko'),
  }) async {
    final picked = <int>[];
    await pumpScheduleApp(
      tester,
      CategoryColorPicker(selected: selected, onChanged: picked.add),
      locale: locale,
    );
    return picked;
  }

  testWidgets('여덟 색 — 낭독 이름이 있고 누르는 자리가 48dp 이상', (tester) async {
    final handle = tester.ensureSemantics();
    final picked = await pump(tester);
    const names = ['파랑', '빨강', '초록', '주황', '보라', '청록', '분홍', '올리브'];
    for (final name in names) {
      final color = find.bySemanticsLabel(name);
      expect(color, findsOneWidget, reason: name);
      await tester.tap(color);
    }
    expect(picked, [0, 1, 2, 3, 4, 5, 6, 7]);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('고른 색 하나에만 체크 · 낭독 선택됨', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('초록')),
      isSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('파랑')),
      isSemantics(isSelected: false),
    );
    handle.dispose();
  });

  testWidgets('범위 밖 색이면 0번을 고른 것으로 본다', (tester) async {
    await pump(tester, selected: 99);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  for (final (locale, first) in [('en', 'Blue'), ('ja', '青')]) {
    testWidgets('낭독 이름은 화면 언어로($locale)', (tester) async {
      await pump(tester, locale: Locale(locale));
      expect(find.bySemanticsLabel(first), findsOneWidget);
    });
  }
}

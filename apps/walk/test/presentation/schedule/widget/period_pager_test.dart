import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/presentation/schedule/widget/period_pager.dart';

import '../schedule_test_app.dart';

void main() {
  /// cubit 처럼 쪽을 밖에서 쥔다. 알린 쪽은 목록에 쌓인다.
  Future<(ValueNotifier<int>, List<int>)> pump(WidgetTester tester) async {
    final page = ValueNotifier(10);
    addTearDown(page.dispose);
    final reported = <int>[];
    await pumpScheduleApp(
      tester,
      ValueListenableBuilder(
        valueListenable: page,
        builder: (_, value, _) => PeriodPager(
          page: value,
          onPageChanged: (p) {
            reported.add(p);
            page.value = p;
          },
          itemBuilder: (_, p) => Center(child: Text('쪽 $p')),
        ),
      ),
    );
    return (page, reported);
  }

  testWidgets('처음엔 받은 쪽 — 알리지 않는다', (tester) async {
    final (_, reported) = await pump(tester);
    expect(find.text('쪽 10'), findsOneWidget);
    expect(reported, isEmpty);
  });

  testWidgets('밀면 한 번씩 알린다', (tester) async {
    final (_, reported) = await pump(tester);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(reported, [11]);
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect(reported, [11, 10]);
    expect(find.text('쪽 10'), findsOneWidget);
  });

  testWidgets('밖에서 바꾸면 따라가고, 멀거나 빠르게 바꿔도 되알리지 않는다', (tester) async {
    final (page, reported) = await pump(tester);
    for (final p in [11, 12, 13]) {
      page.value = p;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();
    expect(find.text('쪽 13'), findsOneWidget);
    page.value = 3;
    await tester.pumpAndSettle();
    expect(find.text('쪽 3'), findsOneWidget);
    expect(reported, isEmpty);
  });
}

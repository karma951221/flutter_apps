import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/presentation/schedule/widget/category_dot.dart';
import 'package:walk/presentation/theme/schedule_colors.dart';

import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  Color? bandColor(WidgetTester tester) =>
      (tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(CategoryDot),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration)
          .color;

  testWidgets('분류 색을 테마 밝기에 맞춰 그린다', (tester) async {
    final work = eventCategory('work', color: 3);
    await pumpScheduleApp(tester, CategoryDot(work));
    expect(bandColor(tester), ScheduleColors.light.of(3));

    await pumpScheduleApp(tester, CategoryDot(work), dark: true);
    await tester.pumpAndSettle();
    expect(bandColor(tester), ScheduleColors.dark.of(3));
  });

  testWidgets('화면 낭독은 분류 이름', (tester) async {
    await pumpScheduleApp(tester, CategoryDot(eventCategory('w', name: '업무')));
    expect(find.bySemanticsLabel('업무'), findsOneWidget);
  });

  test('이름이 빈 기본 분류는 "내 일정", 이름을 지었으면 그 이름', () {
    final l10n = lookupAppLocalizations(const Locale('ko'));
    expect(categoryLabel(l10n, defaultCategory), '내 일정');
    expect(categoryLabel(l10n, defaultCategory.copyWith(name: '나')), '나');
    expect(categoryLabel(l10n, eventCategory('w', name: '업무')), '업무');
  });
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/walk/entity/daily_activity.dart';
import 'package:walk/presentation/walk/widget/step_goal_ring.dart';
import 'package:walk/presentation/walk/widget/today_compact_bar.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        disableAnimations: true,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

DailyActivity _activity(int steps) =>
    DailyActivity(date: DateTime(2026, 10, 3), steps: steps);

void main() {
  testWidgets('작은 링 · 오늘 걸음 · 목표와 백분율을 한 줄에, 누르면 펼친다', (tester) async {
    var expanded = 0;
    await _pump(
      tester,
      TodayCompactBar(
        activity: _activity(7240),
        goal: 10000,
        onExpand: () => expanded++,
      ),
    );

    expect(find.text('7,240 걸음'), findsOneWidget);
    expect(find.text('목표 10,000 걸음 · 72%'), findsOneWidget);
    final ring = tester.widget<StepGoalRing>(find.byType(StepGoalRing));
    expect(ring.ratio, closeTo(0.724, 0.001));
    expect(ring.size, AppSpacing.xl);
    // 링 · 글자가 한 줄(같은 높이 안)에 있다.
    expect(
      tester.getCenter(find.byType(StepGoalRing)).dy,
      closeTo(tester.getCenter(find.byType(Row)).dy, 1),
    );

    await tester.tap(find.byType(TodayCompactBar));
    expect(expanded, 1);
  });

  testWidgets('글자를 키워도 한 줄씩 — 높이가 걸음 수와 상관없다', (tester) async {
    Future<double> heightFor(int steps) async {
      await _pump(
        tester,
        SizedBox(
          width: 200,
          child: TodayCompactBar(activity: _activity(steps), goal: 10000),
        ),
        textScale: 1.6,
      );
      expect(tester.takeException(), isNull);
      final texts = tester.widgetList<Text>(
        find.descendant(
          of: find.byType(TodayCompactBar),
          matching: find.byType(Text),
        ),
      );
      expect(texts, hasLength(2));
      for (final text in texts) {
        expect(text.maxLines, 1);
        expect(text.overflow, TextOverflow.ellipsis);
      }
      return tester.getSize(find.byType(TodayCompactBar)).height;
    }

    expect(await heightFor(12), await heightFor(1234567));
  });
}

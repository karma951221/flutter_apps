import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/diary/entity/spot.dart';
import 'package:walk/presentation/map/widget/spot_ranking_sheet.dart';

SpotSummary _summary(String id, String? name, int count, {int lastDay = 10}) =>
    SpotSummary(
      spot: Spot(
        id: id,
        name: name,
        lat: 37.5,
        lng: 127,
        anchorLat: 37.5,
        anchorLng: 127,
        radiusM: 150,
        createdAt: DateTime(2026, 10, 1),
      ),
      count: count,
      firstAt: DateTime(2026, 10, 3),
      lastAt: DateTime(2026, 10, lastDay),
    );

void main() {
  Future<void> open(WidgetTester tester, List<SpotSummary> spots) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => SpotRankingSheet.show(
                  context,
                  spots: spots,
                  periodLabel: '10월',
                  now: DateTime(2026, 12, 17),
                ),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  testWidgets('순위 · 이름(없으면 이름 없는 곳) · 기록 수 · 기간을 보인다', (tester) async {
    final spots = [_summary('a', '서울숲', 5), _summary('b', null, 2)];
    await open(tester, spots);

    expect(find.text('기록 많은 곳'), findsOneWidget);
    expect(find.text('10월 · 일기 기록 수 순'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('서울숲'), findsOneWidget);
    expect(find.text('이름 없는 곳'), findsOneWidget);
    expect(find.text('기록 5개 · 10월 3일 ~ 10월 10일'), findsOneWidget);
  });

  testWidgets('행을 누르면 그 장소를 돌려준다', (tester) async {
    final spots = [_summary('a', '서울숲', 5)];
    SpotSummary? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => picked = await SpotRankingSheet.show(
                context,
                spots: spots,
                periodLabel: '10월',
                now: DateTime(2026, 12, 17),
              ),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('spot-rank-a')));
    await tester.pumpAndSettle();

    expect(picked, spots.single);
  });

  testWidgets('비었으면 안내', (tester) async {
    await open(tester, const []);
    expect(find.text('이 기간에 장소가 붙은 기록이 없어요'), findsOneWidget);
  });
}

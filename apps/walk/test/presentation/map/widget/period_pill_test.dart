import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart' hide DayPeriod;
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/diary/entity/story.dart';
import 'package:walk/domain/location/entity/map_period.dart';
import 'package:walk/presentation/map/widget/period_header.dart';

/// 지도 위 기간 알약 · 기간 고르기 시트가 좁은 폭(360dp) · 큰 글자(1.3배) · ko/en/ja 에서
/// 넘치지 않는지. 알약은 지도 탭처럼 오른쪽 버튼 열 폭을 비운 자리에 놓는다.
void main() {
  final now = DateTime(2026, 9, 30, 9);
  const width = 360.0;
  const right = AppSpacing.sm * 2 + kMinInteractiveDimension;

  Future<void> pump(
    WidgetTester tester,
    Locale locale,
    Widget Function(BuildContext context) child,
  ) async {
    await tester.binding.setSurfaceSize(const Size(width, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: Scaffold(body: Builder(builder: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget placed(MapPeriod period) => Stack(
    children: [
      Positioned(
        top: AppSpacing.sm,
        left: AppSpacing.sm,
        right: right,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: PeriodPill(
            period: period,
            now: now,
            onChanged: (_) {},
            onPickKind: () {},
          ),
        ),
      ),
    ],
  );

  final story = MapPeriod.story(
    Story(
      id: 'long',
      title: '아주 긴 제목의 여름 제주 · 부산 · 강릉 한 바퀴 여행 기록',
      status: StoryStatus.open,
      startedAt: DateTime(2026, 9, 1),
      createdAt: DateTime(2026, 9, 1),
    ),
  );
  final periods = <String, MapPeriod>{
    'day': MapPeriod.day(DateTime(2026, 9, 27)),
    'month': const MapPeriod.month(2026, 12),
    'story': story,
  };

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    for (final MapEntry(key: name, value: period) in periods.entries) {
      testWidgets('pill fits at 360dp x1.3 — ${locale.languageCode} $name', (
        tester,
      ) async {
        await pump(tester, locale, (_) => placed(period));

        expect(tester.takeException(), isNull);
        final pill = tester.getRect(find.byKey(const Key('map-period-pill')));
        expect(pill.left, AppSpacing.sm);
        expect(pill.right, lessThanOrEqualTo(width - right + 0.5));
        expect(pill.height, lessThanOrEqualTo(kMinInteractiveDimension + 0.5));
        // 하루 · 한 달은 ‹ › 가 다 보인다(라벨만 줄어든다).
        if (period is! StoryPeriod) {
          expect(find.byKey(const Key('map-period-previous')), findsOneWidget);
          expect(find.byKey(const Key('map-period-next')), findsOneWidget);
        }
      });
    }

    testWidgets('period sheet fits at 360dp x1.3 — ${locale.languageCode}', (
      tester,
    ) async {
      await pump(
        tester,
        locale,
        (context) => Center(
          child: AppButton.text(
            label: 'open',
            onPressed: () =>
                showMapPeriodSheet(context, current: MapPeriodKind.month),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (final kind in MapPeriodKind.values) {
        expect(find.byKey(Key('map-period-${kind.name}')), findsOneWidget);
      }
      expect(
        tester
            .widget<AppSelectTile>(find.byKey(const Key('map-period-month')))
            .selected,
        isTrue,
      );
    });
  }

  testWidgets('sheet returns the picked kind', (tester) async {
    MapPeriodKind? picked;
    await pump(
      tester,
      const Locale('ko'),
      (context) => Center(
        child: AppButton.text(
          label: 'open',
          onPressed: () async => picked = await showMapPeriodSheet(
            context,
            current: MapPeriodKind.day,
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('스토리'));
    await tester.pumpAndSettle();

    expect(picked, MapPeriodKind.story);
  });
}

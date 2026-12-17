import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/presentation/map/widget/spot_sheet.dart';

import '../../../support/diary_fixtures.dart';

/// 지도의 장소 시트(스펙 2026-12-17) — 실제 저장소로 이름 · 기록 수 · 주소 · 목록 · 이름 바꾸기.
void main() {
  late DiaryHarness h;

  setUp(() {
    h = DiaryHarness(now: DateTime(2026, 12, 17, 9));
    getIt
      ..registerSingleton<DiaryRepository>(h.repository)
      ..registerSingleton<Clock>(h.clock);
  });
  tearDown(() async {
    await getIt.reset();
    await h.close();
  });

  Future<String> seed() async {
    final first = okValue(
      await h.repository.createEntry(
        entryDraft(
          body: '숲 산책',
          occurredAt: DateTime(2026, 12, 3, 10),
          location: const EntryLocation(
            placeName: '성수동1가',
            addressDetail: '서울특별시 성동구 성수동1가 685',
            lat: 37.5444,
            lng: 127.0374,
          ),
        ),
      ),
    );
    okValue(
      await h.repository.createEntry(
        entryDraft(
          body: '벤치',
          occurredAt: DateTime(2026, 12, 10, 15),
          location: const EntryLocation(lat: 37.5446, lng: 127.0375),
        ),
      ),
    );
    return first.location!.spotId!;
  }

  Future<void> open(WidgetTester tester, String spotId) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showSpotSheet(context, spotId: spotId),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  /// 시트를 내리고 drift 스트림이 닫으며 건 타이머까지 흘려보낸다.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('장소 이름 · 기록 수와 기간 · 자세한 주소 · 기록 목록(최신순)', (tester) async {
    final spotId = (await tester.runAsync(seed))!;
    await open(tester, spotId);

    expect(find.text('성수동1가'), findsOneWidget);
    expect(find.text('기록 2개 · 12월 3일 ~ 12월 10일'), findsOneWidget);
    expect(find.text('자세한 주소: 서울특별시 성동구 성수동1가 685'), findsOneWidget);
    final tiles = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('spot-sheet-entry-'),
    );
    expect(tiles, findsNWidgets(2));
    expect(find.text('벤치'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('벤치')).dy,
      lessThan(tester.getTopLeft(find.text('숲 산책')).dy),
    );
    await close(tester);
  });

  testWidgets('이름 바꾸기 — 다이얼로그에서 저장하면 시트 제목이 바뀐다', (tester) async {
    final spotId = (await tester.runAsync(seed))!;
    await open(tester, spotId);

    await tester.tap(find.byKey(const Key('spot-sheet-rename')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('spot-rename-field')), '서울숲');
    await tester.tap(find.byKey(const Key('spot-rename-save')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('서울숲'), findsWidgets);
    final spot = (await tester.runAsync(() => h.repository.spots()))!.single;
    expect(spot.name, '서울숲');
    await close(tester);
  });
}

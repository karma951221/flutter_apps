import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';
import 'package:walk/domain/diary/entity/spot.dart';
import 'package:walk/presentation/diary/widget/entry_place_sheet.dart';

const _mPerDegLat = 111194.93;

Spot _spot(String id, double metersNorth, {String? name}) => Spot(
  id: id,
  name: name,
  lat: 37.5 + metersNorth / _mPerDegLat,
  lng: 127,
  anchorLat: 37.5 + metersNorth / _mPerDegLat,
  anchorLng: 127,
  radiusM: 150,
  createdAt: DateTime(2026, 10, 1),
);

DiaryEntry _entry({String? spotId, String? address}) => DiaryEntry(
  id: 'e1',
  storyId: 'daily',
  body: '글',
  occurredAt: DateTime(2026, 10, 10),
  createdAt: DateTime(2026, 10, 10),
  updatedAt: DateTime(2026, 10, 10),
  location: EntryLocation(
    placeName: '서울숲',
    lat: 37.5,
    lng: 127,
    spotId: spotId,
    addressDetail: address,
  ),
  media: const [],
  tags: const [],
);

void main() {
  Future<EntryPlaceChoice?> open(
    WidgetTester tester,
    DiaryEntry entry,
    List<Spot> spots, {
    Key? tap,
  }) async {
    // 시트가 반만 열려도 따로 두기 행까지 그려지게 화면을 길게 둔다.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    EntryPlaceChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => choice = await EntryPlaceSheet.show(
                context,
                entry: entry,
                spots: spots,
              ),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    if (tap != null) {
      await tester.tap(find.byKey(tap));
      await tester.pumpAndSettle();
    }
    return choice;
  }

  testWidgets('주소 · 가까운 장소(거리순, 1km 안) · 따로 두기, 지금 장소에 체크', (tester) async {
    await open(tester, _entry(spotId: 'here', address: '성동구 뚝섬로 273'), [
      _spot('far', 5000, name: '먼 곳'),
      _spot('near', 300, name: '가까운 곳'),
      _spot('here', 0, name: '서울숲'),
    ]);

    expect(find.text('자세한 주소: 성동구 뚝섬로 273'), findsOneWidget);
    expect(find.text('먼 곳'), findsNothing);
    expect(find.text('300m 떨어진 곳'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('서울숲').last).dy,
      lessThan(tester.getTopLeft(find.text('가까운 곳')).dy),
    );
    final here = tester.widget<AppSelectTile>(
      find.byKey(const ValueKey('entry-place-spot-here')),
    );
    expect(here.selected, isTrue);
    final detach = tester.widget<AppSelectTile>(
      find.byKey(const Key('entry-place-detach')),
    );
    expect(detach.selected, isFalse);
  });

  testWidgets('장소를 누르면 그 id, 따로 두기는 null', (tester) async {
    final spots = [_spot('here', 0, name: '서울숲'), _spot('near', 300)];
    expect(
      await open(
        tester,
        _entry(spotId: 'here'),
        spots,
        tap: const ValueKey('entry-place-spot-near'),
      ),
      (spotId: 'near'),
    );
    expect(
      await open(
        tester,
        _entry(spotId: 'here'),
        spots,
        tap: const Key('entry-place-detach'),
      ),
      (spotId: null),
    );
  });

  test('candidates: 지금 장소는 멀어도 넣는다', () {
    final list = EntryPlaceSheet.candidates(_entry(spotId: 'far'), [
      _spot('far', 5000),
      _spot('near', 100),
    ]);
    expect(list.map((c) => c.spot.id), ['near', 'far']);
  });
}

import 'dart:io';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';
import 'package:walk/domain/diary/entity/spot.dart';
import 'package:walk/domain/diary/media/media_store.dart';
import 'package:walk/domain/location/entity/day_track.dart';
import 'package:walk/presentation/map/widget/entry_pin.dart';
import 'package:walk/presentation/map/widget/track_map.dart';

import '../../../support/stub_tile_provider.dart';

class _MockStore extends Mock implements MediaStore {}

Spot _spot(String id, double lat, {String? name}) => Spot(
  id: id,
  name: name,
  lat: lat,
  lng: 127.0,
  anchorLat: lat,
  anchorLng: 127.0,
  radiusM: 150,
  createdAt: DateTime(2026, 10, 1),
);

DiaryEntry _entry(String id, {required double lat, String? spotId}) =>
    DiaryEntry(
      id: id,
      storyId: 's',
      body: '본문 $id',
      occurredAt: DateTime(2026, 10, 10, 12),
      createdAt: DateTime(2026, 10, 10, 12),
      updatedAt: DateTime(2026, 10, 10, 12),
      location: EntryLocation(lat: lat, lng: 127.0, spotId: spotId),
      media: const [],
      tags: const [],
    );

SpotSummary _summary(Spot spot, int count) => SpotSummary(
  spot: spot,
  count: count,
  firstAt: DateTime(2026, 10, 1),
  lastAt: DateTime(2026, 10, 10),
);

void main() {
  setUp(() {
    final store = _MockStore();
    when(
      () => store.resolve(any()),
    ).thenAnswer((inv) => File('/fake/${inv.positionalArguments.single}'));
    getIt
      ..registerFactory<TileProvider>(StubTileProvider.new)
      ..registerSingleton<MediaStore>(store);
  });
  tearDown(() => getIt.reset());

  final openedSpots = <String>[];
  setUp(openedSpots.clear);

  Future<void> pump(
    WidgetTester tester,
    List<DiaryEntry> entries,
    List<SpotSummary> spots,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TrackMap(
            track: const DayTrack(segments: [], stays: []),
            spots: const [],
            entries: entries,
            diarySpots: spots,
            onOpenSpot: openedSpots.add,
            fitKey: 'month',
            onOpenEntry: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('장소에 묶인 기록은 장소마다 핀 하나(기록 수), 누르면 그 장소를 연다', (tester) async {
    final forest = _spot('forest', 37.5, name: '서울숲');
    final cafe = _spot('cafe', 37.6, name: '카페');
    await pump(
      tester,
      [
        _entry('a', lat: 37.5001, spotId: 'forest'),
        _entry('b', lat: 37.4999, spotId: 'forest'),
        _entry('c', lat: 37.5, spotId: 'forest'),
        _entry('d', lat: 37.6, spotId: 'cafe'),
        _entry('loose', lat: 37.7),
      ],
      [_summary(forest, 3), _summary(cafe, 1)],
    );

    expect(find.byKey(const ValueKey('map-spot-forest')), findsOneWidget);
    expect(find.byKey(const ValueKey('map-spot-cafe')), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    // 묶음 없는 기록은 예전 핀.
    expect(find.byKey(const ValueKey('map-pin-loose')), findsOneWidget);
    expect(find.bySemanticsLabel('서울숲, 기록 3개'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('map-spot-forest')));
    expect(openedSpots, ['forest']);
  });

  testWidgets('기록이 많은 장소의 핀이 더 크다', (tester) async {
    final big = _spot('big', 37.5, name: '큰 곳');
    final small = _spot('small', 37.7, name: '작은 곳');
    await pump(
      tester,
      [
        for (var i = 0; i < 9; i++) _entry('b$i', lat: 37.5, spotId: 'big'),
        _entry('s0', lat: 37.7, spotId: 'small'),
        _entry('s1', lat: 37.7, spotId: 'small'),
      ],
      [_summary(big, 9), _summary(small, 2)],
    );

    Size badge(String id) => tester.getSize(
      find
          .descendant(
            of: find.byKey(ValueKey('map-spot-$id')),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(badge('big').width, greaterThan(badge('small').width));
  });

  test('intensityOf: 하나면 0, 가장 많은 곳이 1, 로그 눈금', () {
    expect(SpotPin.intensityOf(1, 10), 0);
    expect(SpotPin.intensityOf(10, 10), 1);
    expect(SpotPin.intensityOf(5, 1), 0);
    expect(SpotPin.intensityOf(3, 9), closeTo(0.5, 1e-9));
  });
}

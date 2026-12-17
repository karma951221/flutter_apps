import 'package:core/core.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/diary/database/diary_database.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';
import 'package:walk/domain/diary/spot/spot_rule.dart';
import 'package:walk/domain/location/geo/geo_math.dart';

import '../../support/diary_fixtures.dart';

/// 스펙 2026-12-17 장소 묶음: 저장할 때 붙이기 · 고치기 · 옮기기 · 이름 바꾸기 · 집계 · 채우기.
void main() {
  late DiaryHarness h;

  setUp(() => h = DiaryHarness());
  tearDown(() => h.close());

  const lat0 = 37.5444;
  const lng0 = 127.0374;
  double north(double meters) => lat0 + meters / 111194.93;

  Future<String> create(
    EntryLocation? location, {
    DateTime? at,
    String body = '본문',
  }) async => okValue(
    await h.repository.createEntry(
      entryDraft(location: location, occurredAt: at, body: body),
    ),
  ).id;

  Future<EntryLocation?> locationOf(String id) async =>
      okValue(await h.repository.entry(id)).location;

  group('저장할 때 붙이기', () {
    test('좌표 있는 첫 기록은 그 이름 · 좌표로 새 장소를 만들고 자세한 주소를 남긴다', () async {
      final id = await create(
        const EntryLocation(
          placeName: '서울숲',
          addressDetail: '서울특별시 성동구 성수동1가 685',
          lat: lat0,
          lng: lng0,
        ),
      );

      final spots = await h.repository.spots();
      expect(spots, hasLength(1));
      expect(spots.single.name, '서울숲');
      expect(spots.single.radiusM, SpotRule.radiusM);
      final location = (await locationOf(id))!;
      expect(location.spotId, spots.single.id);
      expect(location.placeName, '서울숲');
      expect(location.addressDetail, '서울특별시 성동구 성수동1가 685');
    });

    test('반경 안의 다음 기록은 같은 장소에 붙고 장소 이름으로 보인다', () async {
      final first = await create(
        const EntryLocation(placeName: '서울숲', lat: lat0, lng: lng0),
      );
      final second = await create(
        EntryLocation(placeName: '성수동1가 뚝섬로', lat: north(100), lng: lng0),
      );

      final spots = await h.repository.spots();
      expect(spots, hasLength(1));
      expect(
        (await locationOf(second))!.spotId,
        (await locationOf(first))!.spotId,
      );
      expect((await locationOf(second))!.placeName, '서울숲');
    });

    test('반경 밖이면 새 장소', () async {
      await create(const EntryLocation(placeName: 'A', lat: lat0, lng: lng0));
      await create(EntryLocation(placeName: 'B', lat: north(151), lng: lng0));

      expect((await h.repository.spots()).map((s) => s.name), ['A', 'B']);
    });

    test('여러 장소의 반경 안이면 가장 가까운 장소', () async {
      await create(const EntryLocation(placeName: 'A', lat: lat0, lng: lng0));
      await create(EntryLocation(placeName: 'B', lat: north(200), lng: lng0));
      final id = await create(
        EntryLocation(placeName: '어딘가', lat: north(120), lng: lng0),
      );

      expect((await locationOf(id))!.placeName, 'B');
    });

    test('가운데는 이동 평균이되 처음 자리에서 반경의 절반을 넘지 않는다', () async {
      await create(const EntryLocation(placeName: 'A', lat: lat0, lng: lng0));
      for (var i = 0; i < 5; i++) {
        await create(EntryLocation(lat: north(140), lng: lng0));
      }
      final spot = (await h.repository.spots()).single;
      final drift = haversineMeters(lat0, lng0, spot.lat, spot.lng);
      expect(
        drift,
        lessThanOrEqualTo(SpotRule.radiusM * SpotRule.maxDriftRatio + 0.5),
      );
      expect(drift, greaterThan(60));
      expect(spot.anchorLat, lat0);
    });

    test('좌표 없이 이름만이면 이름이 같은 장소에 붙고, 없으면 묶지 않는다(만들지 않는다)', () async {
      final located = await create(
        const EntryLocation(placeName: '서울숲', lat: lat0, lng: lng0),
      );
      final named = await create(const EntryLocation(placeName: ' 서울숲 '));
      final other = await create(const EntryLocation(placeName: '집'));

      expect(
        (await locationOf(named))!.spotId,
        (await locationOf(located))!.spotId,
      );
      expect((await locationOf(other))!.spotId, isNull);
      expect(await h.repository.spots(), hasLength(1));
    });

    test('이름 없는 좌표로 만든 장소는 다음 기록의 이름으로 채운다', () async {
      final first = await create(const EntryLocation(lat: lat0, lng: lng0));
      expect((await h.repository.spots()).single.name, isNull);

      await create(EntryLocation(placeName: '서울숲', lat: north(30), lng: lng0));

      expect((await h.repository.spots()).single.name, '서울숲');
      // 먼저 쓴 기록은 이름 채우기(fillPlaceName)가 붙인다.
      expect((await locationOf(first))!.placeName, isNull);
    });
  });

  group('고치기', () {
    test('위치가 그대로면 옮겨 둔(뗀) 묶음을 지킨다', () async {
      final id = await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
      );
      okValue(await h.repository.assignSpot(id, null));
      final entry = okValue(await h.repository.entry(id));

      okValue(
        await h.repository.updateEntry(
          id,
          entryDraft(body: '고친 글', location: entry.location),
        ),
      );

      expect((await locationOf(id))!.spotId, isNull);
    });

    test('위치를 바꾸면 다시 붙이고, 비운 장소는 지운다', () async {
      final id = await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
      );
      okValue(
        await h.repository.updateEntry(
          id,
          entryDraft(
            location: EntryLocation(placeName: 'B', lat: north(500), lng: lng0),
          ),
        ),
      );

      final spots = await h.repository.spots();
      expect(spots.map((s) => s.name), ['B']);
      expect((await locationOf(id))!.spotId, spots.single.id);
    });

    test('위치를 빼면 묶음 · 주소도 빠진다', () async {
      final id = await create(
        const EntryLocation(
          placeName: 'A',
          addressDetail: '주소',
          lat: lat0,
          lng: lng0,
        ),
      );
      okValue(await h.repository.updateEntry(id, entryDraft()));

      expect(await locationOf(id), isNull);
      expect(await h.repository.spots(), isEmpty);
    });
  });

  group('옮기기 · 이름 바꾸기', () {
    test('다른 장소로 옮기면 그 장소 이름으로 보이고 빈 장소는 지운다', () async {
      final a = await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
      );
      final b = await create(
        EntryLocation(placeName: 'B', lat: north(300), lng: lng0),
      );
      final spotA = (await locationOf(a))!.spotId!;

      okValue(await h.repository.assignSpot(b, spotA));

      expect((await locationOf(b))!.placeName, 'A');
      expect((await h.repository.spots()).map((s) => s.id), [spotA]);
    });

    test('없는 장소 · 휴지통 기록은 notFound', () async {
      final id = await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
      );
      expect(
        errFailure(await h.repository.assignSpot(id, 'nope')),
        const Failure.notFound(),
      );
      await h.trashDirectly(id);
      expect(
        errFailure(await h.repository.assignSpot(id, null)),
        const Failure.notFound(),
      );
    });

    test('이름을 바꾸면 묶인 기록 모두의 장소 이름이 바뀌고 예전 이름은 집계에서 빠진다', () async {
      final a = await create(
        const EntryLocation(placeName: '성수동1가', lat: lat0, lng: lng0),
      );
      final b = await create(EntryLocation(lat: north(20), lng: lng0));
      final spotId = (await locationOf(a))!.spotId!;
      final updatedBefore = okValue(await h.repository.entry(a)).updatedAt;
      h.clock.advance(const Duration(hours: 1));

      final renamed = okValue(await h.repository.renameSpot(spotId, ' 서울숲 '));

      expect(renamed.name, '서울숲');
      expect((await locationOf(a))!.placeName, '서울숲');
      expect((await locationOf(b))!.placeName, '서울숲');
      expect(okValue(await h.repository.entry(a)).updatedAt, updatedBefore);
      expect(namedCounts(await h.repository.watchPlaceCounts().first), [
        '서울숲 2',
      ]);
    });

    test('빈 이름은 emptySpotName, 없는 장소는 notFound', () async {
      final a = await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
      );
      final spotId = (await locationOf(a))!.spotId!;
      expect(
        errFailure(await h.repository.renameSpot(spotId, '  ')),
        isDiaryFailure('emptySpotName'),
      );
      expect(
        errFailure(await h.repository.renameSpot('nope', 'B')),
        const Failure.notFound(),
      );
    });

    test('watchSpot 은 이름을 바꾸면 다시 내보낸다', () async {
      final a = await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
      );
      final spotId = (await locationOf(a))!.spotId!;
      final events = await recordEvents(h.repository.watchSpot(spotId));

      okValue(await h.repository.renameSpot(spotId, 'B'));
      await pumpEventQueue();

      expect(events.map((s) => s?.name), ['A', 'B']);
    });
  });

  group('집계', () {
    test('기간 안 기록 수 순 → 마지막 기록 최신순, 휴지통 제외, 처음 · 마지막 시각', () async {
      final day1 = DateTime(2026, 10, 1, 10);
      final day2 = DateTime(2026, 10, 2, 10);
      final day3 = DateTime(2026, 10, 3, 10);
      await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
        at: day1,
      );
      await create(
        EntryLocation(lat: north(10), lng: lng0),
        at: day3,
      );
      final trashed = await create(
        EntryLocation(lat: north(20), lng: lng0),
        at: day2,
      );
      await h.trashDirectly(trashed);
      await create(
        EntryLocation(placeName: 'B', lat: north(400), lng: lng0),
        at: day2,
      );
      await create(
        EntryLocation(placeName: 'C', lat: north(800), lng: lng0),
        at: day3,
      );

      final all = await h.repository.spotSummaries();
      expect(
        [for (final s in all) '${s.spot.name} ${s.count}'],
        ['A 2', 'C 1', 'B 1'],
      );
      expect(all.first.firstAt, day1);
      expect(all.first.lastAt, day3);

      final ranged = await h.repository.spotSummaries(
        from: DateTime(2026, 10, 2),
        to: DateTime(2026, 10, 2, 23, 59),
      );
      expect([for (final s in ranged) '${s.spot.name} ${s.count}'], ['B 1']);

      expect(await h.repository.spotSummaries(limit: 1), hasLength(1));
    });

    test('watchSpotEntries 는 그 장소의 기록 최신순(휴지통 제외)', () async {
      final a = await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
        at: DateTime(2026, 10, 1),
      );
      final b = await create(
        EntryLocation(lat: north(10), lng: lng0),
        at: DateTime(2026, 10, 2),
      );
      final spotId = (await locationOf(a))!.spotId!;

      expect(
        (await h.repository.watchSpotEntries(spotId).first).map((e) => e.id),
        [b, a],
      );
    });
  });

  group('채우기', () {
    test('이름 없는 장소의 기록에 이름이 오면 장소 · 같은 장소 기록 모두에 붙고 주소도 채운다', () async {
      final a = await create(const EntryLocation(lat: lat0, lng: lng0));
      final b = await create(EntryLocation(lat: north(30), lng: lng0));

      okValue(
        await h.repository.fillPlaceName(a, '서울숲', address: '성동구 뚝섬로 273'),
      );

      expect((await h.repository.spots()).single.name, '서울숲');
      expect((await locationOf(a))!.placeName, '서울숲');
      expect((await locationOf(a))!.addressDetail, '성동구 뚝섬로 273');
      expect((await locationOf(b))!.placeName, '서울숲');
      expect(await h.repository.entriesMissingPlaceName(), isEmpty);
    });

    test('영구 삭제로 기록이 모두 빠진 장소는 지운다', () async {
      final a = await create(
        const EntryLocation(placeName: 'A', lat: lat0, lng: lng0),
      );
      okValue(await h.repository.trashEntry(a));
      expect(await h.repository.spots(), hasLength(1));

      okValue(await h.repository.purgeAllTrash());

      expect(await h.repository.spots(), isEmpty);
    });
  });

  group('backfillSpots', () {
    Future<String> legacy(String? name, double lat, {DateTime? at}) async {
      final id = await create(
        EntryLocation(placeName: name, lat: lat, lng: lng0),
        at: at,
      );
      // 스키마 2 시절 기록처럼 묶음을 비운다.
      await (h.db.update(h.db.entries)..where((e) => e.id.equals(id))).write(
        const EntriesCompanion(spotId: Value(null)),
      );
      return id;
    }

    test('좌표 있고 묶음 없는 기록을 오래된 것부터 묶고, 다시 불러도 같다', () async {
      final a = await legacy('성수동1가', lat0, at: DateTime(2026, 9, 1));
      final b = await legacy('서울숲 입구', north(50), at: DateTime(2026, 9, 2));
      final c = await legacy('다른 곳', north(900), at: DateTime(2026, 9, 3));
      await h.db.delete(h.db.spots).go();
      await create(const EntryLocation(placeName: '집')); // 좌표 없음 — 대상 아님

      expect(await h.repository.backfillSpots(), 3);

      final spots = await h.repository.spots();
      expect(spots.map((s) => s.name), ['성수동1가', '다른 곳']);
      expect((await locationOf(b))!.spotId, (await locationOf(a))!.spotId);
      expect((await locationOf(b))!.placeName, '성수동1가');
      expect((await locationOf(c))!.spotId, spots.last.id);

      final before = [
        for (final id in [a, b, c]) (await locationOf(id))!.spotId,
      ];
      expect(await h.repository.backfillSpots(), 0);
      expect(await h.repository.spots(), hasLength(2));
      expect([
        for (final id in [a, b, c]) (await locationOf(id))!.spotId,
      ], before);
    });
  });
}

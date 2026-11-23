import 'package:core/core.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/location/database/location_database.dart';
import 'package:walk/data/location/drift_location_repository.dart';
import 'package:walk/domain/location/entity/location_point.dart';
import 'package:walk/domain/location/entity/record_mode.dart';

LocationPoint _p(
  int minute, {
  double lat = 37.5,
  double lng = 127.0,
  bool stillStart = false,
}) => LocationPoint(
  recordedAt: DateTime.utc(2026, 11, 8, 9, minute),
  lat: lat,
  lng: lng,
  accuracyM: 12,
  mode: RecordMode.normal,
  stillStart: stillStart,
);

void main() {
  late LocationDatabase db;
  late DriftLocationRepository repo;

  setUp(() {
    db = LocationDatabase(NativeDatabase.memory());
    repo = DriftLocationRepository(db, const Clock());
  });
  tearDown(() => db.close());

  test('insertAll ignores duplicates', () async {
    final points = [_p(0), _p(1), _p(2)];

    expect(await repo.insertAll(points), 3);
    expect(await repo.insertAll(points), 0);

    final all = await repo.pointsBetween(
      DateTime.utc(2026, 11, 8),
      DateTime.utc(2026, 11, 9),
    );
    expect(all, hasLength(3));
  });

  test('stillStart round trip', () async {
    await repo.insertAll([_p(0, stillStart: true), _p(1)]);

    final all = await repo.pointsBetween(
      DateTime.utc(2026, 11, 8),
      DateTime.utc(2026, 11, 9),
    );
    expect(all.map((p) => p.stillStart), [true, false]);
    expect(all.first.mode, RecordMode.normal);
    expect(all.first.accuracyM, 12);
    expect(
      all.first.recordedAt.isAtSameMomentAs(DateTime.utc(2026, 11, 8, 9)),
      isTrue,
    );
    expect(all.first.recordedAt.isUtc, isFalse);
  });

  test('pointsBetween is inclusive and ordered', () async {
    await repo.insertAll([_p(30), _p(10), _p(20), _p(40), _p(5)]);

    final got = await repo.pointsBetween(
      DateTime.utc(2026, 11, 8, 9, 10),
      DateTime.utc(2026, 11, 8, 9, 30),
    );

    expect(got.map((p) => p.recordedAt.toUtc().minute), [10, 20, 30]);
  });

  test('pointsAround adds one neighbour before and after the window', () async {
    await repo.insertAll([_p(0), _p(5), _p(10), _p(20), _p(30), _p(40)]);

    final got = await repo.pointsAround(
      DateTime.utc(2026, 11, 8, 9, 10),
      DateTime.utc(2026, 11, 8, 9, 30),
    );

    expect(got.map((p) => p.recordedAt.toUtc().minute), [5, 10, 20, 30, 40]);
  });

  test('pointsAround returns neighbours even with nothing inside', () async {
    await repo.insertAll([_p(0, stillStart: true), _p(50)]);

    final got = await repo.pointsAround(
      DateTime.utc(2026, 11, 8, 9, 10),
      DateTime.utc(2026, 11, 8, 9, 30),
    );

    expect(got.map((p) => p.recordedAt.toUtc().minute), [0, 50]);
    expect(got.first.stillStart, isTrue);
  });

  test('pointsAround without neighbours is just the window', () async {
    await repo.insertAll([_p(10), _p(20)]);

    final got = await repo.pointsAround(
      DateTime.utc(2026, 11, 8, 9, 10),
      DateTime.utc(2026, 11, 8, 9, 20),
    );

    expect(got.map((p) => p.recordedAt.toUtc().minute), [10, 20]);
  });

  test('purgeBefore deletes older points only', () async {
    await repo.insertAll([_p(0), _p(10), _p(20)]);

    final deleted = await repo.purgeBefore(DateTime.utc(2026, 11, 8, 9, 10));

    expect(deleted, 1);
    final left = await repo.pointsBetween(
      DateTime.utc(2026, 11, 8),
      DateTime.utc(2026, 11, 9),
    );
    expect(left.map((p) => p.recordedAt.toUtc().minute), [10, 20]);
  });

  test('deleteAll clears points and place names', () async {
    await repo.insertAll([_p(0)]);
    await repo.savePlaceName('37.500,127.000', '집');

    await repo.deleteAll();

    expect(await repo.hasAnyPoint(), isFalse);
    expect(await repo.placeName('37.500,127.000'), isNull);
  });

  group('deleteBetween', () {
    final from = DateTime(2026, 11, 8);
    final to = DateTime(2026, 11, 9);
    LocationPoint at(DateTime t, {double lat = 37.5}) => LocationPoint(
      recordedAt: t,
      lat: lat,
      lng: 127,
      mode: RecordMode.normal,
    );
    Future<List<LocationPoint>> all() =>
        repo.pointsBetween(DateTime(2026, 11, 1), DateTime(2026, 11, 30));

    test('현지 하루 [0시, 다음 날 0시) 만 지운다', () async {
      await repo.insertAll([
        at(DateTime(2026, 11, 7, 23, 59, 59, 999)),
        at(DateTime(2026, 11, 8)),
        at(DateTime(2026, 11, 8, 23, 59, 59, 999)),
        at(DateTime(2026, 11, 9)),
      ]);

      expect(await repo.deleteBetween(from, to), 2);

      expect(
        [for (final p in await all()) p.recordedAt],
        [DateTime(2026, 11, 7, 23, 59, 59, 999), DateTime(2026, 11, 9)],
      );
    });

    test('지운 기간의 점은 나중에 들어와도 받지 않는다(바깥 점은 받는다)', () async {
      await repo.deleteBetween(from, to);

      final added = await repo.insertAll([
        at(DateTime(2026, 11, 7, 23)),
        at(DateTime(2026, 11, 8)),
        at(DateTime(2026, 11, 8, 12)),
        at(DateTime(2026, 11, 9)),
      ]);

      expect(added, 2);
      expect(
        [for (final p in await all()) p.recordedAt],
        [DateTime(2026, 11, 7, 23), DateTime(2026, 11, 9)],
      );
    });

    test('지운 기간 앞 점에 erasedAfter 가 붙는다 — 마지막 점도', () async {
      await repo.insertAll([
        at(DateTime(2026, 11, 6, 12)),
        at(DateTime(2026, 11, 7, 12)),
        at(DateTime(2026, 11, 8, 12)),
        at(DateTime(2026, 11, 9, 12)),
      ]);
      await repo.deleteBetween(from, to);

      expect(
        [for (final p in await all()) p.erasedAfter],
        [false, true, false],
      );
      final around = await repo.pointsAround(from, to);
      expect([for (final p in around) p.erasedAfter], [true, false]);

      await repo.deleteBetween(DateTime(2026, 11, 9), DateTime(2026, 11, 10));
      expect([for (final p in await all()) p.erasedAfter], [false, true]);
    });

    test('경계 점을 넣고 장소 이름은 남긴다', () async {
      await repo.insertAll([at(DateTime(2026, 11, 8, 12))]);
      await repo.savePlaceName('37.500,127.000', '집');

      await repo.deleteBetween(
        from,
        to,
        boundary: [at(DateTime(2026, 11, 7, 23, 59, 59, 999)), at(to)],
      );

      expect(await all(), hasLength(2));
      expect(await repo.placeName('37.500,127.000'), '집');
    });

    test('보관 기간이 지난 지운 기간은 함께 치운다', () async {
      await repo.deleteBetween(from, to);

      await repo.purgeBefore(DateTime(2026, 11, 8, 12));
      expect(await db.select(db.erasedRanges).get(), hasLength(1));

      await repo.purgeBefore(DateTime(2026, 11, 10));
      expect(await db.select(db.erasedRanges).get(), isEmpty);
    });
  });

  test('deleteAll 뒤 늦게 들어온 옛 점은 받지 않는다', () async {
    await repo.insertAll([_p(0)]);

    await repo.deleteAll();

    expect(await repo.insertAll([_p(5)]), 0);
    final later = LocationPoint(
      recordedAt: DateTime.now().add(const Duration(minutes: 1)),
      lat: 37.5,
      lng: 127,
      mode: RecordMode.normal,
    );
    expect(await repo.insertAll([later]), 1);
  });

  test('placeName round trip', () async {
    expect(await repo.placeName('k'), isNull);

    await repo.savePlaceName('k', '카페');
    expect(await repo.placeName('k'), '카페');

    await repo.savePlaceName('k', '회사');
    expect(await repo.placeName('k'), '회사');
  });

  test('hasAnyPoint', () async {
    expect(await repo.hasAnyPoint(), isFalse);

    await repo.insertAll([_p(0)]);

    expect(await repo.hasAnyPoint(), isTrue);
  });
}

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../domain/location/entity/location_point.dart';
import '../../domain/location/repository/location_repository.dart';
import 'database/location_database.dart';

/// 시각은 UTC 로 저장하고 현지로 돌려준다.
@LazySingleton(as: LocationRepository)
class DriftLocationRepository implements LocationRepository {
  DriftLocationRepository(this._db, this._clock);

  final LocationDatabase _db;
  final Clock _clock;

  @override
  Future<int> insertAll(List<LocationPoint> points) async {
    if (points.isEmpty) return 0;
    return _db.transaction(() async {
      final erased = await _db.select(_db.erasedRanges).get();
      final before = await _count();
      await _insert([
        for (final p in points)
          if (!erased.any((r) => _contains(r, p.recordedAt))) p,
      ]);
      return await _count() - before;
    });
  }

  static bool _contains(ErasedRangeRow r, DateTime at) =>
      !at.isBefore(r.fromAt) && at.isBefore(r.untilAt);

  Future<void> _insert(List<LocationPoint> points) => _db.batch((b) {
    b.insertAll(_db.locationPoints, [
      for (final p in points)
        LocationPointsCompanion.insert(
          recordedAt: p.recordedAt.toUtc(),
          lat: p.lat,
          lng: p.lng,
          accuracyM: Value(p.accuracyM),
          mode: p.mode,
          stillStart: Value(p.stillStart),
        ),
    ], mode: InsertMode.insertOrIgnore);
  });

  Future<int> _count() async {
    final count = _db.locationPoints.id.count();
    final query = _db.selectOnly(_db.locationPoints)..addColumns([count]);
    return (await query.map((r) => r.read(count)).getSingle()) ?? 0;
  }

  @override
  Future<List<LocationPoint>> pointsBetween(DateTime from, DateTime to) =>
      _db.transaction(() async => _markErased(await _rowsBetween(from, to)));

  Future<List<LocationPointRow>> _rowsBetween(DateTime from, DateTime to) =>
      (_db.select(_db.locationPoints)
            ..where(
              (t) => t.recordedAt.isBetweenValues(from.toUtc(), to.toUtc()),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
          .get();

  /// 점 바로 뒤(다음 점 앞)에 지운 기간이 있으면 [LocationPoint.erasedAfter] 를 켠다. 시각 오름차순.
  Future<List<LocationPoint>> _markErased(List<LocationPointRow> rows) async {
    final erased = await _db.select(_db.erasedRanges).get();
    return [
      for (final (i, r) in rows.indexed)
        _toPoint(
          r,
          erasedAfter: erased.any(
            (e) =>
                e.untilAt.isAfter(r.recordedAt) &&
                (i + 1 == rows.length ||
                    e.fromAt.isBefore(rows[i + 1].recordedAt)),
          ),
        ),
    ];
  }

  @override
  Future<List<LocationPoint>> pointsAround(DateTime from, DateTime to) =>
      _db.transaction(() async {
        final before =
            await (_db.select(_db.locationPoints)
                  ..where((t) => t.recordedAt.isSmallerThanValue(from.toUtc()))
                  ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)])
                  ..limit(1))
                .getSingleOrNull();
        final inside = await _rowsBetween(from, to);
        final after =
            await (_db.select(_db.locationPoints)
                  ..where((t) => t.recordedAt.isBiggerThanValue(to.toUtc()))
                  ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)])
                  ..limit(1))
                .getSingleOrNull();
        return _markErased([?before, ...inside, ?after]);
      });

  LocationPoint _toPoint(
    LocationPointRow r, {
    required bool erasedAfter,
  }) => LocationPoint(
    recordedAt: r.recordedAt.toLocal(),
    lat: r.lat,
    lng: r.lng,
    accuracyM: r.accuracyM,
    mode: r.mode,
    stillStart: r.stillStart,
    erasedAfter: erasedAfter,
  );

  @override
  Future<bool> hasAnyPoint() async {
    final row = await (_db.select(
      _db.locationPoints,
    )..limit(1)).getSingleOrNull();
    return row != null;
  }

  @override
  Future<int> purgeBefore(DateTime cutoff) => _db.transaction(() async {
    // 남은 점과 닿지 않는 지운 기간은 더 쓸 데가 없다.
    await (_db.delete(
      _db.erasedRanges,
    )..where((t) => t.untilAt.isSmallerThanValue(cutoff.toUtc()))).go();
    return (_db.delete(
      _db.locationPoints,
    )..where((t) => t.recordedAt.isSmallerThanValue(cutoff.toUtc()))).go();
  });

  @override
  Future<int> deleteBetween(
    DateTime from,
    DateTime to, {
    List<LocationPoint> boundary = const [],
  }) => _db.transaction(() async {
    final deleted =
        await (_db.delete(_db.locationPoints)..where(
              (t) =>
                  t.recordedAt.isBiggerOrEqualValue(from.toUtc()) &
                  t.recordedAt.isSmallerThanValue(to.toUtc()),
            ))
            .go();
    await _insert(boundary);
    await _markRangeErased(from, to);
    return deleted;
  });

  Future<void> _markRangeErased(DateTime from, DateTime until) => _db
      .into(_db.erasedRanges)
      .insert(
        ErasedRangesCompanion.insert(
          fromAt: from.toUtc(),
          untilAt: until.toUtc(),
        ),
      );

  /// 지금까지를 통째로 지운 기간으로 남긴다 — 지우는 사이 수거 중이던 점 · 네이티브가 늦게 넘긴 점이
  /// 다시 들어오지 않게.
  @override
  Future<void> deleteAll() => _db.transaction(() async {
    await _db.delete(_db.locationPoints).go();
    await _db.delete(_db.placeNames).go();
    await _db.delete(_db.erasedRanges).go();
    await _markRangeErased(
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      _clock.now(),
    );
  });

  @override
  Future<String?> placeName(String gridKey) async {
    final row = await (_db.select(
      _db.placeNames,
    )..where((t) => t.gridKey.equals(gridKey))).getSingleOrNull();
    return row?.name;
  }

  @override
  Future<void> savePlaceName(String gridKey, String name) => _db
      .into(_db.placeNames)
      .insertOnConflictUpdate(
        PlaceNamesCompanion.insert(
          gridKey: gridKey,
          name: name,
          updatedAt: _clock.now().toUtc(),
        ),
      );
}

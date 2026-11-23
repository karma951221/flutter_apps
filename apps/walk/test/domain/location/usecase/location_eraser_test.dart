import 'dart:async';

import 'package:core/core.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/location/database/location_database.dart';
import 'package:walk/data/location/drift_location_repository.dart';
import 'package:walk/domain/location/entity/day_track.dart';
import 'package:walk/domain/location/entity/location_point.dart';
import 'package:walk/domain/location/entity/record_interval.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/entity/record_retention.dart';
import 'package:walk/domain/location/recorder/location_recorder.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';
import 'package:walk/domain/location/repository/location_preferences.dart';
import 'package:walk/domain/location/usecase/location_eraser.dart';
import 'package:walk/domain/location/usecase/location_sync.dart';
import 'package:walk/domain/location/usecase/open_end.dart';
import 'package:walk/domain/location/usecase/track_analyzer.dart';

class _Clock extends Clock {
  _Clock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}

class _Prefs implements LocationPreferences {
  @override
  RecordRetention get retention => RecordRetention.never;
  @override
  Future<void> setRetention(RecordRetention value) async {}
}

class _Recorder implements LocationRecorder {
  final inbox = <int, LocationPoint>{};
  final forgotten = <(DateTime, DateTime)>[];
  RecorderStatus current = const RecorderStatus.off();
  bool failDrain = false;

  /// 있으면 drain 이 점을 읽어 둔 채 여기서 멈춘다(수거 도중 지우기).
  Completer<void>? hold;

  void add(LocationPoint p) => inbox[inbox.length + 1] = p;

  @override
  Future<List<({int id, LocationPoint point})>> drain({
    int limit = 2000,
  }) async {
    if (failDrain) throw StateError('channel');
    final rows = [for (final e in inbox.entries) (id: e.key, point: e.value)];
    final wait = hold;
    hold = null;
    if (wait != null) await wait.future;
    return rows;
  }

  @override
  Future<void> ack(int upToId) async =>
      inbox.removeWhere((id, _) => id <= upToId);
  @override
  Future<void> clearInbox() async => inbox.clear();
  @override
  Future<void> forgetLastSaved(DateTime from, DateTime until) async =>
      forgotten.add((from, until));
  @override
  Future<RecorderStatus> status() async => current;
  @override
  Future<void> start(RecordMode mode) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> setInterval(RecordInterval interval) async {}
  @override
  Future<void> openBatterySettings() async {}
}

const _home = 37.5;
const _office = 37.6;

LocationPoint _p(DateTime at, double lat, {bool still = false}) =>
    LocationPoint(
      recordedAt: at,
      lat: lat,
      lng: 127,
      mode: RecordMode.normal,
      stillStart: still,
    );

void main() {
  late LocationDatabase db;
  late DriftLocationRepository repo;
  late _Recorder recorder;
  late _Clock clock;
  late LocationSync sync;
  late LocationEraser eraser;

  // 11/7(앞날) · 11/8(지울 날) · 11/9(뒷날).
  final prev = DateTime(2026, 11, 7);
  final day = DateTime(2026, 11, 8);
  final next = DateTime(2026, 11, 9);

  setUp(() {
    db = LocationDatabase(NativeDatabase.memory());
    clock = _Clock(DateTime(2026, 11, 10, 12));
    repo = DriftLocationRepository(db, clock);
    recorder = _Recorder();
    sync = LocationSync(recorder, repo, _Prefs(), clock);
    eraser = LocationEraser(sync, repo, recorder, clock);
  });
  tearDown(() => db.close());

  /// 지도 화면과 같은 계산.
  Future<DayTrack> trackOf(DateTime from, {int days = 1}) async {
    final to = DateTime(
      from.year,
      from.month,
      from.day + days,
    ).subtract(const Duration(milliseconds: 1));
    final points = await repo.pointsAround(from, to);
    return TrackAnalyzer().analyze(
      points,
      clipFrom: from,
      clipTo: to,
      openEnd: stayOpenEnd(points, recorder.current, clock.now()),
    );
  }

  test('그날 점만 지우고 앞뒤 날은 그대로다', () async {
    await repo.insertAll([
      _p(DateTime(2026, 11, 7, 12), _home),
      _p(DateTime(2026, 11, 8), _home),
      _p(DateTime(2026, 11, 8, 23, 59, 59), _home),
      _p(DateTime(2026, 11, 9, 12), _office),
    ]);

    expect(await eraser.eraseDays(day, day), isTrue);

    expect((await trackOf(day)).isEmpty, isTrue);
    expect((await trackOf(prev)).segments, hasLength(1));
    expect((await trackOf(next)).segments, hasLength(1));
  });

  test('여러 날을 한 번에 지운다', () async {
    for (var d = 7; d <= 9; d++) {
      await repo.insertAll([_p(DateTime(2026, 11, d, 12), _home)]);
    }

    expect(await eraser.eraseDays(prev, day), isTrue);

    expect((await trackOf(prev, days: 2)).isEmpty, isTrue);
    expect((await trackOf(next)).segments, hasLength(1));
  });

  test('아직 수거하지 않은 그날 점도 지운다 — 다음 수거에 되살아나지 않는다', () async {
    recorder.add(_p(DateTime(2026, 11, 8, 12), _home));

    expect(await eraser.eraseDays(day, day), isTrue);
    await sync.run();

    expect((await trackOf(day)).isEmpty, isTrue);
  });

  test('지우기 전에 읽어 둔 수거분이 늦게 저장돼도 되살아나지 않는다', () async {
    recorder.add(_p(DateTime(2026, 11, 8, 12), _home));
    final hold = recorder.hold = Completer<void>();
    // 지도가 따로 가진 수거(LocationSync 는 쓰는 곳마다 새 인스턴스다).
    final other = LocationSync(recorder, repo, _Prefs(), clock).run();
    await Future<void>.delayed(Duration.zero);

    await eraser.eraseDays(day, day);
    hold.complete();
    await other;

    expect((await trackOf(day)).isEmpty, isTrue);
  });

  test('오늘을 지우면 지금까지만 — 늦게 온 옛 점은 버리고 뒤의 점은 쌓인다', () async {
    clock.value = DateTime(2026, 11, 8, 10);
    await repo.insertAll([_p(DateTime(2026, 11, 8, 9), _office)]);

    await eraser.eraseDays(day, day);
    // 네이티브 묶음 배달(최대 10분)로 늦게 온 점 · 지운 뒤의 점.
    recorder
      ..add(_p(DateTime(2026, 11, 8, 9, 55), _office))
      ..add(_p(DateTime(2026, 11, 8, 10, 5), _office));
    await sync.run();

    final track = await trackOf(day);
    expect(
      [
        for (final s in track.segments)
          for (final p in s.points) p.recordedAt,
      ],
      [DateTime(2026, 11, 8, 10, 5)],
    );
    expect(track.stays, isEmpty);
  });

  test('미래만 고르면 아무것도 하지 않는다', () async {
    clock.value = DateTime(2026, 11, 8, 10);

    expect(await eraser.eraseDays(next, next), isFalse);

    expect(await db.select(db.erasedRanges).get(), isEmpty);
  });

  test('네이티브의 마지막 점도 잊게 한다', () async {
    await eraser.eraseDays(day, day);

    expect(recorder.forgotten, [(day, next)]);
  });

  test('수거가 실패하면 지우지 않고 던진다', () async {
    await repo.insertAll([_p(DateTime(2026, 11, 8, 12), _home)]);
    recorder.failDrain = true;

    await expectLater(eraser.eraseDays(day, day), throwsStateError);

    expect(await repo.hasAnyPoint(), isTrue);
  });

  group('자정을 걸친 머문 곳', () {
    for (final still in [true, false]) {
      test('지운 날에는 안 남고 앞뒤 날에는 자정까지 그대로(정지 감지 $still)', () async {
        await repo.insertAll([
          _p(DateTime(2026, 11, 7, 20), _home),
          _p(DateTime(2026, 11, 7, 20, 5), _home, still: still),
          _p(DateTime(2026, 11, 8, 8), _home),
          _p(DateTime(2026, 11, 8, 9), _office),
          _p(DateTime(2026, 11, 8, 22), _home),
          _p(DateTime(2026, 11, 8, 22, 5), _home, still: still),
          _p(DateTime(2026, 11, 9, 8), _home),
          _p(DateTime(2026, 11, 9, 9), _office),
        ]);

        await eraser.eraseDays(day, day);

        expect((await trackOf(day)).isEmpty, isTrue);
        final before = (await trackOf(prev)).stays.single;
        expect(before.start, DateTime(2026, 11, 7, 20));
        expect(before.end, DateTime(2026, 11, 7, 23, 59, 59, 999));
        final after = (await trackOf(next)).stays.single;
        expect(after.start, DateTime(2026, 11, 9));
        expect(after.end, DateTime(2026, 11, 9, 8));
        // 사흘을 함께 봐도(한 달 · 스토리) 지운 날이 이어지지 않는다.
        expect((await trackOf(prev, days: 3)).stays, hasLength(2));
      });
    }

    test('앞날 정지 감지 점과 먼 뒷날 점만 있어도 지운 날은 비어 있다', () async {
      await repo.insertAll([
        _p(DateTime(2026, 11, 7, 20), _home, still: true),
        _p(DateTime(2026, 11, 9, 9), _office),
      ]);
      expect((await trackOf(day)).stays, hasLength(1)); // 지우기 전엔 종일 집.

      await eraser.eraseDays(day, day);

      expect((await trackOf(day)).isEmpty, isTrue);
      expect(
        (await trackOf(prev)).stays.single.end,
        DateTime(2026, 11, 7, 23, 59, 59, 999),
      );
      expect((await trackOf(next)).stays.single.start, next);
    });

    test('기록 중에 오늘을 지우면 어제의 정지 감지가 오늘로 이어지지 않는다', () async {
      clock.value = DateTime(2026, 11, 8, 10);
      recorder.current = RecorderStatus.running(
        RecordMode.normal,
        stillDetection: true,
        recordingSince: DateTime(2026, 11, 1),
      );
      await repo.insertAll([_p(DateTime(2026, 11, 7, 20), _home, still: true)]);
      expect((await trackOf(day)).stays, hasLength(1));

      await eraser.eraseDays(day, day);

      expect((await trackOf(day)).isEmpty, isTrue);
      expect((await trackOf(prev)).stays, hasLength(1));
      // 지운 뒤 같은 자리에서 점이 와도 0시부터 이어지지 않는다.
      recorder.add(_p(DateTime(2026, 11, 8, 10, 30), _home, still: true));
      await sync.run();
      clock.value = DateTime(2026, 11, 8, 11);
      expect(
        (await trackOf(day)).stays.single.start,
        DateTime(2026, 11, 8, 10, 30),
      );
    });
  });

  test('이어서 다른 날을 지워도 앞서 지운 날이 되살아나지 않는다', () async {
    await repo.insertAll([
      _p(DateTime(2026, 11, 6, 20), _home, still: true),
      _p(DateTime(2026, 11, 7, 20), _home, still: true),
      _p(DateTime(2026, 11, 8, 20), _home, still: true),
      _p(DateTime(2026, 11, 9, 20), _home, still: true),
    ]);

    await eraser.eraseDays(day, day);
    await eraser.eraseDays(prev, prev);

    expect((await trackOf(prev, days: 2)).isEmpty, isTrue);
    expect((await trackOf(DateTime(2026, 11, 6))).stays, hasLength(1));
    expect((await trackOf(next)).stays.single.start, next);
  });
}

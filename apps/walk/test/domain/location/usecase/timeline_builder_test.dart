import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/location/entity/day_track.dart';
import 'package:walk/domain/location/entity/location_point.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/entity/timeline_item.dart';
import 'package:walk/domain/location/usecase/timeline_builder.dart';
import 'package:walk/domain/location/usecase/track_analyzer.dart';

/// 위도 0.001 도 ≈ 111m.
LocationPoint _p(
  int hour,
  int minute,
  double lat, {
  RecordMode mode = RecordMode.normal,
  bool still = false,
  bool erasedAfter = false,
}) => LocationPoint(
  recordedAt: DateTime(2026, 11, 8, hour, minute),
  lat: lat,
  lng: 127,
  mode: mode,
  stillStart: still,
  erasedAfter: erasedAfter,
);

DateTime _t(int hour, int minute) => DateTime(2026, 11, 8, hour, minute);

const _home = 37.500;
const _office = 37.530; // 약 3.3km

DayTrack _track(List<LocationPoint> points, {DateTime? openEnd}) =>
    TrackAnalyzer().analyze(points, openEnd: openEnd);

/// 집 08:00~09:10 → 회사 09:42~18:00.
List<LocationPoint> _commute() => [
  _p(8, 0, _home),
  _p(9, 10, _home),
  _p(9, 20, 37.510),
  _p(9, 30, 37.520),
  _p(9, 42, _office),
  _p(18, 0, _office),
];

/// 줄을 짧게 — `1`(머문 곳) · `1>2`(이동) · `-`(기록 없음).
String _shape(List<TimelineItem> items) => [
  for (final i in items)
    switch (i) {
      TimelineStay(:final visit) => '${visit.number}',
      TimelineMove(:final from, :final to) =>
        '${from?.number ?? '?'}>${to?.number ?? '?'}',
      TimelineGap() => '-',
    },
].join(' ');

void main() {
  test('머문 곳 사이 이동 — 시각 · 거리 · 시간', () {
    final items = buildTimeline(_track(_commute()));

    expect(_shape(items), '1 1>2 2');
    final move = items[1] as TimelineMove;
    expect(move.start, _t(9, 10));
    expect(move.end, _t(9, 42));
    expect(move.meters, closeTo(3336, 10));
    expect(move.paths.single.map((p) => p.lat), [
      _home,
      37.510,
      37.520,
      _office,
    ]);
  });

  test('머문 곳이 없는 날은 이동 하나', () {
    final items = buildTimeline(
      _track([_p(9, 0, 37.50), _p(9, 5, 37.51), _p(9, 9, 37.52)]),
    );

    expect(_shape(items), '?>?');
    expect((items.single as TimelineMove).start, _t(9, 0));
    expect((items.single as TimelineMove).end, _t(9, 9));
  });

  test('첫 머문 곳 앞 · 마지막 머문 곳 뒤 이동', () {
    final items = buildTimeline(
      _track([
        _p(8, 0, 37.49),
        _p(8, 10, _home),
        _p(9, 0, _home),
        _p(9, 10, 37.51),
      ]),
    );

    expect(_shape(items), '?>1 1 1>?');
  });

  test('기록이 끊기면 기록 없음으로 나누고 거리를 재지 않는다', () {
    final items = buildTimeline(
      _track([
        _p(8, 0, _home),
        _p(9, 0, _home),
        _p(9, 10, 37.505),
        // 두 시간 빈 사이 3km 를 건너뛰었다.
        _p(11, 10, _office),
        _p(12, 0, _office),
      ]),
    );

    expect(_shape(items), '1 1>? - 2');
    final gap = items[2] as TimelineGap;
    expect((gap.start, gap.end), (_t(9, 10), _t(11, 10)));
    expect((items[1] as TimelineMove).meters, closeTo(556, 2));
  });

  test('정지 감지 뒤 멀리(1km 넘게) 건너뛰면 기록 없음', () {
    final items = buildTimeline(
      _track([
        _p(8, 0, _home, still: true),
        _p(12, 0, _office),
        _p(12, 30, _office),
      ]),
    );

    expect(_shape(items), '1 - 2');
  });

  test('정지 감지가 풀리며 조금(1km 안) 떨어져 시작하면 그 머문 곳에서 출발한 것', () {
    final items = buildTimeline(
      _track([
        _p(8, 0, _home, still: true),
        _p(12, 0, 37.504),
        _p(12, 5, 37.515),
        _p(12, 10, _office),
        _p(12, 30, _office),
      ]),
    );

    expect(_shape(items), '1 1>2 2');
    // 건너뛴 앞 400m 는 재지 않는다.
    expect((items[1] as TimelineMove).meters, closeTo(2891, 10));
  });

  test('이동 중 기록 주기를 바꿔도 한 이동이고 토막만 나뉜다', () {
    final items = buildTimeline(
      _track([
        _p(8, 0, _home),
        _p(9, 0, _home),
        _p(9, 10, 37.510),
        _p(9, 12, 37.512, mode: RecordMode.dense),
        _p(9, 20, 37.520, mode: RecordMode.dense),
        _p(9, 42, _office, mode: RecordMode.dense),
        _p(10, 0, _office, mode: RecordMode.dense),
      ]),
    );

    expect(_shape(items), '1 1>2 2');
    expect((items[1] as TimelineMove).paths, hasLength(2));
  });

  test('점 없이 바로 옮겨 간 두 머문 곳도 이동이 있다', () {
    final items = buildTimeline(
      _track([
        _p(8, 0, _home),
        _p(9, 0, _home),
        _p(9, 20, _office),
        _p(10, 0, _office),
      ]),
    );

    expect(_shape(items), '1 1>2 2');
    expect((items[1] as TimelineMove).meters, closeTo(3336, 10));
  });

  test('기간 안 점 없이 시간만 걸친 머문 곳도 줄이 된다', () {
    // 전날 밤 정지 → 오늘 아침 첫 점이 300m 밖.
    final from = DateTime(2026, 11, 8);
    final track = TrackAnalyzer().analyze(
      [
        LocationPoint(
          recordedAt: DateTime(2026, 11, 7, 22),
          lat: _home,
          lng: 127,
          mode: RecordMode.normal,
          stillStart: true,
        ),
        _p(8, 0, 37.503),
        _p(8, 10, 37.515),
        _p(8, 20, _office),
        _p(9, 0, _office),
      ],
      clipFrom: from,
      clipTo: DateTime(2026, 11, 8, 23, 59, 59, 999),
    );

    final items = buildTimeline(track);

    expect(_shape(items), '1 1>2 2');
    expect(items.first.startedAt, from);
  });

  test('사이에 낀 점 하나는 빈 시간에 묻히고 끝의 빈 시간은 줄이 아니다', () {
    final items = buildTimeline(
      _track([
        _p(8, 0, _home),
        _p(9, 0, _home),
        _p(11, 0, 37.60), // 홀로 떨어진 점
        _p(13, 0, _office),
        _p(14, 0, _office),
        _p(17, 0, 37.60), // 끝에 홀로 떨어진 점
      ]),
    );

    expect(_shape(items), '1 - 2');
    expect((items[1] as TimelineGap).end, _t(13, 0));
  });

  test('지운 기간을 사이에 두면 기록 없음', () {
    final items = buildTimeline(
      _track([
        _p(8, 0, _home),
        _p(9, 0, _home, erasedAfter: true),
        _p(15, 0, _home),
        _p(16, 0, _home),
      ]),
    );

    expect(_shape(items), '1 - 2');
  });

  test('빈 동선은 줄도 자리도 없다', () {
    const empty = DayTrack(segments: [], stays: []);
    expect(buildTimeline(empty), isEmpty);
    expect(buildStops(empty), isEmpty);
  });

  group('buildStops', () {
    /// `S1` 출발 1번 · `E` 도착(번호 없음) · `N` 지금.
    String shape(DayTrack track, {bool live = false}) => [
      for (final s in buildStops(track, live: live))
        '${s.isStart ? 'S' : ''}'
            '${s.isNow
                ? 'N'
                : s.isEnd
                ? 'E'
                : ''}'
            '${s.visits.map((v) => v.number).join('·')}',
    ].join(' ');

    test('첫 곳 출발 · 마지막 곳 도착(기록 중이면 지금)', () {
      final track = _track(_commute());
      expect(shape(track), 'S1 E2');
      expect(shape(track, live: true), 'S1 N2');
    });

    test('다시 들른 곳은 번호를 합친다', () {
      final track = _track([
        ..._commute(),
        _p(18, 20, 37.515),
        _p(18, 40, _home),
        _p(19, 40, _home),
      ]);

      expect(shape(track), 'SE1·3 2');
    });

    test('머문 곳이 없어도 시작점 · 끝점을 찍는다', () {
      final track = _track([_p(9, 0, 37.50), _p(9, 5, 37.51)]);

      expect(shape(track), 'S E');
      expect(buildStops(track).last.at, _t(9, 5));
    });

    test('마지막 머문 곳 뒤에 움직였으면 끝점은 마지막 점이다', () {
      expect(shape(_track([..._commute(), _p(18, 20, 37.515)])), 'S1 2 E');
    });

    test('머문 곳 하나뿐이면 출발 · 도착이 없고, 기록 중이면 지금만', () {
      final track = _track([_p(8, 0, _home), _p(9, 0, _home)]);
      expect(shape(track), '1');
      expect(shape(track, live: true), 'N1');
    });

    test('점 하나뿐인 날은 기록 중일 때만 찍는다', () {
      final track = _track([_p(8, 0, _home)]);
      expect(shape(track), '');
      expect(shape(track, live: true), 'N');
    });
  });
}

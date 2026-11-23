import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/location/entity/day_track.dart';
import 'package:walk/domain/location/entity/location_point.dart';
import 'package:walk/domain/location/entity/map_style.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/entity/timeline_item.dart';
import 'package:walk/domain/location/entity/track_segment.dart';
import 'package:walk/presentation/map/widget/route_lines.dart';
import 'package:walk/presentation/map/widget/route_palette.dart';

final _palette = RoutePalette.of(MapStyle.simple);

LocationPoint _p(int second, double lat, [RecordMode? mode]) => LocationPoint(
  recordedAt: DateTime.utc(2026, 11, 8).add(Duration(seconds: second)),
  lat: lat,
  lng: 127,
  mode: mode ?? RecordMode.normal,
);

TrackSegment _segment(List<LocationPoint> points) =>
    TrackSegment(points: points, mode: points.first.mode);

DayTrack _track(List<List<LocationPoint>> segments) => DayTrack(
  segments: [for (final s in segments) _segment(s)],
  stays: const [],
);

/// 테두리(흰 선)를 뺀 색 선들.
List<Polyline> _colored(List<Polyline> lines) => [
  for (final l in lines)
    if (l.color.withValues(alpha: 1) != _palette.casing) l,
];

void main() {
  test('점 둘뿐인 긴 선도 칸마다 색이 처음에서 끝으로 바뀐다', () {
    final lines = _colored(
      RouteLines(
        _track([
          [_p(0, 37.5), _p(600, 37.6)],
        ]),
      ).build(_palette),
    );

    expect(lines, hasLength(RouteLines.steps));
    expect(lines.first.color, _palette.at(0.5 / RouteLines.steps));
    expect(lines.last.color, _palette.at(1 - 0.5 / RouteLines.steps));
    // 이웃 칸과 점을 나눠 가져 끊기지 않는다.
    for (var i = 1; i < lines.length; i++) {
      expect(lines[i].points.first, lines[i - 1].points.last);
    }
    expect(lines.last.points.last.latitude, 37.6);
  });

  test('오간 길도 시간 순서대로 색이 바뀐다', () {
    final lines = _colored(
      RouteLines(
        _track([
          [_p(0, 37.5), _p(600, 37.6), _p(1200, 37.5)],
        ]),
      ).build(_palette),
    );

    expect(lines.first.color, isNot(lines.last.color));
    expect(lines.first.points.first.latitude, 37.5);
    expect(lines.last.points.last.latitude, closeTo(37.5, 1e-9));
  });

  test('자세히 기록한 구간은 더 굵다', () {
    final lines = _colored(
      RouteLines(
        _track([
          [_p(0, 37.50), _p(600, 37.51)],
          [
            for (var i = 0; i < 4; i++)
              _p(700 + i * 5, 37.51 + i * 0.003, RecordMode.dense),
          ],
        ]),
      ).build(_palette),
    );

    expect(lines.first.strokeWidth, RouteLines.normalStroke);
    expect(lines.last.strokeWidth, RouteLines.denseStroke);
  });

  test('강조하면 나머지는 흐리고 그 이동은 진하고 굵게 맨 위에', () {
    final a = [_p(0, 37.50), _p(600, 37.51)];
    final b = [_p(5000, 37.55), _p(5600, 37.56)];
    final focus =
        TimelineItem.move(
              from: null,
              to: null,
              start: b.first.recordedAt,
              end: b.last.recordedAt,
              meters: 1112,
              paths: [b],
            )
            as TimelineMove;

    final lines = RouteLines(_track([a, b])).build(_palette, focus: focus);

    final strong = [
      for (final l in lines)
        if (l.color.a == 1) l,
    ];
    expect(strong, isNotEmpty);
    for (final l in strong) {
      expect(l.points.every((p) => p.latitude >= 37.55), isTrue);
    }
    expect(lines.last.strokeWidth, greaterThan(RouteLines.denseStroke));
    expect(lines.where((l) => l.color.a == RouteLines.dimAlpha), hasLength(2));
  });

  test('progressAt: 다닌 거리 비율 — 점 사이는 시간으로, 밖은 끝값', () {
    final route = RouteLines(
      _track([
        [_p(0, 37.5), _p(100, 37.6)],
        [_p(1000, 37.6), _p(1100, 37.7)],
      ]),
    );
    double at(int s) =>
        route.progressAt(DateTime.utc(2026, 11, 8).add(Duration(seconds: s)));

    expect(at(-10), 0);
    expect(at(0), 0);
    expect(at(50), closeTo(0.25, 1e-6));
    expect(at(500), closeTo(0.5, 1e-6));
    expect(at(1050), closeTo(0.75, 1e-6));
    expect(at(9999), closeTo(1, 1e-6));
  });

  test('움직이지 않은 선 · 점 하나 · 빈 동선도 던지지 않는다', () {
    for (final t in [
      _track([
        [_p(0, 37.5), _p(10, 37.5)],
      ]),
      _track([
        [_p(0, 37.5)],
      ]),
      _track([]),
    ]) {
      expect(() => RouteLines(t).build(_palette), returnsNormally);
    }
  });

  test('점이 많은 날(2만 점)도 선은 토막 + 칸 수만큼이고 금방 만든다', () {
    final track = _track([
      for (var s = 0; s < 4; s++)
        [
          for (var i = 0; i < 5000; i++)
            _p(s * 20000 + i * 2, 37.4 + s * 0.05 + i * 0.00001),
        ],
    ]);
    final watch = Stopwatch()..start();
    final lines = RouteLines(track).build(_palette);
    watch.stop();

    // 토막마다 테두리 하나 + 색 칸(토막이 칸 중간에서 바뀌면 하나씩 는다).
    expect(lines.length, lessThanOrEqualTo(4 + RouteLines.steps + 4));
    expect(watch.elapsedMilliseconds, lessThan(2000));
  });
}

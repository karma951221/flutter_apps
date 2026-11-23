import '../entity/day_track.dart';
import '../entity/location_point.dart';
import '../entity/timeline_item.dart';
import '../entity/timeline_stop.dart';
import '../geo/geo_math.dart';
import 'track_analyzer.dart';

/// 머문 곳 사이를 이동으로 묶어 시간순 줄로 만든다.
///
/// 이어진 토막(같은 [DayTrack.segments] 칸) 안의 점만 이동으로 잇는다. 토막이 바뀌는 자리는 빈 시간이
/// [TrackAnalyzer.gap] 넘거나 [TrackAnalyzer.stillJoinMaxM] 넘게 건너뛰었으면 [TimelineGap] 으로
/// 끊는다 — 기록 주기를 바꾸거나 정지 감지가 풀리며 토막만 바뀐 것이면 한 이동으로 본다.
List<TimelineItem> buildTimeline(DayTrack track) {
  final visits = _visits(track);
  final builder = _TimelineBuilder();
  _nodes(track, visits).forEach(builder.add);
  return builder.finish();
}

/// 지도에 찍을 자리들. 머문 곳은 [TrackAnalyzer.stayRadiusM] 안이면 한 자리로 모으고(다시 들른 곳),
/// 그 기간의 시작점 · 끝점을 표시한다. [live] 면 끝점이 지금이다. 머문 곳 하나뿐이면 출발 · 도착이 없다.
List<TimelineStop> buildStops(DayTrack track, {bool live = false}) {
  final nodes = _nodes(track, _visits(track));
  if (nodes.isEmpty) return const [];
  final first = nodes.first;
  final last = nodes.last;
  final single = nodes.length == 1;

  final stops = <TimelineStop>[];
  for (final visit in _visits(track)) {
    final stay = visit.stay;
    final isStart = !single && identical(visit.stay, first.visit?.stay);
    final isEnd = (!single || live) && identical(visit.stay, last.visit?.stay);
    final same = stops.indexWhere(
      (s) =>
          haversineMeters(s.lat, s.lng, stay.lat, stay.lng) <=
          TrackAnalyzer.stayRadiusM,
    );
    if (same == -1) {
      stops.add(
        TimelineStop(
          lat: stay.lat,
          lng: stay.lng,
          visits: [visit],
          at: stay.start,
          isStart: isStart,
          isEnd: isEnd,
          isNow: isEnd && live,
        ),
      );
    } else {
      final s = stops[same];
      stops[same] = s.copyWith(
        visits: [...s.visits, visit],
        isStart: s.isStart || isStart,
        isEnd: s.isEnd || isEnd,
        isNow: s.isNow || (isEnd && live),
      );
    }
  }

  TimelineStop edge(LocationPoint p, {bool start = false, bool end = false}) =>
      TimelineStop(
        lat: p.lat,
        lng: p.lng,
        visits: const [],
        at: p.recordedAt,
        isStart: start,
        isEnd: end,
        isNow: end && live,
      );
  // 점 하나뿐인 날은 출발이 곧 도착이다 — 지금일 때만 찍는다.
  final lonePoint = single && first.visit == null && first.points.length == 1;
  return [
    if (first.visit == null && !lonePoint)
      edge(first.points.first, start: true),
    ...stops,
    if (last.visit == null && (!lonePoint || live))
      edge(last.points.last, end: true),
  ];
}

List<TimelineVisit> _visits(DayTrack track) {
  final stays = [...track.stays]..sort((a, b) => a.start.compareTo(b.start));
  return [
    for (final (i, s) in stays.indexed) TimelineVisit(number: i + 1, stay: s),
  ];
}

/// 토막 하나 안에서 한 머문 곳에 속하거나([visit]) 이동 중인 이어진 점들. 점 없이 시간만 걸친 머문 곳은
/// [points] 가 비고 [segment] 가 -1.
class _Node {
  _Node(this.segment, this.visit, this.points);

  final int segment;
  final TimelineVisit? visit;
  final List<LocationPoint> points;

  DateTime get start => visit?.stay.start ?? points.first.recordedAt;
  DateTime get end => visit?.stay.end ?? points.last.recordedAt;
  (double, double) get head => points.isEmpty
      ? (visit!.stay.lat, visit!.stay.lng)
      : (points.first.lat, points.first.lng);
  (double, double) get tail => points.isEmpty
      ? (visit!.stay.lat, visit!.stay.lng)
      : (points.last.lat, points.last.lng);
}

List<_Node> _nodes(DayTrack track, List<TimelineVisit> visits) {
  final nodes = <_Node>[];
  final seen = <int>{};
  // 점과 머문 곳 모두 시각순이라 한 번만 훑는다.
  var v = 0;
  final segments =
      [
        for (final (i, s) in track.segments.indexed)
          if (s.points.isNotEmpty) (index: i, points: s.points),
      ]..sort(
        (a, b) =>
            a.points.first.recordedAt.compareTo(b.points.first.recordedAt),
      );
  for (final segment in segments) {
    for (final p in segment.points) {
      while (v < visits.length && visits[v].stay.end.isBefore(p.recordedAt)) {
        v++;
      }
      final visit =
          v < visits.length && !p.recordedAt.isBefore(visits[v].stay.start)
          ? visits[v]
          : null;
      if (visit != null) seen.add(visit.number);
      final open = nodes.lastOrNull;
      if (open != null &&
          open.segment == segment.index &&
          open.visit?.number == visit?.number) {
        open.points.add(p);
      } else {
        nodes.add(_Node(segment.index, visit, [p]));
      }
    }
  }
  for (final visit in visits) {
    if (!seen.contains(visit.number)) nodes.add(_Node(-1, visit, const []));
  }
  return nodes..sort((a, b) => a.start.compareTo(b.start));
}

class _TimelineBuilder {
  final _items = <TimelineItem>[];
  _Node? _prev;

  /// 만드는 중인 이동.
  TimelineVisit? _from;
  List<List<LocationPoint>>? _paths;

  void add(_Node node) {
    final prev = _prev;
    final linked = prev != null && !_broken(prev, node);
    if (prev != null && !linked) {
      _close(null);
      _gap(prev.end, node.start);
    }
    final sameSegment =
        linked && prev.segment == node.segment && node.segment != -1;

    if (node.visit case final visit?) {
      if (linked && sameSegment) {
        if (prev.visit != null) {
          // 점 사이 없이 바로 옮겨 간 두 머문 곳.
          _from = prev.visit;
          _paths = [
            [prev.points.last, node.points.first],
          ];
        } else {
          _paths?.last.add(node.points.first);
        }
      }
      _close(visit);
      _items.add(TimelineItem.stay(visit));
    } else {
      final lead = sameSegment ? [prev.points.last] : <LocationPoint>[];
      if (_paths == null) {
        _from = linked ? prev.visit : null;
        _paths = [
          [...lead, ...node.points],
        ];
      } else {
        _paths!.add([...node.points]);
      }
    }
    _prev = node;
  }

  List<TimelineItem> finish() {
    _close(null);
    // 앞뒤 끝의 빈 시간은 기록이 시작 · 끝난 것이지 사이가 아니다.
    while (_items.isNotEmpty && _items.first is TimelineGap) {
      _items.removeAt(0);
    }
    while (_items.isNotEmpty && _items.last is TimelineGap) {
      _items.removeLast();
    }
    return _items;
  }

  static bool _broken(_Node a, _Node b) {
    if (a.segment == b.segment && a.segment != -1) return false;
    if (b.start.difference(a.end) > TrackAnalyzer.gap) return true;
    final (aLat, aLng) = a.tail;
    final (bLat, bLng) = b.head;
    return haversineMeters(aLat, aLng, bLat, bLng) >
        TrackAnalyzer.stillJoinMaxM;
  }

  void _gap(DateTime start, DateTime end) {
    // 사이에 낀 점 하나(이동으로 치지 않는다)는 빈 시간에 묻힌다.
    if (_items.lastOrNull case TimelineGap(start: final earlier)) {
      _items.last = TimelineItem.gap(start: earlier, end: end);
    } else {
      _items.add(TimelineItem.gap(start: start, end: end));
    }
  }

  void _close(TimelineVisit? to) {
    final from = _from;
    final paths = [
      for (final p in _paths ?? const <List<LocationPoint>>[])
        if (p.length > 1) p,
    ];
    _from = null;
    _paths = null;
    if (paths.isEmpty) return;
    _items.add(
      TimelineItem.move(
        from: from,
        to: to,
        start: from?.stay.end ?? paths.first.first.recordedAt,
        end: to?.stay.start ?? paths.last.last.recordedAt,
        meters: paths.fold(0, (sum, p) => sum + pathMeters(p)),
        paths: paths,
      ),
    );
  }
}

/// 점들을 따라간 거리(미터).
double pathMeters(List<LocationPoint> points) {
  var sum = 0.0;
  for (var i = 1; i < points.length; i++) {
    sum += haversineMeters(
      points[i - 1].lat,
      points[i - 1].lng,
      points[i].lat,
      points[i].lng,
    );
  }
  return sum;
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/location/entity/stay.dart';
import 'package:walk/domain/location/entity/timeline_item.dart';
import 'package:walk/domain/location/entity/timeline_stop.dart';
import 'package:walk/presentation/map/widget/stop_marker.dart';

TimelineStop _stop(
  List<int> numbers, {
  bool start = false,
  bool end = false,
  bool now = false,
}) => TimelineStop(
  lat: 37.5,
  lng: 127,
  at: DateTime(2026, 11, 8),
  visits: [
    for (final n in numbers)
      TimelineVisit(
        number: n,
        stay: Stay(
          start: DateTime(2026, 11, 8, n),
          end: DateTime(2026, 11, 8, n, 30),
          lat: 37.5,
          lng: 127,
          pointCount: 2,
        ),
      ),
  ],
  isStart: start,
  isEnd: end,
  isNow: now,
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('ko'));
  String label(List<TimelineStop> stops) => stopLabel(l10n, mergeStops(stops));

  test('번호 · 출발 · 도착 · 지금', () {
    expect(
      label([
        _stop([2]),
      ]),
      '2',
    );
    expect(
      label([
        _stop([1], start: true),
      ]),
      '출발 1',
    );
    expect(
      label([
        _stop([3], end: true),
      ]),
      '도착 3',
    );
    expect(
      label([
        _stop([3], end: true, now: true),
      ]),
      '지금 3',
    );
    expect(label([_stop([], start: true)]), '출발');
  });

  test('다시 들른 곳은 번호를 합친다', () {
    expect(
      label([
        _stop([1, 4]),
      ]),
      '1·4',
    );
    expect(
      label([
        _stop([1, 4], start: true, end: true),
      ]),
      '출발·도착 1·4',
    );
  });

  test('겹친 마커는 번호를 순서대로 합치고 많으면 줄인다', () {
    expect(
      label([
        _stop([4]),
        _stop([2]),
      ]),
      '2·4',
    );
    expect(
      label([
        _stop([5, 1]),
        _stop([2, 9, 7]),
      ]),
      '1·2·5 +2',
    );
  });
}

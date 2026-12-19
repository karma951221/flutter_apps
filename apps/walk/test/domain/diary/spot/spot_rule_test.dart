import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/diary/entity/spot.dart';
import 'package:walk/domain/diary/spot/spot_rule.dart';
import 'package:walk/domain/location/geo/geo_math.dart';

/// 위도 1도의 대원 거리(지구 반지름 6371km).
const _mPerDegLat = 111194.93;

double _north(double meters) => meters / _mPerDegLat;

Spot _spot(
  String id, {
  double lat = 37.5,
  double lng = 127.0,
  String? name,
  DateTime? createdAt,
}) => Spot(
  id: id,
  name: name,
  lat: lat,
  lng: lng,
  anchorLat: lat,
  anchorLng: lng,
  radiusM: SpotRule.radiusM,
  createdAt: createdAt ?? DateTime(2026, 12, 1),
);

void main() {
  group('nearest', () {
    test('반경 경계(150m)는 안, 넘으면 밖', () {
      final spot = _spot('a');
      expect(SpotRule.nearest([spot], 37.5 + _north(149.9), 127.0), spot);
      expect(SpotRule.nearest([spot], 37.5 + _north(150.1), 127.0), isNull);
    });

    test('반경 안의 여럿 중 가장 가까운 것', () {
      final far = _spot('far', lat: 37.5 + _north(120));
      final near = _spot('near', lat: 37.5 - _north(40));
      final out = _spot('out', lat: 37.5 + _north(400));
      expect(SpotRule.nearest([far, out, near], 37.5, 127.0), near);
    });

    test('장소가 없으면 null', () {
      expect(SpotRule.nearest(const [], 37.5, 127.0), isNull);
    });
  });

  group('byName', () {
    test('앞뒤 · 가운데 공백 · ASCII 대소문자를 무시하고 같은 이름', () {
      final cafe = _spot('cafe', name: 'Blue  Bottle 성수');
      expect(SpotRule.byName([cafe], ' blue bottle 성수 '), cafe);
      expect(SpotRule.byName([cafe], '블루보틀'), isNull);
    });

    test('같은 이름이 여럿이면 먼저 만든 것, 빈 이름 · 이름 없는 장소는 맞추지 않는다', () {
      final later = _spot('b', name: '서울숲', createdAt: DateTime(2026, 12, 2));
      final first = _spot('a', name: '서울숲', createdAt: DateTime(2026, 12, 1));
      final unnamed = _spot('c');
      expect(SpotRule.byName([later, unnamed, first], '서울숲'), first);
      expect(SpotRule.byName([unnamed], ''), isNull);
      expect(SpotRule.byName([unnamed], null), isNull);
    });
  });

  group('nextCenter', () {
    test('이동 평균 — 하나 묶인 곳에 더하면 두 점의 가운데', () {
      final spot = _spot('a');
      final next = SpotRule.nextCenter(spot, 1, 37.5 + _north(60), 127.0);
      expect(
        haversineMeters(37.5, 127.0, next.lat, next.lng),
        closeTo(30, 0.5),
      );
    });

    test('처음 자리에서 반경의 절반(75m)을 넘지 않게 당긴다', () {
      // 가운데가 이미 처음 자리에서 70m 떨어져 있고, 더 먼 쪽에 기록이 붙는다.
      final spot = Spot(
        id: 'a',
        lat: 37.5 + _north(70),
        lng: 127.0,
        anchorLat: 37.5,
        anchorLng: 127.0,
        radiusM: SpotRule.radiusM,
        createdAt: DateTime(2026, 12, 1),
      );
      final next = SpotRule.nextCenter(spot, 1, 37.5 + _north(210), 127.0);
      final drift = haversineMeters(37.5, 127.0, next.lat, next.lng);
      expect(drift, closeTo(SpotRule.radiusM * SpotRule.maxDriftRatio, 0.5));
    });

    test('묶인 기록이 많을수록 덜 움직인다', () {
      final spot = _spot('a');
      final few = SpotRule.nextCenter(spot, 1, 37.5 + _north(100), 127.0);
      final many = SpotRule.nextCenter(spot, 9, 37.5 + _north(100), 127.0);
      expect(
        haversineMeters(37.5, 127.0, many.lat, many.lng),
        lessThan(haversineMeters(37.5, 127.0, few.lat, few.lng)),
      );
      expect(
        haversineMeters(37.5, 127.0, many.lat, many.lng),
        closeTo(10, 0.5),
      );
    });
  });
}

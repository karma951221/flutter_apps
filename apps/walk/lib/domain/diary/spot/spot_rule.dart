import 'dart:math' as math;

import '../../location/geo/geo_math.dart';
import '../entity/spot.dart';

/// 기록을 장소 묶음([Spot])에 붙이는 규칙(스펙 2026-12-17). 순수 함수만 — 저장소가 트랜잭션 안에서 부른다.
abstract final class SpotRule {
  /// 새 장소의 반경. 이 거리 안(경계 포함)이면 같은 곳으로 본다.
  static const radiusM = 150.0;

  /// 가운데가 처음 자리(anchor)에서 벗어날 수 있는 최대 거리 = 반경의 이 비율.
  static const maxDriftRatio = 0.5;

  /// [lat] · [lng] 에서 반경 안(경계 포함)에 드는 장소 중 가장 가까운 것. 없으면 null.
  static Spot? nearest(Iterable<Spot> spots, double lat, double lng) {
    Spot? best;
    var bestD = double.infinity;
    for (final s in spots) {
      final d = haversineMeters(s.lat, s.lng, lat, lng);
      if (d <= s.radiusM && d < bestD) {
        best = s;
        bestD = d;
      }
    }
    return best;
  }

  /// 좌표 없이 이름만 있는 기록: 다듬은 이름이 같은 장소(여럿이면 먼저 만든 것). 없으면 null.
  static Spot? byName(Iterable<Spot> spots, String? name) {
    final key = normalizeName(name);
    if (key == null) return null;
    Spot? found;
    for (final s in spots) {
      if (normalizeName(s.name) != key) continue;
      if (found == null || s.createdAt.isBefore(found.createdAt)) found = s;
    }
    return found;
  }

  /// 비교용 이름: 앞뒤 공백을 떼고, 가운데 공백을 하나로, ASCII 는 소문자로. 비면 null.
  static String? normalizeName(String? name) {
    final trimmed = name?.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed.toLowerCase();
  }

  /// [members] 개(새 기록 제외)가 묶인 [spot] 에 [lat] · [lng] 를 더한 뒤의 가운데.
  /// 이동 평균이되, 처음 자리에서 반경 × [maxDriftRatio] 를 넘으면 그 원 둘레로 당긴다.
  static ({double lat, double lng}) nextCenter(
    Spot spot,
    int members,
    double lat,
    double lng,
  ) {
    final n = math.max(members, 0) + 1;
    var nextLat = spot.lat + (lat - spot.lat) / n;
    var nextLng = spot.lng + (lng - spot.lng) / n;
    final limit = spot.radiusM * maxDriftRatio;
    final drift = haversineMeters(
      spot.anchorLat,
      spot.anchorLng,
      nextLat,
      nextLng,
    );
    if (drift > limit && drift > 0) {
      // 짧은 거리라 위경도를 평면처럼 비례해 당겨도 충분하다.
      final k = limit / drift;
      nextLat = spot.anchorLat + (nextLat - spot.anchorLat) * k;
      nextLng = spot.anchorLng + (nextLng - spot.anchorLng) * k;
    }
    return (lat: nextLat, lng: nextLng);
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'spot.freezed.dart';

/// 일기 장소 묶음(스펙 2026-12-17). 거의 같은 자리에서 쓴 기록을 한 곳으로 모은다.
///
/// [lat] · [lng] 는 묶인 기록 좌표의 이동 평균(가운데), [anchorLat] · [anchorLng] 는 처음 만든 기록의
/// 좌표 — 가운데가 [anchor] 에서 반경의 절반 넘게 떠내려가지 않게 묶는 기준이다(`SpotRule.nextCenter`).
@freezed
class Spot with _$Spot {
  @override
  final String id;

  /// 보여 주는 이름(사용자가 바꿀 수 있다). 오프라인으로 만들었으면 나중에 채울 때까지 null.
  @override
  final String? name;

  @override
  final double lat;

  @override
  final double lng;

  @override
  final double anchorLat;

  @override
  final double anchorLng;

  /// 이 반경(미터) 안의 새 기록을 이 장소에 붙인다.
  @override
  final double radiusM;

  @override
  final DateTime createdAt;

  const Spot({
    required this.id,
    this.name,
    required this.lat,
    required this.lng,
    required this.anchorLat,
    required this.anchorLng,
    required this.radiusM,
    required this.createdAt,
  });
}

/// 지도 · 순위가 쓰는 장소와 그 기간의 기록 수 · 처음 · 마지막 기록 시각(휴지통 제외).
@freezed
class SpotSummary with _$SpotSummary {
  @override
  final Spot spot;

  @override
  final int count;

  @override
  final DateTime firstAt;

  @override
  final DateTime lastAt;

  const SpotSummary({
    required this.spot,
    required this.count,
    required this.firstAt,
    required this.lastAt,
  });
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'entry_location.freezed.dart';

/// 좌표만(오프라인) · 이름만(직접 입력) · 둘 다.
///
/// 두 단계 주소(스펙 2026-12-17): [placeName] 은 보여 주는 짧은 이름(POI · 동 이름 — 기록이
/// 장소 묶음([spotId])에 들면 그 묶음의 이름), [addressDetail] 은 역지오코딩의 자세한 주소
/// (기록 상세 · 장소 정리 시트에서만 보인다).
@freezed
class EntryLocation with _$EntryLocation {
  @override
  final String? placeName;

  @override
  final double? lat;

  @override
  final double? lng;

  /// 자세한 주소(도로명 · 지번). 모르면 null.
  @override
  final String? addressDetail;

  /// 묶인 장소(`Spot.id`). 저장소가 저장할 때 정한다 — 작성 화면은 건드리지 않는다.
  @override
  final String? spotId;

  const EntryLocation({
    this.placeName,
    this.lat,
    this.lng,
    this.addressDetail,
    this.spotId,
  });

  bool get hasCoordinates => lat != null && lng != null;
}

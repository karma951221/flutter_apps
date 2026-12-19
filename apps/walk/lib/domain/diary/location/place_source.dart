import '../entity/entry_location.dart';
import 'place_lookup.dart';

/// 좌표 → 장소 이름. 실패 · 네트워크 없음 · 시간 초과는 [PlaceLookup.offline],
/// 물어봤는데 붙일 이름이 없으면 [PlaceLookup.noName].
abstract interface class PlaceNamer {
  Future<PlaceLookup> nameFor(double lat, double lng);
}

/// 지금 위치와 그 이름.
abstract interface class PlaceSource {
  /// 위치 서비스 꺼짐 · 권한 거부 · 시간 초과 → null(오류 아님).
  /// 좌표는 있고 이름이 없으면 `placeName` 이 null 이다. 이름과 함께 자세한 주소(`addressDetail`)도 채운다.
  ///
  /// [ask] 가 false 면 권한을 묻지 않는다 — 이미 허용된 때만 읽는다(새 기록의 위치 자동 기록).
  Future<EntryLocation?> current({bool ask = true});

  /// 오프라인으로 저장한 기록의 이름을 나중에 채울 때 쓴다.
  Future<PlaceLookup> nameFor(double lat, double lng);
}

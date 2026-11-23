import '../entity/location_point.dart';

/// 이 폰에만 쌓이는 위치 점 저장소.
abstract interface class LocationRepository {
  /// 같은 (시각, 위도, 경도) 점과 사용자가 지운 기간([deleteBetween] · [deleteAll])의 점은 무시한다 —
  /// 지우는 사이 이미 읽어 온 수거분이나 네이티브가 늦게 넘긴 점이 지운 기록을 되살리지 않게.
  /// 새로 들어간 개수를 돌려준다.
  Future<int> insertAll(List<LocationPoint> points);

  /// [from] ~ [to] 양끝 포함, 시각 오름차순.
  Future<List<LocationPoint>> pointsBetween(DateTime from, DateTime to);

  /// [pointsBetween] 에 [from] 직전 점 하나와 [to] 직후 점 하나(있으면)를 더한다. 시각 오름차순.
  /// 기간 경계를 넘거나 아직 이어지는 머문 곳을 그 기간에서도 보기 위해서다.
  Future<List<LocationPoint>> pointsAround(DateTime from, DateTime to);

  Future<bool> hasAnyPoint();

  /// [cutoff] 보다 이전 점을 지운다. 지운 개수.
  Future<int> purgeBefore(DateTime cutoff);

  /// `[from, to)` 의 점을 지우고 그 기간을 지운 기간으로 남긴다([LocationPoint.erasedAfter]).
  /// 장소 이름 캐시는 그대로다. [boundary] 는 경계를 걸친 머문 곳이 앞뒤 날에 그대로 남게 넣는 점
  /// (기간 밖). 지운 개수.
  Future<int> deleteBetween(
    DateTime from,
    DateTime to, {
    List<LocationPoint> boundary = const [],
  });

  /// 점과 장소 이름 캐시를 모두 지운다.
  Future<void> deleteAll();

  Future<String?> placeName(String gridKey);
  Future<void> savePlaceName(String gridKey, String name);
}

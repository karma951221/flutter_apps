import 'dart:async';
import 'dart:ui';

import 'package:geocoding/geocoding.dart';

import '../../../domain/diary/location/place_lookup.dart';
import '../../../domain/diary/location/place_source.dart';

/// 장소 이름 조합: `[locality, subLocality, thoroughfare]` 중 비지 않은 앞의
/// 두 개를 공백으로 잇는다. Android 에서 어느 필드가 채워지는지는 기기 확인 전이라
/// 규칙을 여기 한 곳에 둔다(스펙 §11).
String? composePlaceName(Placemark placemark) {
  final parts = [
    for (final v in [
      placemark.locality,
      placemark.subLocality,
      placemark.thoroughfare,
    ])
      ?_clean(v),
  ];
  return parts.isEmpty ? null : parts.take(2).join(' ');
}

/// 보여 줄 POI 이름(스펙 2026-12-17): `name`(Android 의 feature name)이 건물 번호가 아닌 이름일 때만.
/// 숫자 · 하이픈 · 공백뿐이거나(예: "685-20"), 다른 주소 필드와 같거나, [_poiMaxLength] 자를 넘으면 null.
String? composePoiName(Placemark placemark) {
  final name = _clean(placemark.name);
  if (name == null || name.length > _poiMaxLength) return null;
  if (RegExp(r'^[\d\s\-.,]+(번지)?$').hasMatch(name)) return null;
  final others = {
    for (final v in [
      placemark.street,
      placemark.country,
      placemark.administrativeArea,
      placemark.subAdministrativeArea,
      placemark.locality,
      placemark.subLocality,
      placemark.thoroughfare,
      placemark.subThoroughfare,
      placemark.postalCode,
    ])
      ?_clean(v),
  };
  return others.contains(name) ? null : name;
}

/// 자세한 주소: Android 의 `street`(주소 첫 줄)에서 앞의 나라 이름을 뗀 것. 없으면 행정구역 ·
/// 길 · 번지를 큰 것부터 겹치지 않게 잇는다. 아무것도 없으면 null.
String? composeAddress(Placemark placemark) {
  final country = _clean(placemark.country);
  var street = _clean(placemark.street);
  if (street != null && country != null && street.startsWith('$country ')) {
    street = street.substring(country.length + 1).trim();
  }
  // 주소 첫 줄이 번지만("685-20")이면 주소로 치지 않는다.
  if (street != null && street.contains(' ')) return street;
  final parts = <String>[];
  for (final v in [
    placemark.administrativeArea,
    placemark.subAdministrativeArea,
    placemark.locality,
    placemark.subLocality,
    placemark.thoroughfare,
    placemark.subThoroughfare,
  ]) {
    final c = _clean(v);
    if (c != null && !parts.contains(c)) parts.add(c);
  }
  return parts.isEmpty ? street : parts.join(' ');
}

/// 한 결과에서 보여 줄 이름(POI 가 있으면 POI, 없으면 [composePlaceName])과 자세한 주소.
/// 보여 줄 이름이 없으면 null(주소만 있어도 이름 없음).
PlaceLookup? lookupFromPlacemark(Placemark placemark) {
  final name = composePoiName(placemark) ?? composePlaceName(placemark);
  if (name == null) return null;
  final address = composeAddress(placemark);
  return PlaceLookup.named(name, address: address == name ? null : address);
}

const _poiMaxLength = 24;

String? _clean(String? v) {
  final t = v?.trim();
  return t == null || t.isEmpty ? null : t;
}

typedef PlacemarkLookup =
    Future<List<Placemark>> Function(double lat, double lng, Locale locale);

/// `geocoding` 으로 짧은 이름 · 자세한 주소를 얻는다([lookupFromPlacemark]). 생성자의 locale 은 버려지므로(스펙 §11) 호출마다
/// 넘기고, Android 13+ 에서 백엔드가 응답하지 않으면 Future 가 끝나지 않으므로
/// [timeout] 으로 끊는다. 예외 · 시간 초과는 오프라인, 응답은 왔지만 조합할 이름이 없으면
/// (빈 목록 포함) 이름 없음.
class GeocodingPlaceNamer implements PlaceNamer {
  GeocodingPlaceNamer({
    PlacemarkLookup? placemarks,
    Locale Function()? locale,
    this.timeout = const Duration(seconds: 8),
  }) : _placemarks = placemarks ?? _lookup,
       _locale = locale ?? (() => PlatformDispatcher.instance.locale);

  final PlacemarkLookup _placemarks;
  final Locale Function() _locale;
  final Duration timeout;

  static Future<List<Placemark>> _lookup(
    double lat,
    double lng,
    Locale locale,
  ) => Geocoding().placemarkFromCoordinates(lat, lng, locale: locale);

  @override
  Future<PlaceLookup> nameFor(double lat, double lng) async {
    final List<Placemark> found;
    try {
      found = await _placemarks(lat, lng, _locale()).timeout(timeout);
    } on Object {
      // 네트워크 없음 · 기기 미지원 · 시간 초과: 좌표만 두고 나중에 다시 묻는다.
      return const PlaceLookup.offline();
    }
    for (final placemark in found) {
      if (lookupFromPlacemark(placemark) case final named?) return named;
    }
    return const PlaceLookup.noName();
  }
}

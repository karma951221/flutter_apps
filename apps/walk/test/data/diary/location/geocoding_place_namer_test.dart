import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:walk/data/diary/location/geocoding_place_namer.dart';
import 'package:walk/domain/diary/location/place_lookup.dart';

void main() {
  group('composePlaceName', () {
    test('locality · subLocality · thoroughfare 중 비지 않은 앞의 두 개를 공백으로', () {
      expect(
        composePlaceName(
          const Placemark(
            locality: '제주시',
            subLocality: '애월읍',
            thoroughfare: '애월로',
          ),
        ),
        '제주시 애월읍',
      );
    });

    test('빈 값 · 공백은 건너뛴다', () {
      expect(
        composePlaceName(
          const Placemark(
            locality: ' ',
            subLocality: null,
            thoroughfare: '애월로',
          ),
        ),
        '애월로',
      );
      expect(
        composePlaceName(
          const Placemark(
            locality: '서울',
            subLocality: '',
            thoroughfare: '세종대로',
          ),
        ),
        '서울 세종대로',
      );
    });

    test('하나뿐이면 그것만, 없으면 null', () {
      expect(composePlaceName(const Placemark(locality: '서울')), '서울');
      expect(composePlaceName(const Placemark()), isNull);
    });
  });

  group('두 단계 주소(스펙 2026-12-17)', () {
    const seoulForest = Placemark(
      name: '서울숲',
      street: '대한민국 서울특별시 성동구 성수동1가 685',
      country: '대한민국',
      administrativeArea: '서울특별시',
      subLocality: '성수동1가',
      thoroughfare: '뚝섬로',
      subThoroughfare: '273',
    );

    test('POI 이름은 짧은 이름, 나라를 뗀 주소 첫 줄은 자세한 주소', () {
      expect(
        lookupFromPlacemark(seoulForest),
        const PlaceLookup.named('서울숲', address: '서울특별시 성동구 성수동1가 685'),
      );
    });

    test('name 이 건물 번호 · 다른 주소 필드와 같으면 POI 로 치지 않고 동 이름을 쓴다', () {
      expect(composePoiName(seoulForest.copyWithName('685-20')), isNull);
      expect(composePoiName(seoulForest.copyWithName('12번지')), isNull);
      expect(composePoiName(seoulForest.copyWithName('성수동1가')), isNull);
      expect(
        lookupFromPlacemark(seoulForest.copyWithName('685-20')),
        const PlaceLookup.named('성수동1가 뚝섬로', address: '서울특별시 성동구 성수동1가 685'),
      );
    });

    test('주소 첫 줄이 없거나 번지뿐이면 행정구역 · 길 · 번지를 잇는다', () {
      const placemark = Placemark(
        street: '273',
        administrativeArea: '서울특별시',
        locality: '서울특별시',
        subLocality: '성수동1가',
        thoroughfare: '뚝섬로',
        subThoroughfare: '273',
      );
      expect(composeAddress(placemark), '서울특별시 성수동1가 뚝섬로 273');
    });

    test('주소가 짧은 이름과 같으면 주소는 비운다', () {
      expect(
        lookupFromPlacemark(const Placemark(locality: '서울')),
        const PlaceLookup.named('서울'),
      );
    });

    test('이름 없이 주소만 있으면 이름 없음', () async {
      final namer = GeocodingPlaceNamer(
        placemarks: (_, _, _) async => [
          const Placemark(street: '대한민국 어딘가 1', country: '대한민국'),
        ],
        locale: () => const Locale('ko'),
      );
      expect(await namer.nameFor(1, 2), const PlaceLookup.noName());
    });
  });

  group('GeocodingPlaceNamer', () {
    const locale = Locale('ko', 'KR');

    test('호출마다 locale 을 넘기고 이름을 조합한다', () async {
      Locale? seen;
      final namer = GeocodingPlaceNamer(
        placemarks: (lat, lng, l) async {
          seen = l;
          return [const Placemark(locality: '서울', subLocality: '중구')];
        },
        locale: () => locale,
      );

      expect(await namer.nameFor(37.5, 127), const PlaceLookup.named('서울 중구'));
      expect(seen, locale);
    });

    test('첫 결과에 이름이 없으면 다음 결과를 쓴다', () async {
      final namer = GeocodingPlaceNamer(
        placemarks: (_, _, _) async => [
          const Placemark(),
          const Placemark(locality: '서울'),
        ],
        locale: () => locale,
      );

      expect(await namer.nameFor(1, 2), const PlaceLookup.named('서울'));
    });

    test('빈 목록 → 이름 없음(물어봤지만 붙일 이름이 없다)', () async {
      final namer = GeocodingPlaceNamer(
        placemarks: (_, _, _) async => const [],
        locale: () => locale,
      );

      expect(await namer.nameFor(1, 2), const PlaceLookup.noName());
    });

    test('결과는 있지만 조합할 이름이 없으면 이름 없음', () async {
      final namer = GeocodingPlaceNamer(
        placemarks: (_, _, _) async => [const Placemark(country: '대한민국')],
        locale: () => locale,
      );

      expect(await namer.nameFor(1, 2), const PlaceLookup.noName());
    });

    test('예외 → 오프라인', () async {
      final namer = GeocodingPlaceNamer(
        placemarks: (_, _, _) async => throw Exception('no network'),
        locale: () => locale,
      );

      expect(await namer.nameFor(1, 2), const PlaceLookup.offline());
    });

    test('응답이 끝나지 않으면 타임아웃 뒤 오프라인', () async {
      final namer = GeocodingPlaceNamer(
        placemarks: (_, _, _) => Completer<List<Placemark>>().future,
        locale: () => locale,
        timeout: const Duration(milliseconds: 50),
      );

      expect(await namer.nameFor(1, 2), const PlaceLookup.offline());
    });
  });
}

extension on Placemark {
  Placemark copyWithName(String name) => Placemark(
    name: name,
    street: street,
    country: country,
    administrativeArea: administrativeArea,
    subAdministrativeArea: subAdministrativeArea,
    locality: locality,
    subLocality: subLocality,
    thoroughfare: thoroughfare,
    subThoroughfare: subThoroughfare,
  );
}

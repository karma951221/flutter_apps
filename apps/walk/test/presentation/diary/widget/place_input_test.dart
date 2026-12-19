import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';
import 'package:walk/domain/diary/entity/named_count.dart';
import 'package:walk/presentation/diary/widget/place_input.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    EntryLocation? location,
    bool locating = false,
    bool manualPlace = false,
    bool fromPhoto = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('ko'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: PlaceInput(
          location: location,
          locating: locating,
          manualPlace: manualPlace,
          fromPhoto: fromPhoto,
          onClear: () {},
          onName: (_) {},
          suggestionsFor: (_) => Stream.value(const <NamedCount>[]),
        ),
      ),
    ),
  );

  testWidgets('자동으로 붙은 위치는 이름 + ✕, 사진의 곳이면 "사진을 찍은 곳"', (tester) async {
    const location = EntryLocation(placeName: '서울숲', lat: 37.5, lng: 127);
    await pump(tester, location: location);
    expect(find.text('서울숲'), findsOneWidget);
    expect(find.text('사진을 찍은 곳'), findsNothing);

    await pump(tester, location: location, fromPhoto: true);
    expect(find.text('사진을 찍은 곳'), findsOneWidget);
  });

  testWidgets('이름을 아직 모르면 "이름 없는 위치", 찾는 중이면 안내', (tester) async {
    await pump(tester, location: const EntryLocation(lat: 37.5, lng: 127));
    expect(find.text('이름 없는 위치'), findsOneWidget);

    await pump(tester, locating: true);
    expect(find.text('위치를 찾는 중…'), findsOneWidget);
  });
}

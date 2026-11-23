import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/location/entity/location_point.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/entity/stay.dart';
import 'package:walk/domain/location/entity/timeline_item.dart';
import 'package:walk/presentation/map/widget/timeline_sheet.dart';

DateTime _t(int h, int m) => DateTime(2026, 11, 8, h, m);

TimelineVisit _visit(int number, DateTime start, DateTime end, double lat) =>
    TimelineVisit(
      number: number,
      stay: Stay(start: start, end: end, lat: lat, lng: 127, pointCount: 2),
    );

final _home = _visit(1, _t(0, 0), _t(9, 10), 37.5);
final _office = _visit(2, _t(9, 42), _t(18, 0), 37.53);

TimelineItem _move({
  TimelineVisit? from,
  TimelineVisit? to,
  required DateTime start,
  required DateTime end,
  double meters = 3240,
}) => TimelineItem.move(
  from: from,
  to: to,
  start: start,
  end: end,
  meters: meters,
  paths: [
    [
      for (final at in [start, end])
        LocationPoint(
          recordedAt: at,
          lat: 37.5,
          lng: 127,
          mode: RecordMode.normal,
        ),
    ],
  ],
);

final _items = [
  TimelineItem.stay(_home),
  _move(from: _home, to: _office, start: _t(9, 10), end: _t(9, 42)),
  TimelineItem.stay(_office),
];

void main() {
  late ValueNotifier<DateTime?> focus;
  late List<Stay> tapped;

  setUp(() {
    focus = ValueNotifier(null);
    tapped = [];
  });
  tearDown(() => focus.dispose());

  Future<void> pump(
    WidgetTester tester,
    List<TimelineItem> items, {
    bool live = false,
    DateTime? openEnd,
    bool showDate = false,
    Map<String, String> names = const {
      '37.500,127.000': '집',
      '37.530,127.000': '회사',
    },
  }) async {
    await tester.binding.setSurfaceSize(const Size(400, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TimelineSheet(
            items: items,
            names: names,
            focus: focus,
            onTapStay: tapped.add,
            live: live,
            openEnd: openEnd,
            showDate: showDate,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('머문 곳과 이동을 시간순으로 섞어 보인다', (tester) async {
    await pump(tester, _items);

    expect(find.text('집'), findsOneWidget);
    expect(find.text('00:00 ~ 09:10 · 9시간 10분'), findsOneWidget);
    expect(find.text('집 → 회사'), findsOneWidget);
    expect(find.text('09:10 ~ 09:42 · 3.2 km · 32분'), findsOneWidget);
    expect(find.text('회사'), findsOneWidget);
    final ys = [
      for (final t in ['집', '집 → 회사', '회사']) tester.getTopLeft(find.text(t)).dy,
    ];
    expect(ys, [...ys]..sort());
  });

  testWidgets('기록이 끊긴 사이는 누를 수 없는 기록 없음 행', (tester) async {
    await pump(tester, [
      TimelineItem.stay(_home),
      TimelineItem.gap(start: _t(9, 10), end: _t(9, 42)),
      TimelineItem.stay(_office),
    ]);

    expect(find.text('기록 없음'), findsOneWidget);
    expect(find.text('09:10 ~ 09:42'), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
    final row = tester.widget<AppListTile>(
      find.ancestor(of: find.text('기록 없음'), matching: find.byType(AppListTile)),
    );
    expect(row.onTap, isNull);
  });

  testWidgets('모르는 끝은 지어내지 않고, 이름 없는 곳은 번호로 부른다', (tester) async {
    await pump(
      tester,
      names: const {'37.500,127.000': '집'},
      [
        _move(to: _home, start: _t(7, 0), end: _t(7, 30), meters: 800),
        TimelineItem.stay(_home),
        _move(from: _home, to: _office, start: _t(9, 10), end: _t(9, 42)),
        TimelineItem.stay(_office),
        _move(from: _office, start: _t(18, 0), end: _t(18, 0)),
        TimelineItem.gap(start: _t(18, 0), end: _t(20, 0)),
        _move(start: _t(20, 0), end: _t(20, 30)),
      ],
    );

    expect(find.text('집 도착'), findsOneWidget);
    expect(find.textContaining('800 m'), findsOneWidget);
    expect(find.text('집 → 2번 장소'), findsOneWidget);
    expect(find.text('2번 장소 출발'), findsOneWidget);
    expect(find.text('이동'), findsOneWidget);
    expect(find.textContaining('· 1분'), findsOneWidget);
  });

  testWidgets('기록 중이면 마지막 머문 곳 · 이동의 끝이 지금이다', (tester) async {
    await pump(tester, _items, live: true, openEnd: _t(18, 0));
    expect(find.text('09:42 ~ 지금 · 8시간 18분'), findsOneWidget);

    await pump(tester, [
      TimelineItem.stay(_home),
      _move(from: _home, start: _t(9, 10), end: _t(9, 42)),
    ], live: true);
    expect(find.text('집 → 지금 위치'), findsOneWidget);
  });

  testWidgets('이동 행을 누르면 강조하고 다시 누르면 푼다', (tester) async {
    await pump(tester, _items);

    await tester.tap(find.text('집 → 회사'));
    await tester.pumpAndSettle();
    expect(focus.value, _t(9, 10));
    expect(
      tester
          .widget<Semantics>(
            find
                .ancestor(
                  of: find.text('집 → 회사'),
                  matching: find.byWidgetPredicate(
                    (w) => w is Semantics && w.properties.selected == true,
                  ),
                )
                .first,
          )
          .properties
          .selected,
      isTrue,
    );

    await tester.tap(find.text('집 → 회사'));
    await tester.pumpAndSettle();
    expect(focus.value, isNull);
  });

  testWidgets('끌어 올린 시트에서 이동을 누르면 지도가 보이게 내려온다', (tester) async {
    await pump(tester, _items);
    final low = tester.getTopLeft(find.text('타임라인')).dy;
    await tester.drag(find.text('타임라인'), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('타임라인')).dy, lessThan(low));

    await tester.tap(find.text('집 → 회사'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('타임라인')).dy, closeTo(low, 1));
  });

  testWidgets('머문 곳 행을 누르면 그 점을 알린다(강조하지 않는다)', (tester) async {
    await pump(tester, _items);

    await tester.tap(find.text('회사'));

    expect(tapped, [_office.stay]);
    expect(focus.value, isNull);
  });

  testWidgets('스토리 보기는 날짜를 붙인다', (tester) async {
    await pump(tester, _items, showDate: true);

    expect(find.text('11월 8일 09:10 ~ 09:42 · 3.2 km · 32분'), findsOneWidget);
  });
}

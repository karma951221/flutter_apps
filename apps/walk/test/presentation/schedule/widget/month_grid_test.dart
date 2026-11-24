import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/occurrences.dart';
import 'package:walk/presentation/schedule/widget/month_cell.dart';
import 'package:walk/presentation/schedule/widget/month_grid.dart';
import 'package:walk/presentation/theme/schedule_colors.dart';

import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  final nov = DateTime(2026, 11);
  final today = DateTime(2026, 11, 25);

  Finder cell(DateTime day) => find.byWidgetPredicate(
    (w) => w is MonthCell && w.day == day && w.inMonth,
  );
  Finder inCell(DateTime day, Finder what) =>
      find.descendant(of: cell(day), matching: what);

  Map<DateTime, List<Occurrence>> byDay(List<EventContent> list) =>
      occurrencesByDay([
        for (var i = 0; i < list.length; i++) occurrence(list[i], id: 'e$i'),
      ]);

  Widget grid({
    DateTime? month,
    DateTime? selected,
    int weekStart = DateTime.sunday,
    List<EventContent> events = const [],
    Map<String, EventCategory>? categories,
    Map<DateTime, String> holidays = const {},
    ValueChanged<DateTime>? onSelectDay,
    ValueChanged<DateTime>? onMonthChanged,
  }) => SingleChildScrollView(
    child: MonthGrid(
      month: month ?? nov,
      today: today,
      selectedDay: selected ?? today,
      weekStart: weekStart,
      byDay: byDay(events),
      categories: categories ?? {kDefaultCategoryId: defaultCategory},
      holidayOf: FakeHolidayCalendar(holidays).nameOf,
      onSelectDay: onSelectDay ?? (_) {},
      onMonthChanged: onMonthChanged ?? (_) {},
    ),
  );

  testWidgets('한 칸에 일정 셋이면 막대 둘과 +1', (tester) async {
    await pumpScheduleApp(
      tester,
      grid(
        events: [
          for (final (i, t) in ['가', '나', '다'].indexed)
            eventContent(title: t, start: DateTime(2026, 11, 25, 9 + i)),
        ],
      ),
    );

    expect(inCell(today, find.byType(MonthEventBar)), findsNWidgets(2));
    expect(inCell(today, find.text('가')), findsOneWidget);
    expect(inCell(today, find.text('나')), findsOneWidget);
    expect(inCell(today, find.text('다')), findsNothing);
    expect(inCell(today, find.text('+1')), findsOneWidget);
  });

  testWidgets('일정 둘이면 +n 이 없다', (tester) async {
    await pumpScheduleApp(
      tester,
      grid(
        events: [
          for (var i = 0; i < 2; i++)
            eventContent(title: '$i번', start: DateTime(2026, 11, 25, 9 + i)),
        ],
      ),
    );
    expect(inCell(today, find.byType(MonthEventBar)), findsNWidgets(2));
    expect(find.textContaining('+'), findsNothing);
  });

  testWidgets('공휴일은 이름을 적고 날짜가 error 색', (tester) async {
    final day = DateTime(2026, 11, 17);
    await pumpScheduleApp(tester, grid(holidays: {day: '순국선열의 날'}));

    expect(inCell(day, find.text('순국선열의 날')), findsOneWidget);
    final error = Theme.of(
      tester.element(find.byType(MonthGrid)),
    ).colorScheme.error;
    expect(
      tester.widget<Text>(inCell(day, find.text('17'))).style?.color,
      error,
    );
    expect(
      tester
          .widget<Text>(inCell(DateTime(2026, 11, 18), find.text('18')))
          .style
          ?.color,
      isNot(error),
    );
  });

  testWidgets('오늘이 공휴일이면 동그라미가 error 색 — 아니면 primary', (tester) async {
    Color? circle() =>
        (tester
                .widgetList<Container>(inCell(today, find.byType(Container)))
                .map((c) => c.decoration)
                .whereType<BoxDecoration>()
                .where((d) => d.shape == BoxShape.circle)
                .single)
            .color;
    Color? date() =>
        tester.widget<Text>(inCell(today, find.text('25'))).style?.color;

    await pumpScheduleApp(tester, grid(holidays: {today: '임시 공휴일'}));
    final scheme = Theme.of(tester.element(find.byType(MonthGrid))).colorScheme;
    expect(circle(), scheme.error);
    expect(date(), scheme.onError);

    await pumpScheduleApp(tester, grid());
    expect(circle(), scheme.primary);
    expect(date(), scheme.onPrimary);
  });

  testWidgets('공휴일에도 막대는 둘까지', (tester) async {
    await pumpScheduleApp(
      tester,
      grid(
        holidays: {today: '쉬는 날'},
        events: [
          for (var i = 0; i < 3; i++)
            eventContent(title: '$i번', start: DateTime(2026, 11, 25, 9 + i)),
        ],
      ),
    );
    expect(inCell(today, find.byType(MonthEventBar)), findsNWidgets(2));
    expect(inCell(today, find.text('+1')), findsOneWidget);
    expect(inCell(today, find.text('쉬는 날')), findsOneWidget);
  });

  testWidgets('주 시작이 월요일이면 첫 열이 월, 일요일이면 일', (tester) async {
    double x(Finder f) => tester.getCenter(f).dx;

    await pumpScheduleApp(tester, grid(weekStart: DateTime.monday));
    expect(x(find.text('월')), lessThan(x(find.text('일'))));
    // 2026-11-01 은 일요일 — 월요일 시작이면 마지막 열.
    expect(
      x(cell(DateTime(2026, 11))),
      moreOrLessEquals(x(find.text('일')), epsilon: 1),
    );

    await pumpScheduleApp(tester, grid());
    expect(x(find.text('일')), lessThan(x(find.text('월'))));
    expect(
      x(cell(DateTime(2026, 11))),
      moreOrLessEquals(x(find.text('일')), epsilon: 1),
    );
  });

  testWidgets('자정에 걸친 일정은 두 칸에, 며칠짜리는 걸친 칸마다', (tester) async {
    await pumpScheduleApp(
      tester,
      grid(
        events: [
          eventContent(
            title: '밤샘',
            start: DateTime(2026, 11, 10, 23),
            end: DateTime(2026, 11, 11, 1),
          ),
          eventContent(
            title: '워크숍',
            allDay: true,
            start: DateTime(2026, 11, 20),
            end: DateTime(2026, 11, 22),
          ),
        ],
      ),
    );

    for (final d in [10, 11]) {
      expect(inCell(DateTime(2026, 11, d), find.text('밤샘')), findsOneWidget);
    }
    expect(inCell(DateTime(2026, 11, 12), find.text('밤샘')), findsNothing);
    for (final d in [20, 21, 22]) {
      expect(inCell(DateTime(2026, 11, d), find.text('워크숍')), findsOneWidget);
    }
  });

  testWidgets('앞뒤 달의 날도 칸을 채우고 일정을 보인다', (tester) async {
    await pumpScheduleApp(
      tester,
      grid(
        events: [eventContent(title: '다음 달', start: DateTime(2026, 12, 2, 9))],
      ),
    );
    expect(find.byType(MonthCell), findsNWidgets(35));
    expect(find.text('다음 달'), findsOneWidget);
  });

  testWidgets('주 수는 달에 따라 4–6줄', (tester) async {
    await pumpScheduleApp(
      tester,
      grid(month: DateTime(2026, 2), selected: DateTime(2026, 2)),
    );
    expect(find.byType(MonthCell), findsNWidgets(28));
    await pumpScheduleApp(
      tester,
      KeyedSubtree(
        key: UniqueKey(),
        child: grid(month: DateTime(2026, 8), selected: DateTime(2026, 8)),
      ),
    );
    expect(find.byType(MonthCell), findsNWidgets(42));
    expect(tester.takeException(), isNull);
  });

  testWidgets('막대는 분류 색 — 없어진 분류는 기본 색, 다크는 다크 색', (tester) async {
    final events = [
      eventContent(
        title: '업무',
        categoryId: 'work',
        start: DateTime(2026, 11, 25, 9),
      ),
      eventContent(
        title: '떠돌이',
        categoryId: 'gone',
        start: DateTime(2026, 11, 25, 10),
      ),
    ];
    final categories = {
      kDefaultCategoryId: defaultCategory,
      'work': eventCategory('work', color: 4),
    };
    Color? bar(String title) =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .ancestor(
                            of: find.text(title),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color;
    Color? text(String title) =>
        tester.widget<Text>(find.text(title)).style?.color;

    await pumpScheduleApp(tester, grid(events: events, categories: categories));
    expect(bar('업무'), ScheduleColors.light.of(4));
    expect(text('업무'), ScheduleColors.light.onColor(4));
    expect(bar('떠돌이'), ScheduleColors.light.of(0));

    await pumpScheduleApp(
      tester,
      grid(events: events, categories: categories),
      dark: true,
    );
    expect(bar('업무'), ScheduleColors.dark.of(4));
    expect(text('업무'), ScheduleColors.dark.onColor(4));
  });

  testWidgets('칸을 누르면 그 날, 낭독은 날짜 · 공휴일 · 일정 수', (tester) async {
    final handle = tester.ensureSemantics();
    final picked = <DateTime>[];
    await pumpScheduleApp(
      tester,
      grid(
        onSelectDay: picked.add,
        holidays: {DateTime(2026, 11, 17): '쉬는 날'},
        events: [
          for (var i = 0; i < 3; i++)
            eventContent(start: DateTime(2026, 11, 25, 9 + i)),
        ],
      ),
    );

    await tester.tap(cell(DateTime(2026, 11, 17)));
    expect(picked, [DateTime(2026, 11, 17)]);

    expect(
      tester.getSemantics(cell(today)),
      isSemantics(
        label: '11월 25일 (수), 일정 3개',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(cell(DateTime(2026, 11, 17))),
      isSemantics(
        label: '11월 17일 (화) 쉬는 날, 일정 없음',
        isButton: true,
        isSelected: false,
      ),
    );
    handle.dispose();
  });

  group('달 넘기기', () {
    /// cubit 처럼 [month] 를 밖에서 쥔다. 알린 달은 [months] 에 쌓인다.
    Future<(ValueNotifier<DateTime>, List<DateTime>)> pumpControlled(
      WidgetTester tester,
    ) async {
      final month = ValueNotifier(nov);
      addTearDown(month.dispose);
      final months = <DateTime>[];
      await pumpScheduleApp(
        tester,
        ValueListenableBuilder(
          valueListenable: month,
          builder: (_, value, _) => grid(
            month: value,
            selected: value,
            onMonthChanged: (m) {
              months.add(m);
              month.value = m;
            },
          ),
        ),
      );
      return (month, months);
    }

    testWidgets('왼쪽으로 밀면 다음 달, 오른쪽이면 앞 달을 한 번씩 알린다', (tester) async {
      final (_, months) = await pumpControlled(tester);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(months, [DateTime(2026, 12)]);
      expect(cell(DateTime(2026, 12, 10)), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      expect(months, [DateTime(2026, 12), DateTime(2026, 11)]);
    });

    testWidgets('넘어가는 도중에 손으로 되돌려 놓으면 멈춘 달을 알린다', (tester) async {
      final (month, months) = await pumpControlled(tester);
      month.value = DateTime(2026, 12);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PageView)),
      );
      await gesture.moveBy(const Offset(120, 0));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(cell(DateTime(2026, 11, 10)), findsOneWidget);
      expect(month.value, DateTime(2026, 11));
      expect(months, [DateTime(2026, 11)]);
    });

    testWidgets('밖에서 달을 바꾸면 따라가고, 빠르게 바꿔도 되돌리지 않는다', (tester) async {
      final (month, months) = await pumpControlled(tester);

      month.value = DateTime(2026, 12);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      month.value = DateTime(2027);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      month.value = DateTime(2027, 2);
      await tester.pumpAndSettle();

      expect(cell(DateTime(2027, 2, 10)), findsOneWidget);
      expect(months, isEmpty);

      month.value = DateTime(2026, 6);
      await tester.pumpAndSettle();
      expect(cell(DateTime(2026, 6, 10)), findsOneWidget);
      expect(months, isEmpty);
    });
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배에서 넘치지 않는다($locale)', (tester) async {
      await pumpScheduleApp(
        tester,
        grid(
          month: DateTime(2026, 8),
          selected: DateTime(2026, 8),
          holidays: {
            for (var d = 1; d <= 31; d++)
              DateTime(2026, 8, d): '아주 긴 공휴일 이름 대체 공휴일',
          },
          events: [
            for (var d = 1; d <= 31; d++)
              for (var i = 0; i < 14; i++)
                eventContent(
                  title: '아주아주 긴 일정 제목입니다',
                  start: DateTime(2026, 8, d, i),
                ),
          ],
        ),
        locale: locale,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('+12'), findsWidgets);
    });
  }
}

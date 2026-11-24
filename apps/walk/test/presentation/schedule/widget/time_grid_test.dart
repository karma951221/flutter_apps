import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/presentation/schedule/cubit/schedule_state.dart';
import 'package:walk/presentation/schedule/widget/all_day_strip.dart';
import 'package:walk/presentation/schedule/widget/day_number.dart';
import 'package:walk/presentation/schedule/widget/schedule_block.dart';
import 'package:walk/presentation/schedule/widget/schedule_new_event_button.dart';
import 'package:walk/presentation/schedule/widget/time_grid.dart';
import 'package:walk/presentation/schedule/widget/time_grid_column.dart';
import 'package:walk/presentation/schedule/widget/time_grid_header.dart';
import 'package:walk/presentation/theme/schedule_colors.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  final today = DateTime(2026, 11, 25); // 수요일
  late MutableClock clock;
  late ValueNotifier<ScheduleState> state;
  late ValueNotifier<bool> active;
  late List<DateTime> created;
  late List<DateTime> createdAllDay;
  late List<DateTime> selected;
  late List<Occurrence> opened;
  late List<Occurrence> pressed;
  late int dayChanges;

  setUp(() {
    clock = MutableClock(DateTime(2026, 11, 25, 10));
    active = ValueNotifier(true);
    created = [];
    createdAllDay = [];
    selected = [];
    opened = [];
    pressed = [];
    dayChanges = 0;
  });

  List<Occurrence> occurrences(List<EventContent> events) => [
    for (final (i, e) in events.indexed) occurrence(e, id: 'e$i'),
  ];

  ScheduleState at(ScheduleState s, DateTime day) => s.copyWith(
    selectedDay: day,
    anchor: s.view == ScheduleView.week ? startOfWeek(day, s.weekStart) : day,
  );

  Future<void> pump(
    WidgetTester tester, {
    ScheduleView view = ScheduleView.day,
    List<EventContent> events = const [],
    Map<String, EventCategory>? categories,
    Map<DateTime, String> holidays = const {},
    DateTime? day,
    int weekStart = DateTime.sunday,
    Locale locale = const Locale('ko'),
    bool dark = false,
    bool is24Hour = true,
    Size size = const Size(360, 640),
    double textScale = 1,
    bool hasEvents = true,
  }) async {
    state = ValueNotifier(
      at(
        ScheduleState(
          view: view,
          anchor: today,
          selectedDay: today,
          today: today,
          weekStart: weekStart,
          listFrom: today,
          occurrences: occurrences(events),
          hasEvents: hasEvents,
          categories: categories ?? {kDefaultCategoryId: defaultCategory},
        ),
        day ?? today,
      ),
    );
    addTearDown(state.dispose);
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(alwaysUse24HourFormat: is24Hour, size: size),
          child: ListenableBuilder(
            listenable: Listenable.merge([state, active]),
            builder: (_, _) => TimeGrid(
              key: ValueKey(state.value.view),
              state: state.value,
              clock: clock,
              active: active.value,
              holidayOf: FakeHolidayCalendar(holidays).nameOf,
              onSelectDay: (d) {
                selected.add(d);
                state.value = at(state.value, d);
              },
              onOpen: opened.add,
              onLongPress: pressed.add,
              onCreate: created.add,
              onCreateAllDay: createdAllDay.add,
              onDayChanged: () => dayChanges++,
            ),
          ),
        ),
      ),
      locale: locale,
      dark: dark,
      size: size,
      textScale: textScale,
    );
  }

  Finder column(DateTime day) =>
      find.byWidgetPredicate((w) => w is TimeGridColumn && w.day == day);
  Finder block(String title, [DateTime? day]) => find.descendant(
    of: column(day ?? today),
    matching: find.byWidgetPredicate(
      (w) => w is ScheduleBlock && w.occurrence.content.title == title,
    ),
  );
  Finder bar(String title) => find.descendant(
    of: find.byType(AllDayStrip),
    matching: find.byWidgetPredicate(
      (w) => w is ScheduleBlock && w.occurrence.content.title == title,
    ),
  );
  Finder header(DateTime day) =>
      find.byWidgetPredicate((w) => w is TimeGridHeaderCell && w.day == day);
  Finder vertical() => find.descendant(
    of: find.byType(TimeGrid),
    matching: find.byKey(TimeGrid.scrollKey),
  );
  double hour(WidgetTester tester, [DateTime? day]) =>
      tester.getSize(column(day ?? today)).height / 24;

  /// 블록의 위 · 아래(시).
  (double, double) hoursOf(WidgetTester tester, String title, [DateTime? day]) {
    final c = tester.getRect(column(day ?? today));
    final b = tester.getRect(block(title, day));
    final h = hour(tester, day);
    return ((b.top - c.top) / h, (b.bottom - c.top) / h);
  }

  ScrollPosition position(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(of: vertical().first, matching: find.byType(Scrollable))
            .first,
      )
      .position;
  double offset(WidgetTester tester) => position(tester).pixels;

  /// [day] 열의 [hours] 시 자리(화면 좌표).
  Offset pointAt(WidgetTester tester, double hours, [DateTime? day]) {
    final c = tester.getRect(column(day ?? today));
    return Offset(c.center.dx, c.top + hours * hour(tester, day));
  }

  EventContent timed(
    String title,
    int h,
    int mi, {
    int? toH,
    int toMi = 0,
    int day = 25,
    int? toDay,
  }) => eventContent(
    title: title,
    start: DateTime(2026, 11, day, h, mi),
    end: DateTime(
      2026,
      11,
      toDay ?? day,
      toH ?? h + 1,
      toH == null ? mi : toMi,
    ),
  );

  group('눈금', () {
    testWidgets('하루 24시간, 시각대로 놓인다', (tester) async {
      await pump(tester, events: [timed('회의', 9, 30, toH: 11)]);
      final (from, to) = hoursOf(tester, '회의');
      expect(from, moreOrLessEquals(9.5, epsilon: 0.01));
      expect(to, moreOrLessEquals(11, epsilon: 0.01));
      expect(
        tester.getSize(block('회의')).width,
        moreOrLessEquals(tester.getSize(column(today)).width),
      );
      expect(find.text('09:00'), findsOneWidget);
      expect(find.text('23:00'), findsOneWidget);
    });

    testWidgets('겹친 둘은 반반 폭으로 나란히', (tester) async {
      await pump(
        tester,
        events: [timed('가', 9, 0, toH: 11), timed('나', 10, 0, toH: 12)],
      );
      final c = tester.getRect(column(today));
      final a = tester.getRect(block('가'));
      final b = tester.getRect(block('나'));
      expect(a.width, moreOrLessEquals(c.width / 2));
      expect(b.width, moreOrLessEquals(c.width / 2));
      expect(a.left, moreOrLessEquals(c.left));
      expect(b.left, moreOrLessEquals(a.right));
    });

    testWidgets('맞닿은 둘은 온 폭', (tester) async {
      await pump(
        tester,
        events: [timed('가', 9, 0, toH: 10), timed('나', 10, 0, toH: 11)],
      );
      final width = tester.getSize(column(today)).width;
      expect(tester.getSize(block('가')).width, moreOrLessEquals(width));
      expect(tester.getSize(block('나')).width, moreOrLessEquals(width));
    });

    testWidgets('자정에 걸친 일정은 두 날에 잘려 보인다', (tester) async {
      final tomorrow = DateTime(2026, 11, 26);
      await pump(
        tester,
        view: ScheduleView.week,
        events: [timed('밤샘', 22, 0, toDay: 26, toH: 2)],
      );
      final (f1, t1) = hoursOf(tester, '밤샘');
      expect(f1, moreOrLessEquals(22, epsilon: 0.01));
      expect(t1, moreOrLessEquals(24, epsilon: 0.01));
      final (f2, t2) = hoursOf(tester, '밤샘', tomorrow);
      expect(f2, moreOrLessEquals(0, epsilon: 0.01));
      expect(t2, moreOrLessEquals(2, epsilon: 0.01));
    });

    testWidgets('자정 정각에 끝나면 다음 날에는 없다', (tester) async {
      await pump(
        tester,
        view: ScheduleView.week,
        events: [timed('늦은 밤', 22, 0, toDay: 26, toH: 0)],
      );
      expect(block('늦은 밤'), findsOneWidget);
      expect(block('늦은 밤', DateTime(2026, 11, 26)), findsNothing);
    });

    // TZ=America/New_York 로도 돌린다(3월 8일 23시간 · 11월 1일 25시간).
    for (final date in [DateTime(2026, 3, 8), DateTime(2026, 11)]) {
      testWidgets('DST 날에도 24줄이고 벽시계 자리(${date.month}/${date.day})', (
        tester,
      ) async {
        await pump(
          tester,
          day: date,
          events: [
            eventContent(
              title: '저녁',
              start: DateTime(date.year, date.month, date.day, 19),
              end: DateTime(date.year, date.month, date.day, 20),
            ),
          ],
        );
        for (var h = 1; h < 24; h++) {
          expect(
            find.text('${h.toString().padLeft(2, '0')}:00'),
            findsOneWidget,
          );
        }
        final c = tester.getRect(column(date));
        final b = tester.getRect(block('저녁', date));
        expect(
          (b.top - c.top) / c.height * 24,
          moreOrLessEquals(19, epsilon: 0.01),
        );
        await tester.longPressAt(pointAt(tester, 10.2, date));
        expect(created, [DateTime(date.year, date.month, date.day, 10)]);
      });
    }

    testWidgets('분류 색과 그 위 글자색 — 없어진 분류는 기본 색', (tester) async {
      final events = [
        timed('업무', 9, 0).copyWith(categoryId: 'work'),
        timed('떠돌이', 11, 0).copyWith(categoryId: 'gone'),
      ];
      final categories = {
        kDefaultCategoryId: defaultCategory,
        'work': eventCategory('work', color: 4),
      };
      Color? color(String title) => tester
          .widget<Material>(
            find.descendant(of: block(title), matching: find.byType(Material)),
          )
          .color;
      Color? text(String title) =>
          tester.widget<Text>(find.text(title)).style?.color;
      for (final (dark, colors) in [
        (false, ScheduleColors.light),
        (true, ScheduleColors.dark),
      ]) {
        await pump(tester, events: events, categories: categories, dark: dark);
        expect(color('업무'), colors.of(4));
        expect(text('업무'), colors.onColor(4));
        expect(color('떠돌이'), colors.of(0));
      }
    });

    testWidgets('아주 짧거나 좁아도 넘치지 않는다', (tester) async {
      await pump(
        tester,
        view: ScheduleView.week,
        textScale: 1.3,
        events: [
          for (var i = 0; i < 24; i++)
            timed('아주 긴 제목 아주 긴 제목 $i', 10, 0, toH: 10, toMi: i % 2),
          timed('하나뿐인 짧은 것', 15, 0, toH: 15, toMi: 5),
        ],
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(block('하나뿐인 짧은 것')).height,
        moreOrLessEquals(hour(tester) / 4),
      );
    });

    testWidgets('일 보기는 시각 · 장소까지', (tester) async {
      await pump(
        tester,
        events: [
          timed('회의', 9, 0, toH: 11).copyWith(place: '회사'),
          timed('짧은 것', 13, 0, toH: 13, toMi: 10),
        ],
      );
      expect(find.text('09:00–11:00 · 회사'), findsOneWidget);
      expect(find.text('13:00–13:10'), findsNothing);
    });
  });

  group('종일 칸', () {
    testWidgets('종일은 눈금이 아니라 위의 칸에, 며칠짜리는 이어진 막대', (tester) async {
      await pump(
        tester,
        view: ScheduleView.week,
        events: [
          eventContent(
            title: '워크숍',
            allDay: true,
            start: DateTime(2026, 11, 24),
            end: DateTime(2026, 11, 26),
          ),
        ],
      );
      expect(find.byType(ScheduleBlock), findsOneWidget);
      final b = tester.getRect(bar('워크숍'));
      final first = tester.getRect(column(DateTime(2026, 11, 24)));
      final last = tester.getRect(column(DateTime(2026, 11, 26)));
      expect(b.left, moreOrLessEquals(first.left, epsilon: 0.1));
      expect(b.right, moreOrLessEquals(last.right, epsilon: 0.1));
      expect(find.text('종일'), findsOneWidget);
    });

    testWidgets('24시간 이상인 시각 일정도 종일 칸에', (tester) async {
      await pump(
        tester,
        view: ScheduleView.week,
        events: [timed('출장', 10, 0, toDay: 26, toH: 10)],
      );
      expect(bar('출장'), findsOneWidget);
      expect(block('출장'), findsNothing);
    });

    testWidgets('많아도 높이가 정해져 있고 스크롤로 다 본다', (tester) async {
      await pump(
        tester,
        events: [
          for (var i = 0; i < 12; i++)
            eventContent(title: '종일 $i', allDay: true, start: today),
        ],
      );
      expect(tester.takeException(), isNull);
      final strip = tester.getRect(find.byType(AllDayStrip));
      expect(strip.height, lessThan(640 * 0.3));
      expect(bar('종일 9').hitTestable(), findsNothing);
      await tester.drag(find.byType(AllDayStrip), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(bar('종일 9').hitTestable(), findsOneWidget);
    });

    testWidgets('빈 칸을 길게 누르면 그날 종일 일정', (tester) async {
      await pump(tester, view: ScheduleView.week);
      final strip = tester.getRect(find.byType(AllDayStrip));
      final thu = tester.getRect(column(DateTime(2026, 11, 26)));
      await tester.longPressAt(Offset(thu.center.dx, strip.center.dy));
      expect(createdAllDay, [DateTime(2026, 11, 26)]);
      expect(created, isEmpty);
    });

    testWidgets('막대를 누르면 상세, 길게 누르면 동작', (tester) async {
      await pump(
        tester,
        events: [eventContent(title: '기념일', allDay: true, start: today)],
      );
      await tester.tap(bar('기념일'));
      await tester.longPress(bar('기념일'));
      expect(opened.single.content.title, '기념일');
      expect(pressed.single.content.title, '기념일');
      expect(createdAllDay, isEmpty);
    });
  });

  group('누르기', () {
    testWidgets('빈 칸을 길게 누르면 30분 단위로 내린 시각', (tester) async {
      await pump(tester, size: const Size(360, 1600));
      for (final (hours, expected) in [
        (14 + 40 / 60, DateTime(2026, 11, 25, 14, 30)),
        (14 + 29 / 60, DateTime(2026, 11, 25, 14)),
        (14.5, DateTime(2026, 11, 25, 14, 30)),
        (23 + 40 / 60, DateTime(2026, 11, 25, 23, 30)),
        (0.1, DateTime(2026, 11, 25)),
      ]) {
        created.clear();
        await tester.longPressAt(pointAt(tester, hours));
        expect(created, [expected]);
      }
    });

    testWidgets('주 보기는 누른 열의 날', (tester) async {
      await pump(tester, view: ScheduleView.week);
      final sat = DateTime(2026, 11, 28);
      await tester.longPressAt(pointAt(tester, 11.7, sat));
      expect(created, [DateTime(2026, 11, 28, 11, 30)]);
    });

    testWidgets('짧게 누르면 아무 일도 없다', (tester) async {
      await pump(tester);
      await tester.tapAt(pointAt(tester, 11));
      await tester.pumpAndSettle();
      expect(created, isEmpty);
      expect(selected, isEmpty);
    });

    testWidgets('일정을 누르면 상세, 길게 누르면 동작 — 새 일정이 아니다', (tester) async {
      await pump(tester, events: [timed('회의', 10, 0)]);
      await tester.tap(block('회의'));
      await tester.longPress(block('회의'));
      expect(opened.single.content.title, '회의');
      expect(pressed.single.content.title, '회의');
      expect(created, isEmpty);
    });
  });

  group('처음 스크롤', () {
    testWidgets('오늘이 들면 지금 시각 — 위에 조금 여유', (tester) async {
      clock.value = DateTime(2026, 11, 25, 15, 30);
      for (final view in [ScheduleView.day, ScheduleView.week]) {
        await pump(tester, view: view);
        expect(
          offset(tester),
          moreOrLessEquals(14.5 * hour(tester), epsilon: 0.5),
        );
        expect(find.byType(NowLine).hitTestable(), findsNothing);
        final line = tester.getRect(find.byType(NowLine));
        final body = tester.getRect(vertical().first);
        expect(line.center.dy, greaterThan(body.top));
        expect(line.center.dy, lessThan(body.bottom));
      }
    });

    testWidgets('오늘이 없으면 8시', (tester) async {
      clock.value = DateTime(2026, 11, 25, 15, 30);
      final other = DateTime(2026, 12, 9);
      for (final view in [ScheduleView.day, ScheduleView.week]) {
        await pump(tester, view: view, day: other);
        final h = hour(tester, other);
        expect(offset(tester), moreOrLessEquals(7 * h, epsilon: 0.5));
        expect(find.byType(NowLine), findsNothing);
      }
    });

    testWidgets('새벽이면 맨 위, 밤이면 맨 아래에 멈춘다 — 튕기지 않는다', (tester) async {
      clock.value = DateTime(2026, 11, 25, 0, 10);
      await pump(tester);
      expect(offset(tester), 0);

      clock.value = DateTime(2026, 11, 25, 23, 50);
      await pump(tester, view: ScheduleView.week);
      final week = position(tester);
      expect(week.pixels, week.maxScrollExtent);

      // 처음 그릴 때부터 끝이다(넘쳤다가 되돌아오지 않는다).
      state.value = at(state.value.copyWith(view: ScheduleView.day), today);
      await tester.pump();
      final day = position(tester);
      expect(day, isNot(same(week)));
      expect(day.pixels, day.maxScrollExtent);
      expect(
        tester.getRect(column(today)).bottom,
        lessThan(640),
        reason: '옮긴 자리로 그린다',
      );
    });

    testWidgets('다시 그리거나 다시 읽어도 스크롤은 그대로', (tester) async {
      await pump(tester);
      await tester.drag(vertical(), const Offset(0, 150));
      await tester.pumpAndSettle();
      final kept = offset(tester);
      state.value = state.value.copyWith(
        loading: true,
        occurrences: occurrences([timed('새것', 9, 0)]),
      );
      await tester.pumpAndSettle();
      state.value = state.value.copyWith(loading: false);
      clock.advance(const Duration(minutes: 1));
      await tester.pump(const Duration(minutes: 1));
      expect(offset(tester), kept);
    });

    testWidgets('넘겨도 보던 자리를 지킨다', (tester) async {
      for (final view in [ScheduleView.day, ScheduleView.week]) {
        await pump(tester, view: view);
        await tester.drag(vertical(), const Offset(0, 333));
        await tester.pumpAndSettle();
        final kept = offset(tester);
        await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
        await tester.pumpAndSettle();
        expect(offset(tester), kept);

        state.value = at(state.value, addDays(state.value.selectedDay, 40));
        await tester.pumpAndSettle();
        expect(offset(tester), kept);

        state.value = at(state.value, today);
        await tester.pumpAndSettle();
        expect(offset(tester), kept);
      }
    });

    testWidgets('보기를 바꾸면 다시 지금 시각', (tester) async {
      await pump(tester);
      final first = offset(tester);
      await tester.drag(vertical(), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(offset(tester), isNot(first));
      state.value = at(state.value.copyWith(view: ScheduleView.week), today);
      await tester.pumpAndSettle();
      expect(offset(tester), moreOrLessEquals(first, epsilon: 0.5));
    });

    testWidgets('scrollToNow — 지금 시각으로 돌아온다', (tester) async {
      await pump(tester);
      final first = offset(tester);
      await tester.drag(vertical(), const Offset(0, 200));
      await tester.pumpAndSettle();
      tester.state<TimeGridState>(find.byType(TimeGrid)).scrollToNow();
      await tester.pumpAndSettle();
      expect(offset(tester), moreOrLessEquals(first, epsilon: 0.5));
    });

    testWidgets('마지막 시간이 ＋ 에 가리지 않는다', (tester) async {
      await pump(tester);
      await tester.fling(vertical(), const Offset(0, -3000), 5000);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(column(today)).bottom,
        lessThanOrEqualTo(640 - ScheduleNewEventButton.clearance),
      );
    });
  });

  group('지금 선', () {
    double lineHour(WidgetTester tester) {
      final c = tester.getRect(column(today));
      return (tester.getRect(find.byType(NowLine)).center.dy - c.top) /
          hour(tester);
    }

    testWidgets('오늘 열의 지금 시각에만', (tester) async {
      clock.value = DateTime(2026, 11, 25, 10, 30);
      await pump(tester, view: ScheduleView.week);
      expect(find.byType(NowLine), findsOneWidget);
      expect(
        find.descendant(of: column(today), matching: find.byType(NowLine)),
        findsOneWidget,
      );
      expect(lineHour(tester), moreOrLessEquals(10.5, epsilon: 0.01));
    });

    testWidgets('분이 바뀔 때마다 옮긴다', (tester) async {
      clock.value = DateTime(2026, 11, 25, 10, 0, 40);
      await pump(tester);
      clock.value = DateTime(2026, 11, 25, 10, 1);
      await tester.pump(const Duration(seconds: 20));
      await tester.pump();
      expect(lineHour(tester), moreOrLessEquals(10 + 1 / 60, epsilon: 0.005));
      clock.value = DateTime(2026, 11, 25, 10, 2);
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(lineHour(tester), moreOrLessEquals(10 + 2 / 60, epsilon: 0.005));
    });

    testWidgets('가려지면 멈추고, 다시 보이면 바로 따라잡는다', (tester) async {
      await pump(tester);
      active.value = false;
      await tester.pump();
      clock.value = DateTime(2026, 11, 25, 12);
      await tester.pump(const Duration(minutes: 5));
      await tester.pump();
      expect(lineHour(tester), moreOrLessEquals(10, epsilon: 0.01));

      active.value = true;
      await tester.pumpAndSettle();
      expect(lineHour(tester), moreOrLessEquals(12, epsilon: 0.01));
    });

    testWidgets('앱이 뒤로 가면 멈추고, 돌아오면 따라잡는다', (tester) async {
      await pump(tester);
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      // 뒤에 있는 동안은 프레임이 없다 — 날이 바뀌어도 알리지 않는지로 멈춘 것을 본다.
      clock.value = DateTime(2026, 11, 26, 0, 1);
      await tester.pump(const Duration(minutes: 5));
      expect(dayChanges, 0);
      clock.value = DateTime(2026, 11, 25, 12);
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pumpAndSettle();
      expect(lineHour(tester), moreOrLessEquals(12, epsilon: 0.01));
      expect(dayChanges, 0);
    });

    testWidgets('보는 동안 자정을 넘기면 알린다', (tester) async {
      clock.value = DateTime(2026, 11, 25, 23, 59);
      await pump(tester);
      expect(dayChanges, 0);
      clock.value = DateTime(2026, 11, 26);
      await tester.pump(const Duration(minutes: 1));
      expect(dayChanges, 1);
    });
  });

  group('넘기기', () {
    testWidgets('일 — 밀면 하루', (tester) async {
      await pump(tester);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(selected, [DateTime(2026, 11, 26)]);
      expect(column(DateTime(2026, 11, 26)), findsOneWidget);
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      expect(selected.last, today);
    });

    testWidgets('주 — 밀면 이레, 요일을 지킨다', (tester) async {
      await pump(tester, view: ScheduleView.week);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(selected, [DateTime(2026, 12, 2)]);
      expect(column(DateTime(2026, 11, 29)), findsOneWidget);
      expect(column(DateTime(2026, 12, 5)), findsOneWidget);
      expect(column(DateTime(2026, 12, 6)), findsNothing);
    });

    testWidgets('세로로 밀면 스크롤만, 가로로 밀면 넘기기만', (tester) async {
      await pump(tester);
      final before = offset(tester);
      await tester.drag(vertical(), const Offset(15, 200));
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
      expect(offset(tester), lessThan(before));

      final kept = offset(tester);
      await tester.fling(vertical(), const Offset(-300, 20), 1500);
      await tester.pumpAndSettle();
      expect(selected, hasLength(1));
      expect(offset(tester), kept);
    });

    testWidgets('주 시작 설정을 따르고 바뀌면 다시 놓인다', (tester) async {
      await pump(tester, view: ScheduleView.week, weekStart: DateTime.monday);
      expect(column(DateTime(2026, 11, 22)), findsNothing);
      expect(column(DateTime(2026, 11, 23)), findsOneWidget);
      expect(column(DateTime(2026, 11, 29)), findsOneWidget);

      state.value = at(
        state.value.copyWith(weekStart: DateTime.sunday),
        state.value.selectedDay,
      );
      await tester.pumpAndSettle();
      expect(column(DateTime(2026, 11, 22)), findsOneWidget);
      expect(column(DateTime(2026, 11, 29)), findsNothing);
      expect(selected, isEmpty);
    });
  });

  group('날짜 머리', () {
    testWidgets('공휴일은 이름과 error 색 날짜, 오늘은 동그라미', (tester) async {
      final thu = DateTime(2026, 11, 26);
      for (final view in [ScheduleView.week, ScheduleView.day]) {
        await pump(
          tester,
          view: view,
          day: view == ScheduleView.day ? thu : null,
          holidays: {thu: '쉬는 날'},
        );
        final error = Theme.of(
          tester.element(find.byType(TimeGrid)),
        ).colorScheme.error;
        Finder inCell(DateTime d, String text) =>
            find.descendant(of: header(d), matching: find.text(text));
        expect(inCell(thu, '쉬는 날'), findsOneWidget);
        expect(tester.widget<Text>(inCell(thu, '26')).style?.color, error);
        if (view == ScheduleView.week) {
          expect(
            tester.widget<Text>(inCell(today, '25')).style?.color,
            Theme.of(
              tester.element(find.byType(TimeGrid)),
            ).colorScheme.onPrimary,
          );
        }
      }
    });

    testWidgets('주 보기에서 날짜를 누르면 그 날을 고른다', (tester) async {
      await pump(tester, view: ScheduleView.week);
      await tester.tap(header(DateTime(2026, 11, 27)));
      await tester.pumpAndSettle();
      expect(selected, [DateTime(2026, 11, 27)]);
      expect(
        tester.getSemantics(header(DateTime(2026, 11, 27))),
        isSemantics(isSelected: true, isButton: true, hasTapAction: true),
      );
    });

    testWidgets('낭독 — 날짜 · 공휴일 · 일정 수, 동작으로 새 일정 · 새 종일 일정', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        view: ScheduleView.week,
        holidays: {today: '쉬는 날'},
        events: [
          timed('회의', 9, 0),
          eventContent(title: '기념일', allDay: true, start: today),
        ],
      );
      final node = tester.getSemantics(header(today));
      expect(node.label, '11월 25일 (수) 쉬는 날, 일정 2개');
      void perform(DateTime day, String label) => tester.semantics.customAction(
        find.semantics.byLabel(tester.getSemantics(header(day)).label),
        CustomSemanticsAction(label: label),
      );
      perform(today, '새 일정');
      expect(created, [DateTime(2026, 11, 25, 11)]); // 오늘은 다음 정각
      perform(today, '새 종일 일정');
      expect(createdAllDay, [today]);

      perform(DateTime(2026, 11, 27), '새 일정');
      expect(created.last, DateTime(2026, 11, 27, 9));
      handle.dispose();
    });

    testWidgets('블록의 낭독 — 제목 · 날짜 · 시각 · 분류, 누르기 · 길게 누르기', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, events: [timed('회의', 10, 0)]);
      expect(
        tester.getSemantics(block('회의')),
        isSemantics(
          label: '회의, 11월 25일 (수), 10:00–11:00, 내 일정',
          isButton: true,
          hasTapAction: true,
          hasLongPressAction: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('낭독에는 자리를 모르는 길게 누르기가 없다', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, view: ScheduleView.week);
    expect(
      find.semantics.byAction(SemanticsAction.longPress).evaluate(),
      isEmpty,
    );
    handle.dispose();
  });

  testWidgets('길게 누르기를 안내한다', (tester) async {
    await pump(tester);
    await tester.fling(vertical(), const Offset(0, -3000), 5000);
    await tester.pumpAndSettle();
    expect(
      find.text('빈 시간을 길게 누르면 새 일정, 일정을 길게 누르면 고치기 · 복제 · 지우기'),
      findsOneWidget,
    );
  });

  group('첫 사용 안내', () {
    const first = '일정을 적어 두면 제때 알려 줘요\n＋ 를 눌러 첫 일정을 적어 보세요';
    const longPress = '빈 시간을 길게 누르면 새 일정, 일정을 길게 누르면 고치기 · 복제 · 지우기';

    for (final view in [ScheduleView.week, ScheduleView.day]) {
      testWidgets('일정이 하나도 없으면 머리 아래 눈금 위에 스크롤 없이 보인다(${view.name})', (
        tester,
      ) async {
        await pump(tester, view: view, hasEvents: false);
        final grid = tester.getRect(vertical()).top;
        final headerBottom = tester.getRect(header(today)).bottom;
        for (final t in [first, longPress]) {
          expect(find.text(t), findsOneWidget);
          final r = tester.getRect(find.text(t));
          expect(r.top, greaterThanOrEqualTo(headerBottom));
          expect(r.bottom, lessThanOrEqualTo(grid));
          expect(r.bottom, lessThanOrEqualTo(640));
        }
      });

      testWidgets('눈금을 스크롤해도 안내는 그 자리에 있다(${view.name})', (tester) async {
        await pump(tester, view: view, hasEvents: false);
        final before = tester.getTopLeft(find.text(longPress));
        await tester.fling(vertical(), const Offset(0, -3000), 5000);
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.text(longPress)), before);
      });

      testWidgets('일정이 있으면 첫 사용 안내는 없고 길게 누르기 안내는 눈금 아래에 한 번(${view.name})', (
        tester,
      ) async {
        await pump(tester, view: view);
        expect(find.textContaining('첫 일정'), findsNothing);
        await tester.fling(vertical(), const Offset(0, -3000), 5000);
        await tester.pumpAndSettle();
        expect(find.text(longPress), findsOneWidget);
      });

      testWidgets('첫 사용이면 길게 누르기 안내는 눈금 아래에 또 나오지 않는다(${view.name})', (
        tester,
      ) async {
        await pump(tester, view: view, hasEvents: false);
        await tester.fling(vertical(), const Offset(0, -3000), 5000);
        await tester.pumpAndSettle();
        expect(find.text(longPress), findsOneWidget);
        expect(
          tester.getRect(find.text(longPress)).bottom,
          lessThanOrEqualTo(tester.getRect(vertical()).top),
        );
      });

      for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
        for (final height in const [432.0, 400.0]) {
          testWidgets(
            '탭 몸통 360×${height.round()} · 1.3배 첫 사용 — 날짜 머리 · 안내가 스크롤 없이 보이고 눈금도 남는다(${view.name}, $locale)',
            (tester) async {
              await pump(
                tester,
                view: view,
                hasEvents: false,
                locale: locale,
                textScale: 1.3,
                size: Size(360, height),
              );
              expect(tester.takeException(), isNull);
              expect(header(today).hitTestable(), findsOneWidget);
              expect(find.byType(AllDayStrip).hitTestable(), findsOneWidget);
              // 안내 첫 줄이 보인다(짧은 안내여도 첫 일정을 알린다).
              final hint = find.byWidgetPredicate(
                (w) =>
                    w is Text &&
                    (w.data ?? '').contains(switch (locale.languageCode) {
                      'ko' => '첫 일정',
                      'en' => 'first event',
                      _ => '最初の予定',
                    }),
              );
              expect(hint.hitTestable(), findsOneWidget);
              expect(
                tester.getRect(hint).bottom,
                lessThanOrEqualTo(tester.getRect(vertical()).top),
              );
              // 눈금은 세 시간쯤 보인다.
              expect(
                tester.getSize(vertical()).height,
                greaterThanOrEqualTo(3 * hour(tester) - 1),
              );
            },
          );
        }
      }

      for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
        testWidgets(
          '360dp · 1.3배에서 안내가 넘치지 않고 눈금도 남는다(${view.name}, $locale)',
          (tester) async {
            await pump(
              tester,
              view: view,
              hasEvents: false,
              locale: locale,
              textScale: 1.3,
            );
            expect(tester.takeException(), isNull);
            expect(tester.getSize(vertical()).height, greaterThan(100));
          },
        );
      }

      testWidgets('아주 낮은 화면에서도 넘치지 않고 머리는 그대로 고정이다(${view.name})', (
        tester,
      ) async {
        await pump(
          tester,
          view: view,
          hasEvents: false,
          size: const Size(640, 300),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        expect(header(today).hitTestable(), findsOneWidget);
      });
    }
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    for (final view in [ScheduleView.week, ScheduleView.day]) {
      for (final dark in [false, true]) {
        for (final is24Hour in [true, false]) {
          testWidgets(
            '360dp · 1.3배에서 넘치지 않는다($locale, ${view.name}, dark: $dark, 24h: $is24Hour)',
            (tester) async {
              final title = '아주아주 긴 일정 제목입니다 very long title';
              await pump(
                tester,
                view: view,
                locale: locale,
                dark: dark,
                is24Hour: is24Hour,
                textScale: 1.3,
                holidays: {
                  for (var d = 22; d <= 28; d++)
                    DateTime(2026, 11, d): '아주 긴 공휴일 이름 대체 공휴일',
                },
                events: [
                  for (var d = 22; d <= 28; d++)
                    for (var i = 0; i < 6; i++) ...[
                      timed('$title $i', 9 + i, 0, toH: 10 + i, day: d),
                      timed('$title $i', 9, i, day: d),
                      eventContent(
                        title: title,
                        allDay: true,
                        start: DateTime(2026, 11, d),
                      ),
                    ],
                ],
              );
              expect(tester.takeException(), isNull);
              // 열은 화면 안을 남김없이 나눈다.
              final first = view == ScheduleView.week
                  ? DateTime(2026, 11, 22)
                  : today;
              final last = view == ScheduleView.week
                  ? DateTime(2026, 11, 28)
                  : today;
              expect(tester.getRect(column(first)).left, lessThan(90));
              expect(
                tester.getRect(column(last)).right,
                lessThanOrEqualTo(360.01),
              );
              // 날짜 · 요일이 잘리지 않는다.
              for (final p in tester.renderObjectList<RenderParagraph>(
                find.descendant(
                  of: find.byType(DayNumber),
                  matching: find.byType(RichText),
                ),
              )) {
                expect(p.didExceedMaxLines, isFalse);
              }
            },
          );
        }
      }
    }
  }

  for (final height in [60.0, 130.0, 200.0]) {
    testWidgets('낮은 화면(가로 · 띠, $height)에서도 넘치지 않고 눈금이 스크롤된다', (tester) async {
      await pump(
        tester,
        view: ScheduleView.week,
        size: Size(640, height),
        textScale: 1.3,
        holidays: {today: '쉬는 날'},
        events: [
          for (var i = 0; i < 5; i++)
            eventContent(title: '종일 $i', allDay: true, start: today),
        ],
      );
      expect(tester.takeException(), isNull);
      // 머리가 함께 스크롤돼도 처음 자리는 눈금 기준이다.
      final before = offset(tester);
      expect(before, moreOrLessEquals(9 * hour(tester), epsilon: 0.5));
      expect(
        tester.getRect(column(today)).top,
        moreOrLessEquals(tester.getRect(vertical()).top - before, epsilon: 0.5),
      );
      await tester.drag(vertical(), const Offset(0, -40));
      await tester.pumpAndSettle();
      expect(offset(tester), greaterThan(before));
    });
  }
}

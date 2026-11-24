import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/usecase/occurrences.dart';
import 'package:walk/presentation/schedule/widget/agenda_list.dart';
import 'package:walk/presentation/schedule/widget/category_dot.dart';

import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  final categories = {
    kDefaultCategoryId: defaultCategory,
    'work': eventCategory('work', color: 4),
  };

  Widget list(
    List<Occurrence> all, {
    String Function(DateTime)? headerOf,
    bool reversed = false,
    void Function(Occurrence)? onOpen,
    void Function(Occurrence)? onLongPress,
  }) => CustomScrollView(
    slivers: [
      AgendaList(
        byDay: occurrencesByDay(all),
        categories: categories,
        headerOf: headerOf,
        reversed: reversed,
        onOpen: onOpen ?? (_) {},
        onLongPress: onLongPress ?? (_) {},
      ),
    ],
  );

  double y(WidgetTester tester, String text) =>
      tester.getCenter(find.text(text)).dy;

  testWidgets('행 — 분류 색 띠 · 시각 · 제목 · 장소 · 반복', (tester) async {
    await pumpScheduleApp(
      tester,
      list([
        occurrence(
          eventContent(
            title: '팀 회의',
            place: '회사',
            categoryId: 'work',
            start: DateTime(2026, 11, 25, 10),
          ),
          id: 'a',
          repeats: true,
        ),
      ]),
    );

    expect(find.text('팀 회의'), findsOneWidget);
    expect(find.text('10:00–11:00 · 회사'), findsOneWidget);
    expect(find.byIcon(Icons.repeat), findsOneWidget);
    expect(
      tester.widget<CategoryDot>(find.byType(CategoryDot)).category,
      categories['work'],
    );
  });

  testWidgets('장소 없는 홑 일정은 시각만, ⟳ 없음 · 없어진 분류는 기본 분류', (tester) async {
    await pumpScheduleApp(
      tester,
      list([
        occurrence(
          eventContent(
            title: '생일',
            categoryId: 'gone',
            allDay: true,
            start: DateTime(2026, 11, 25),
          ),
        ),
      ]),
    );

    expect(find.text('종일'), findsOneWidget);
    expect(find.byIcon(Icons.repeat), findsNothing);
    expect(
      tester.widget<CategoryDot>(find.byType(CategoryDot)).category,
      defaultCategory,
    );
  });

  testWidgets('날짜 머리 아래 그날의 행 — 며칠짜리는 날마다 꼬리를 달고', (tester) async {
    await pumpScheduleApp(
      tester,
      list([
        occurrence(
          eventContent(
            title: '워크숍',
            allDay: true,
            start: DateTime(2026, 11, 25),
            end: DateTime(2026, 11, 26),
          ),
          id: 'a',
        ),
        occurrence(
          eventContent(title: '저녁', start: DateTime(2026, 11, 26, 19)),
          id: 'b',
        ),
      ], headerOf: (d) => '${d.day}일 머리'),
    );

    expect(find.text('종일 (1/2일)'), findsOneWidget);
    expect(find.text('종일 (2/2일)'), findsOneWidget);
    expect(y(tester, '25일 머리'), lessThan(y(tester, '종일 (1/2일)')));
    expect(y(tester, '종일 (1/2일)'), lessThan(y(tester, '26일 머리')));
    expect(y(tester, '26일 머리'), lessThan(y(tester, '저녁')));
  });

  testWidgets('reversed 는 아래에서 위로 자라는 슬리버용 — 항목 순서가 거꾸로', (tester) async {
    await pumpScheduleApp(
      tester,
      list(
        [
          occurrence(
            eventContent(title: '하나', start: DateTime(2026, 11, 25, 9)),
            id: 'a',
          ),
          occurrence(
            eventContent(title: '둘', start: DateTime(2026, 11, 26, 9)),
            id: 'b',
          ),
        ],
        headerOf: (d) => '${d.day}일 머리',
        reversed: true,
      ),
    );
    expect(y(tester, '둘'), lessThan(y(tester, '26일 머리')));
    expect(y(tester, '26일 머리'), lessThan(y(tester, '하나')));
  });

  testWidgets('누르기 · 길게 누르기가 그 회차로 불린다', (tester) async {
    final o = occurrence(
      eventContent(title: '회의', start: DateTime(2026, 11, 25, 9)),
    );
    final opened = <Occurrence>[];
    final pressed = <Occurrence>[];
    await pumpScheduleApp(
      tester,
      list([o], onOpen: opened.add, onLongPress: pressed.add),
    );

    await tester.tap(find.text('회의'));
    await tester.longPress(find.text('회의'));
    expect(opened, [o]);
    expect(pressed, [o]);
  });
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/entry_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/entity/ledger.dart';
import 'package:walk/domain/gift/ledger/entity/person_ref.dart';
import 'package:walk/domain/gift/person/entity/person.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';
import 'package:walk/presentation/gift/entry/page/entry_edit_page.dart';
import 'package:walk/presentation/gift/event/page/event_detail_page.dart';
import 'package:walk/presentation/gift/event/page/type_events_page.dart';
import 'package:walk/presentation/gift/person/page/person_compare_page.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/pump_gift.dart';

void main() {
  const wedding = BuiltinEventTypes.wedding;
  const birthday = BuiltinEventTypes.birthday;
  const holiday = BuiltinEventTypes.holiday;

  Future<Ledger> ledgerOf(TestApp app) async => okOf(await app.ledger.get());

  Future<Person> addPerson(
    TestApp app,
    String name, [
    String phone = '',
  ]) async =>
      okOf(await app.people.save(PersonDraft(name: name, phone: phone)));

  Future<void> addEntry(
    TestApp app,
    String name, {
    Direction direction = Direction.given,
    String type = wedding,
    int? amount,
    String item = '',
    required CalendarDate on,
  }) async {
    final person =
        (await ledgerOf(app)).people.where((p) => p.name == name).firstOrNull ??
        await addPerson(app, name);
    okOf(
      await app.ledger.saveEntry(
        EntryDraft(
          person: PersonRef.existing(person),
          direction: direction,
          typeId: type,
          amount: amount,
          item: item,
          event: EventChoice.auto(on),
        ),
      ),
    );
  }

  Future<void> addEvent(TestApp app, String title, CalendarDate date) async =>
      okOf(
        await app.ledger.saveEvent(
          EventDraft(
            typeId: wedding,
            owner: EventOwner.me,
            title: title,
            date: date,
          ),
        ),
      );

  /// 지난해 내 결혼식(받음)과 올해 민수 결혼 · 지연 생일(줌).
  Future<void> seedBasic(TestApp app) async {
    await addEntry(
      app,
      '민수',
      direction: Direction.received,
      amount: 80000,
      on: CalendarDate(2025, 10, 18),
    );
    await addEntry(
      app,
      '영희',
      direction: Direction.received,
      amount: 50000,
      on: CalendarDate(2025, 10, 18),
    );
    await addEntry(app, '민수', amount: 100000, on: CalendarDate(2026, 6, 13));
    await addEntry(
      app,
      '지연',
      type: birthday,
      item: '핸드크림',
      on: CalendarDate(2026, 3, 2),
    );
  }

  double topOf(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  Finder rowOf(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ListTile));

  void expectInRow(String title, List<String> texts) {
    for (final text in texts) {
      expect(
        find.descendant(of: rowOf(title), matching: find.text(text)),
        findsOneWidget,
        reason: '$title: $text',
      );
    }
  }

  group('행사', () {
    testWidgets('열면 행사가 먼저, 새 날짜순 · 연도별', (tester) async {
      await pumpGift(tester, seed: seedBasic);
      final tops = [
        for (final text in ['2026년', '민수 결혼', '지연 생일', '2025년', '내 결혼'])
          topOf(tester, text),
      ];
      expect(tops, [...tops]..sort());
      expectInRow('민수 결혼', ['6월 13일', '나감 100,000원']);
      expectInRow('내 결혼', ['10월 18일', '들어옴 130,000원 · 2명']);
      await tapText(tester, '내 결혼');
      expect(find.byType(EventDetailPage), findsOneWidget);
    });

    testWidgets('맨 위 합계는 모든 기록의 나감 · 들어옴이고 사람 · 유형에는 없다', (tester) async {
      await pumpGift(tester, seed: seedBasic);
      expect(find.text('나간 것 100,000원 · 물건 1개'), findsOneWidget);
      expect(find.text('들어온 것 130,000원'), findsOneWidget);
      for (final segment in ['사람', '유형']) {
        await tapText(tester, segment);
        expect(find.textContaining('나간 것'), findsNothing);
        expect(find.textContaining('들어온 것'), findsNothing);
      }
    });

    testWidgets('나감과 들어옴이 섞인 명절은 둘 다 보인다', (tester) async {
      await pumpGift(
        tester,
        seed: (app) async {
          final on = CalendarDate(2026, 2, 17);
          await addEntry(app, '민수', type: holiday, amount: 30000, on: on);
          await addEntry(
            app,
            '영희',
            direction: Direction.received,
            type: holiday,
            amount: 10000,
            on: on,
          );
        },
      );
      expectInRow('2026년 2월 명절', ['나감 30,000원', '들어옴 10,000원']);
    });

    testWidgets('물건 한 건이면 이름을 보인다', (tester) async {
      await pumpGift(tester, seed: seedBasic);
      expectInRow('지연 생일', ['나감 핸드크림']);
    });

    testWidgets('기록 없는 행사도 보인다', (tester) async {
      await pumpGift(
        tester,
        seed: (app) => addEvent(app, '집들이 잔치', CalendarDate(2026, 5, 1)),
      );
      expectInRow('집들이 잔치', ['5월 1일']);
      expect(find.textContaining('나감'), findsNothing);
      expect(find.text('나간 것 –'), findsOneWidget);
    });
  });

  group('사람', () {
    testWidgets('이름순, 준 것 · 받은 것, 번호 일부로 찾기', (tester) async {
      await pumpGift(
        tester,
        seed: (app) async {
          await addPerson(app, '지연');
          await addPerson(app, '민수', '010-1234-5678');
          await seedBasic(app);
        },
      );
      await tapText(tester, '사람');
      final tops = [
        for (final name in ['민수', '영희', '지연']) topOf(tester, name),
      ];
      expect(tops, [...tops]..sort());
      expectInRow('민수', ['준 것 100,000원', '받은 것 80,000원']);
      expectInRow('영희', ['준 것 –', '받은 것 50,000원']);
      expectInRow('지연', ['준 것 핸드크림', '받은 것 –']);

      await tester.enterText(field('이름 · 번호로 찾기'), '1234');
      await tester.pumpAndSettle();
      expect(rowOf('민수'), findsOneWidget);
      expect(rowOf('영희'), findsNothing);
      await tapText(tester, '민수');
      expect(find.byType(PersonComparePage), findsOneWidget);
      await goBack(tester);
      await tester.enterText(field('이름 · 번호로 찾기'), '없는 사람');
      await tester.pumpAndSettle();
      expect(find.text('맞는 사람이 없어요'), findsOneWidget);
    });

    testWidgets('다른 칸에 갔다 와도 찾던 말이 남는다', (tester) async {
      await pumpGift(tester, seed: seedBasic);
      await tapText(tester, '사람');
      await tester.enterText(field('이름 · 번호로 찾기'), '민수');
      await tester.pumpAndSettle();
      await tapText(tester, '유형');
      await tapText(tester, '사람');
      expect(find.widgetWithText(TextField, '민수'), findsOneWidget);
      expect(rowOf('영희'), findsNothing);
    });
  });

  group('유형', () {
    testWidgets('합계, 누르면 그 유형의 행사만', (tester) async {
      await pumpGift(tester, seed: seedBasic);
      await tapText(tester, '유형');
      expectInRow('결혼', ['나감 100,000원', '들어옴 130,000원']);
      expectInRow('생일', ['나감 핸드크림', '들어옴 –']);
      await tapText(tester, '결혼');

      final page = find.byType(TypeEventsPage);
      expect(
        find.descendant(of: page, matching: find.byType(AppBar)),
        findsOneWidget,
      );
      expect(find.text('민수 결혼'), findsOneWidget);
      expect(find.text('내 결혼'), findsOneWidget);
      expect(find.text('지연 생일'), findsNothing);
      expect(find.textContaining('나간 것'), findsNothing);
    });

    testWidgets('행사가 있는 유형만 보이고, 하나도 없으면 안내', (tester) async {
      await pumpGift(tester, seed: seedBasic);
      await tapText(tester, '유형');
      expect(find.text('장례'), findsNothing);
    });

    testWidgets('빈 안내', (tester) async {
      await pumpGift(tester);
      await tapText(tester, '유형');
      expect(find.text('기록을 적으면 유형별로 모아 보여요'), findsOneWidget);
      expect(find.byType(AppListTile), findsNothing);
    });

    Future<void> openManage(WidgetTester tester) async {
      await tapText(tester, '유형');
      await tester.tap(find.byTooltip('유형 관리'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
    }

    Finder button(String type, String tooltip) =>
        find.descendant(of: rowOf(type), matching: find.byTooltip(tooltip));

    Future<void> press(WidgetTester tester, String type, String tooltip) async {
      await tester.ensureVisible(find.text(type));
      await tester.tap(button(type, tooltip));
      await tester.pumpAndSettle();
    }

    testWidgets('설정 버튼 시트에서 더하고 · 이름을 바꾸고 · 지운다', (tester) async {
      final app = await pumpGift(tester);
      await openManage(tester);
      expect(button('결혼', '이름 바꾸기'), findsNothing);

      await tapText(tester, '새 유형');
      await tester.enterText(field('유형 이름'), '집들이');
      await tapText(tester, '만들기');
      expect(rowOf('집들이'), findsOneWidget);

      await press(tester, '집들이', '이름 바꾸기');
      await tester.enterText(field('유형 이름'), '생일');
      await tapText(tester, '저장');
      expect(find.text('이미 있는 유형이에요'), findsOneWidget);
      await tester.enterText(field('유형 이름'), '병문안');
      await tapText(tester, '저장');
      expect(rowOf('병문안'), findsOneWidget);

      for (final type in ['병문안', '장례']) {
        await press(tester, type, '지우기');
        expect(find.text('$type 유형을 지울까요?'), findsOneWidget);
        await tapText(tester, '지우기');
        expect(find.text(type), findsNothing);
      }
      expect((await ledgerOf(app)).types.map((t) => t.name), [
        '결혼',
        '생일',
        '돌잔치',
        '명절',
        '기타',
      ]);
    });

    testWidgets('행사가 있는 유형은 까닭을 보이고 지우기를 끈다', (tester) async {
      await pumpGift(tester, seed: seedBasic);
      await openManage(tester);
      final sheet = find.byType(BottomSheet);
      final row = find.descendant(of: sheet, matching: rowOf('결혼'));
      expect(
        find.descendant(
          of: row,
          matching: find.text('행사 2개에서 쓰는 중'),
        ),
        findsOneWidget,
      );
      expect(find.text('행사가 있는 유형은 지울 수 없어요'), findsOneWidget);
      final delete = tester.widget<IconButton>(
        find.descendant(of: row, matching: find.byType(IconButton)),
      );
      expect(delete.onPressed, isNull);
    });
  });

  testWidgets('비었으면 "주고받은 것을 적어 보세요"와 [기록 적기]', (tester) async {
    await pumpGift(tester);
    expect(find.text('주고받은 것을 적어 보세요'), findsOneWidget);
    await tapText(tester, '사람');
    expect(find.text('주고받은 것을 적어 보세요'), findsOneWidget);
    await tapText(tester, '행사');
    await tapText(tester, '기록 적기');
    expect(find.byType(EntryEditPage), findsOneWidget);
  });

  testWidgets('민수를 민석으로 고치면 자동 행사는 "민석 결혼", 이름을 붙인 행사는 그대로', (tester) async {
    late Person minsu;
    final app = await pumpGift(
      tester,
      seed: (app) async {
        minsu = await addPerson(app, '민수');
        okOf(
          await app.ledger.saveEvent(
            EventDraft(
              typeId: birthday,
              owner: EventOwner.person,
              ownerPerson: PersonRef.existing(minsu),
              title: '민수 서른 잔치',
              date: CalendarDate(2026, 1, 1),
            ),
          ),
        );
        await addEntry(app, '민수', amount: 1, on: CalendarDate(2026, 6, 13));
      },
    );
    expect(find.text('민수 결혼'), findsOneWidget);
    okOf(await app.people.save(PersonDraft(id: minsu.id, name: '민석')));
    await tester.pumpAndSettle();
    expect(find.text('민석 결혼'), findsOneWidget);
    expect(find.text('민수 결혼'), findsNothing);
    expect(find.text('민수 서른 잔치'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      '30자 이름 · 999,999,999,999원 · 360dp · 1.3배 · $locale 에서 넘치지 않는다',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final l10n = lookupAppLocalizations(locale);
        final long = '긴이름' * 10;
        await pumpGift(
          tester,
          size: const Size(360, 640),
          locale: locale,
          seed: (app) async {
            okOf(await app.ledger.addType('가' * 12, shownNames: []));
            for (final direction in Direction.values) {
              await addEntry(
                app,
                long,
                direction: direction,
                type: holiday,
                amount: 999999999999,
                on: CalendarDate(2026, 6, 13),
              );
              await addEntry(
                app,
                long,
                direction: direction,
                amount: 999999999999,
                on: CalendarDate(2026, 6, 13),
              );
            }
            await addEntry(
              app,
              long,
              type: birthday,
              item: '아주 긴 물건 ' * 20,
              on: CalendarDate(2026, 1, 1),
            );
          },
        );
        expect(tester.takeException(), isNull);
        for (final segment in [
          l10n.walkGiveSegmentPeople,
          l10n.walkGiveSegmentTypes,
        ]) {
          await tapText(tester, segment);
          expect(tester.takeException(), isNull);
        }
        await tester.tap(find.byTooltip(l10n.walkGiveTypeManage));
        await tester.pumpAndSettle();
        expect(find.text('가' * 12), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(l10n.walkGiveTypeWedding));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.walkGiveTypeWedding));
        await tester.pumpAndSettle();
        expect(find.byType(TypeEventsPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('이름은 한 줄로 줄인다', (tester) async {
    final long = '긴이름' * 10;
    await pumpGift(
      tester,
      size: const Size(360, 640),
      seed: (app) =>
          addEntry(app, long, amount: 1, on: CalendarDate(2026, 6, 13)),
    );
    final title = tester.widget<Text>(find.text('$long 결혼'));
    expect((title.maxLines, title.overflow), (1, TextOverflow.ellipsis));
    expect(find.byType(AppListTile), findsOneWidget);
  });
}

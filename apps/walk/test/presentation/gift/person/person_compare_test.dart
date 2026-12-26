import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/entity/person_ref.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';
import 'package:walk/domain/gift/ledger/policy/comparison.dart';
import 'package:walk/presentation/gift/entry/page/entry_edit_page.dart';
import 'package:walk/presentation/gift/person/page/person_compare_page.dart';
import 'package:walk/presentation/gift/person/page/person_edit_page.dart';
import 'package:walk/presentation/gift/person/widget/comparison_table.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/ledger_seed.dart';
import '../../../support/pump_gift.dart';

void main() {
  const birthday = BuiltinEventTypes.birthday;
  const received = Direction.received;

  Future<TestApp> openCompare(
    WidgetTester tester, {
    Future<void> Function(TestApp app)? seed,
    String name = '민수',
    Locale locale = const Locale('ko'),
    Size size = const Size(400, 860),
  }) {
    late String id;
    return pumpGift(
      tester,
      locale: locale,
      size: size,
      seed: (app) async {
        await seed?.call(app);
        id = (await app.personNamed(name)).id;
      },
      open: (context) => PersonComparePage.open(context, id),
    );
  }

  /// 결혼은 10만을 주고 8만을 받았다. 생일은 두 해, 돌잔치는 받기만 했다.
  Future<void> seedMinsu(TestApp app) async {
    await app.addEntry('민수', amount: 100000, on: CalendarDate(2026, 6, 13));
    await app.addEntry(
      '민수',
      direction: received,
      amount: 80000,
      on: CalendarDate(2025, 10, 18),
    );
    await app.addEntry('민수', type: birthday, item: '핸드크림');
    await app.addEntry(
      '민수',
      type: birthday,
      amount: 50000,
      on: CalendarDate(2025, 3, 2),
    );
    await app.addEntry(
      '민수',
      direction: received,
      type: BuiltinEventTypes.firstBirthday,
      item: '금반지',
    );
    await app.addEntry('지연', amount: 70000);
  }

  Offset at(WidgetTester tester, String text) =>
      tester.getCenter(find.text(text));

  /// [text] 와 같은 줄의 "–".
  Offset dashBeside(WidgetTester tester, String text) => [
    for (final e in find.text('–').evaluate())
      tester.getCenter(find.byElementPredicate((x) => x == e)),
  ].singleWhere((o) => (o.dy - at(tester, text).dy).abs() < 1);

  testWidgets('결혼은 한 줄에 왼쪽 100,000원, 오른쪽 80,000원', (tester) async {
    await openCompare(tester, seed: seedMinsu);
    expect(find.text('민수'), findsOneWidget);
    final given = at(tester, '100,000원');
    final got = at(tester, '80,000원');
    expect(given.dy, got.dy);
    expect(given.dx, lessThan(got.dx));
    expect(at(tester, '결혼').dy, given.dy);
    expect(at(tester, '내가 준 것').dx, lessThan(at(tester, '내가 받은 것').dx));
    expect(find.text('70,000원'), findsNothing);
  });

  testWidgets('생일은 2026 · 2025 두 줄이고 한쪽이 없으면 "–"', (tester) async {
    await openCompare(tester, seed: seedMinsu);
    expect(find.text('생일'), findsOneWidget);
    expect(at(tester, '2026').dy, lessThan(at(tester, '2025').dy));
    expect(
      (at(tester, '2025').dy - at(tester, '50,000원').dy).abs(),
      lessThan(1),
    );
    expect(
      dashBeside(tester, '50,000원').dx,
      greaterThan(at(tester, '50,000원').dx),
    );
    expect(dashBeside(tester, '금반지').dx, lessThan(at(tester, '금반지').dx));
  });

  testWidgets('한쪽에 여러 건이면 쌓고, 물건과 금액을 둘 다 보인다', (tester) async {
    await openCompare(
      tester,
      seed: (app) async {
        await app.addEntry('민수', amount: 50000, item: '화환');
        await app.addEntry('민수', amount: 30000);
      },
    );
    expect(find.text('결혼'), findsOneWidget);
    expect(find.text('화환'), findsOneWidget);
    expect(at(tester, '50,000원').dx, closeTo(at(tester, '30,000원').dx, 1));
    expect(at(tester, '50,000원').dy, isNot(at(tester, '30,000원').dy));
  });

  testWidgets('차액을 보이지 않는다', (tester) async {
    await openCompare(tester, seed: seedMinsu);
    expect(find.textContaining('20,000원'), findsNothing);
    expect(find.textContaining('차이'), findsNothing);
  });

  testWidgets('칸을 누르면 고치기', (tester) async {
    await openCompare(tester, seed: seedMinsu);
    await tapText(tester, '80,000원');
    expect(find.byType(EntryEditPage), findsOneWidget);
    expect(find.widgetWithText(TextField, '80,000'), findsOneWidget);
  });

  testWidgets('＋ 는 민수가 골라진 기록 적기', (tester) async {
    await openCompare(tester, seed: seedMinsu);
    await tapText(tester, '기록 적기');
    final page = find.byType(EntryEditPage);
    expect(
      find.descendant(of: page, matching: find.text('민수')),
      findsOneWidget,
    );
  });

  testWidgets('⋮ 고치기에서 이름을 바꾸면 여기에도 보인다', (tester) async {
    await openCompare(tester, seed: seedMinsu);
    await tapMenu(tester, '고치기');
    expect(find.byType(PersonEditPage), findsOneWidget);
    await tester.enterText(field('이름'), '민석');
    await tapText(tester, '저장');
    expect(find.text('민석'), findsOneWidget);
  });

  testWidgets('사람 지우기는 기록 수를 알리고, 지우면 앞 화면으로 돌아간다', (tester) async {
    final app = await openCompare(
      tester,
      seed: (app) async {
        await seedMinsu(app);
        final event = (await app.readLedger()).events.firstWhere(
          (e) => e.occurredOn == CalendarDate(2026, 6, 13),
        );
        await app.addEntry(
          '지연',
          amount: 1,
          event: EventChoice.existing(event.id),
        );
      },
    );
    await tapMenu(tester, '지우기');
    expect(find.text('민수 님을 지울까요?'), findsOneWidget);
    // 남는 민수 결혼을 뺀, 민수뿐이던 행사 넷이 함께 지워진다.
    expect(find.text('행사 4개와 주고받은 기록 5개도 함께 지워져요. 되돌릴 수 없어요.'), findsOneWidget);
    final before = (await app.readLedger()).events.length;
    await tapText(tester, '지우기');
    expect(find.byType(PersonComparePage), findsNothing);
    final ledger = await app.readLedger();
    expect(ledger.people.single.name, '지연');
    expect(before - ledger.events.length, 4);
    // 다른 사람의 기록이 있는 행사는 지금 보이던 이름으로 남는다.
    expect(ledger.events.map((e) => e.title), contains('민수 결혼'));
  });

  testWidgets('함께 지워지는 행사가 없으면 기록 수만 알린다', (tester) async {
    await openCompare(
      tester,
      seed: (app) async {
        final e = await app.addEntry('지연', amount: 1);
        await app.addEntry(
          '민수',
          amount: 1,
          event: EventChoice.existing(e.eventId),
        );
      },
    );
    await tapMenu(tester, '지우기');
    expect(find.text('주고받은 기록 1개도 함께 지워져요. 되돌릴 수 없어요.'), findsOneWidget);
  });

  testWidgets('기록 없이 행사만 있으면 행사 수를, 둘 다 없으면 되돌릴 수 없다고만', (tester) async {
    final app = await openCompare(
      tester,
      seed: (app) async {
        final person = await app.personNamed('민수');
        okOf(
          await app.ledger.saveEvent(
            EventDraft(
              typeId: BuiltinEventTypes.wedding,
              owner: EventOwner.person,
              ownerPerson: PersonRef.existing(person),
              title: '민수 장가가는 날',
              date: CalendarDate(2026, 6, 13),
            ),
          ),
        );
      },
    );
    await tapMenu(tester, '지우기');
    expect(find.text('행사 1개도 함께 지워져요. 되돌릴 수 없어요.'), findsOneWidget);
    await tapText(tester, '취소');

    okOf(
      await app.ledger.deleteEvent((await app.readLedger()).events.single.id),
    );
    await tester.pumpAndSettle();
    await tapMenu(tester, '지우기');
    expect(find.text('되돌릴 수 없어요.'), findsOneWidget);
  });

  testWidgets('남는 장례는 그 집의 이름으로 굳힌다', (tester) async {
    final app = await openCompare(
      tester,
      seed: (app) async {
        final e = await app.addEntry(
          '민수',
          type: BuiltinEventTypes.funeral,
          amount: 1,
        );
        await app.addEntry(
          '지연',
          type: BuiltinEventTypes.funeral,
          amount: 1,
          event: EventChoice.existing(e.eventId),
        );
      },
    );
    await tapMenu(tester, '지우기');
    await tapText(tester, '지우기');
    expect((await app.readLedger()).events.single.title, '민수네 장례');
  });

  testWidgets('지운 사람의 행사 이름은 지금 화면 언어로 굳힌다', (tester) async {
    final app = await openCompare(
      tester,
      locale: const Locale('en'),
      seed: (app) async {
        final e = await app.addEntry('민수', amount: 1);
        await app.addEntry(
          '지연',
          amount: 1,
          event: EventChoice.existing(e.eventId),
        );
      },
    );
    await tapMenu(tester, 'Delete');
    await tapText(tester, 'Delete');
    expect((await app.readLedger()).events.single.title, '민수’s wedding');
  });

  testWidgets('보고 있는 사람이 지워지면 안내를 보인다', (tester) async {
    final app = await openCompare(tester, seed: seedMinsu);
    final person = await app.personNamed('민수');
    okOf(await app.ledger.deletePerson(person.id, titleOf: (_) => 'x'));
    await tester.pumpAndSettle();
    expect(find.text('지워진 사람이에요'), findsOneWidget);
    expect(find.text('기록 적기'), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsNothing);
  });

  testWidgets('기록이 없는 사람은 빈 안내', (tester) async {
    await openCompare(tester);
    expect(find.text('아직 주고받은 것이 없어요'), findsOneWidget);
  });

  testWidgets('360dp 라도 글자가 보통이면 유형은 칸 옆에 둔다', (tester) async {
    await openCompare(tester, seed: seedMinsu, size: const Size(360, 640));
    expect(at(tester, '결혼').dy, at(tester, '100,000원').dy);
  });

  testWidgets('360dp 보다 좁으면 유형이 두 칸 위로 올라간다', (tester) async {
    await openCompare(tester, seed: seedMinsu, size: const Size(340, 640));
    expect(
      tester.getBottomLeft(find.text('결혼')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.text('100,000원')).dy),
    );
  });

  testWidgets('안드로이드의 1.3배(1.29999995)에서도 유형이 위로 올라간다', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final stamp = DateTime(2026);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.29999995)),
          child: child!,
        ),
        home: Scaffold(
          body: ComparisonTable(
            rows: [
              ComparisonRow(
                type: const EventType(
                  id: BuiltinEventTypes.wedding,
                  name: '결혼',
                  sortOrder: 0,
                ),
                given: [
                  GiftEntry(
                    id: 'g',
                    eventId: 'e',
                    personId: 'm',
                    direction: Direction.given,
                    amount: 100000,
                    createdAt: stamp,
                    updatedAt: stamp,
                  ),
                ],
                received: const [],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.text('결혼')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.text('100,000원')).dy),
    );
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('1.3배 · 360dp · $locale 에서 유형이 위로 올라가고 12자리도 넘치지 않는다', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final l10n = lookupAppLocalizations(locale);
      final long = '긴이름' * 10;
      await openCompare(
        tester,
        name: long,
        locale: locale,
        size: const Size(360, 640),
        seed: (app) async {
          final type = okOf(await app.ledger.addType('가' * 12, shownNames: []));
          for (final typeId in [BuiltinEventTypes.wedding, birthday, type.id]) {
            for (final direction in Direction.values) {
              await app.addEntry(
                long,
                direction: direction,
                type: typeId,
                amount: 999999999999,
                item: '아주긴물건' * 20,
              );
            }
          }
        },
      );
      expect(tester.takeException(), isNull);
      final amounts = find.descendant(
        of: find.byType(ComparisonTable),
        matching: find.textContaining('999,999,999,999'),
      );
      final type = find.text(l10n.walkGiveTypeWedding);
      expect(
        tester.getBottomLeft(type).dy,
        lessThanOrEqualTo(tester.getTopLeft(amounts.first).dy),
      );
      // 금액은 두 줄로 갈라지지 않고 제 칸 안에 있다.
      final left = tester.getRect(amounts.at(0));
      final right = tester.getRect(amounts.at(1));
      expect(left.right, lessThanOrEqualTo(right.left));
      expect(right.right, lessThanOrEqualTo(360));
      await tester.scrollUntilVisible(find.text('가' * 12), 200);
      expect(tester.takeException(), isNull);
      await tapMenu(tester, l10n.walkGiftDelete);
      expect(tester.takeException(), isNull);
      // 이름이 길면 제목도 본문과 함께 민다. 버튼은 늘 화면 안에 있다.
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
      expect(
        tester.getRect(find.text(l10n.commonCancel)).bottom,
        lessThan(640),
      );
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';
import 'package:walk/presentation/gift/entry/page/entry_edit_page.dart';
import 'package:walk/presentation/gift/event/page/event_detail_page.dart';
import 'package:walk/presentation/gift/event/page/event_edit_page.dart';
import 'package:walk/presentation/gift/person/page/person_compare_page.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/ledger_seed.dart';
import '../../../support/pump_gift.dart';

void main() {
  const birthday = BuiltinEventTypes.birthday;
  const holiday = BuiltinEventTypes.holiday;
  const received = Direction.received;

  /// [seed] 가 돌려준 행사의 상세를 연다.
  Future<TestApp> openDetail(
    WidgetTester tester,
    Future<String> Function(TestApp app) seed, {
    Locale locale = const Locale('ko'),
    Size size = const Size(400, 860),
  }) {
    late String id;
    return pumpGift(
      tester,
      locale: locale,
      size: size,
      seed: (app) async => id = await seed(app),
      open: (context) => EventDetailPage.open(context, id),
    );
  }

  /// 민수 결혼에 10만을 주고 내 결혼에서 민수 8만 · 지연 커피 머신을 받았다. 내 결혼을 돌려준다.
  Future<String> seedMyWedding(TestApp app) async {
    await app.addEntry('민수', amount: 100000, on: CalendarDate(2026, 6, 13));
    final on = CalendarDate(2025, 10, 18);
    await app.addEntry('지연', direction: received, item: '커피 머신', on: on);
    return (await app.addEntry(
      '민수',
      direction: received,
      amount: 80000,
      on: on,
    )).eventId;
  }

  Future<GiftEvent> eventOf(TestApp app) async =>
      (await app.readLedger()).events.single;

  Finder rowOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(ListTile));

  void expectInRow(String name, String text) => expect(
    find.descendant(of: rowOf(name), matching: find.text(text)),
    findsOneWidget,
    reason: '$name: $text',
  );

  Future<void> pickDate(WidgetTester tester, String date) async {
    await tester.tap(find.byIcon(Icons.event_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(TextField),
      ),
      date,
    );
    await tapText(tester, '확인');
  }

  final form = find.byType(EventEditPage);

  String titleIn(WidgetTester tester) =>
      tester.widget<TextField>(field('행사 이름')).controller!.text;

  bool isSelected(WidgetTester tester, String chip) =>
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, chip)).selected;

  group('상세', () {
    testWidgets('유형 · 날짜 · 합계와, 사람마다 반대쪽 기록이 보인다', (tester) async {
      await openDetail(tester, seedMyWedding);
      expect(find.text('내 결혼'), findsOneWidget);
      expect(find.text('결혼 · 2025. 10. 18.'), findsOneWidget);
      expect(find.text('들어온 것 80,000원 · 물건 1개 · 2명'), findsOneWidget);
      expect(find.textContaining('나간 것'), findsNothing);
      expectInRow('민수', '80,000원');
      expectInRow('민수', '내가 준 것(결혼) 100,000원');
      expectInRow('지연', '커피 머신');
      expectInRow('지연', '내가 준 것(결혼) –');
      // 길이가 달라도 기록은 오른쪽 끝에 맞춘다.
      expect(
        tester.getTopRight(find.text('80,000원')).dx,
        closeTo(tester.getTopRight(find.text('커피 머신')).dx, 1),
      );
      final entry = tester.getBottomLeft(find.text('80,000원'));
      expect(
        tester.getTopLeft(find.text('내가 준 것(결혼) 100,000원')).dy,
        greaterThanOrEqualTo(entry.dy),
      );
    });

    testWidgets('생일은 연도를 붙인다', (tester) async {
      await openDetail(tester, (app) async {
        await app.addEntry(
          '민수',
          direction: received,
          type: birthday,
          item: '스타벅스 쿠폰',
          on: CalendarDate(2025, 3, 2),
        );
        return (await app.addEntry(
          '민수',
          type: birthday,
          item: '핸드크림',
          amount: 50000,
        )).eventId;
      });
      // 물건과 금액을 둘 다 적었으면 둘 다 보인다.
      expectInRow('민수', '핸드크림');
      expectInRow('민수', '50,000원');
      expectInRow('민수', '내가 받은 것(생일) 2025 스타벅스 쿠폰');
    });

    testWidgets('세 건이면 두 건과 "외 1건"', (tester) async {
      await openDetail(tester, (app) async {
        for (final year in [2023, 2024, 2025]) {
          await app.addEntry(
            '민수',
            direction: received,
            type: birthday,
            item: '선물$year',
            on: CalendarDate(year, 3, 2),
          );
        }
        return (await app.addEntry('민수', type: birthday, amount: 1)).eventId;
      });
      expectInRow('민수', '내가 받은 것(생일) 2025 선물2025\n2024 선물2024\n외 1건');
    });

    testWidgets('긴 물건 이름은 줄이고 금액과 "외 1건"은 그대로 보인다', (tester) async {
      await openDetail(tester, (app) async {
        for (final year in [2023, 2024, 2025]) {
          await app.addEntry(
            '민수',
            direction: received,
            type: birthday,
            item: '가' * 200,
            amount: year,
            on: CalendarDate(year, 3, 2),
          );
        }
        return (await app.addEntry('민수', type: birthday, amount: 1)).eventId;
      });
      final short = '${'가' * 20}…';
      expectInRow(
        '민수',
        '내가 받은 것(생일) 2025 $short · 2,025원\n2024 $short · 2,024원\n외 1건',
      );
    });

    testWidgets('명절은 연도를 붙이고, 주고받은 것이 섞이면 나눠 보인다', (tester) async {
      await openDetail(tester, (app) async {
        final on = CalendarDate(2026, 2, 17);
        await app.addEntry('민수', type: holiday, item: '떡', on: on);
        return (await app.addEntry(
          '민수',
          direction: received,
          type: holiday,
          item: '과일',
          on: on,
        )).eventId;
      });
      expect(find.text('내가 준 것'), findsOneWidget);
      expect(find.text('내가 받은 것'), findsOneWidget);
      expect(find.text('내가 받은 것(명절) 2026 과일'), findsOneWidget);
      expect(find.text('내가 준 것(명절) 2026 떡'), findsOneWidget);
    });

    testWidgets('사람을 누르면 비교, 기록을 누르면 고치기', (tester) async {
      await openDetail(tester, seedMyWedding);
      await tapText(tester, '민수');
      expect(find.byType(PersonComparePage), findsOneWidget);
      await goBack(tester);
      await tapText(tester, '80,000원');
      expect(find.byType(EntryEditPage), findsOneWidget);
      expect(find.widgetWithText(TextField, '80,000'), findsOneWidget);
    });

    testWidgets('[사람 추가]는 내 행사면 받았어요로 연다', (tester) async {
      await openDetail(tester, seedMyWedding);
      await tapText(tester, '사람 추가');
      expect(isSelected(tester, '받았어요'), isTrue);
      expect(find.text('저장하고 계속 추가'), findsOneWidget);
    });

    testWidgets('[사람 추가]는 남의 행사면 줬어요로 연다', (tester) async {
      await openDetail(
        tester,
        (app) async => (await app.addEntry('민수', amount: 1)).eventId,
      );
      await tapText(tester, '사람 추가');
      expect(isSelected(tester, '줬어요'), isTrue);
    });

    testWidgets('행사 지우기는 "기록 3개도 함께 지워져요"를 확인한다', (tester) async {
      final app = await openDetail(tester, (app) async {
        await app.addEntry('영희', direction: received, amount: 1);
        await app.addEntry('지연', direction: received, amount: 1);
        return (await app.addEntry(
          '민수',
          direction: received,
          amount: 1,
        )).eventId;
      });
      await tapMenu(tester, '지우기');
      expect(find.textContaining('기록 3개도 함께 지워져요'), findsOneWidget);
      await tapText(tester, '취소');
      expect((await app.readLedger()).entries, hasLength(3));
      await tapMenu(tester, '지우기');
      await tapText(tester, '지우기');
      expect(find.byType(EventDetailPage), findsNothing);
      final ledger = await app.readLedger();
      expect((ledger.events.length, ledger.entries.length), (0, 0));
    });

    testWidgets('보고 있는 행사가 지워지면 안내를 보인다', (tester) async {
      late String id;
      final app = await openDetail(
        tester,
        (app) async => id = await seedMyWedding(app),
      );
      okOf(await app.ledger.deleteEvent(id));
      await tester.pumpAndSettle();
      expect(find.text('지워진 행사예요'), findsOneWidget);
      expect(find.text('사람 추가'), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });
  });

  group('만들기', () {
    Future<TestApp> openNew(WidgetTester tester) =>
        pumpGift(tester, open: EventEditPage.open);

    testWidgets('이름이 "내 결혼"으로 채워지고, 비우면 저장되지 않는다', (tester) async {
      final app = await openNew(tester);
      expect(titleIn(tester), '내 결혼');
      await tester.enterText(field('행사 이름'), ' ');
      await tapText(tester, '저장');
      expect(find.text('행사 이름을 1~50자로 적어 주세요'), findsOneWidget);
      expect((await app.readLedger()).events, isEmpty);

      await tester.enterText(field('행사 이름'), '우리 결혼식');
      await tapText(tester, '저장');
      expect(form, findsNothing);
      final event = await eventOf(app);
      expect((event.title, event.owner), ('우리 결혼식', EventOwner.me));
      expect(event.occurredOn, CalendarDate(2026, 12, 25));
    });

    testWidgets('손대지 않은 이름은 유형 · 주인 · 날짜를 따라가고, 고친 이름은 그대로다', (tester) async {
      final app = await openNew(tester);
      await tapText(tester, '생일');
      expect(titleIn(tester), '내 생일');
      await tapText(tester, '명절');
      expect(find.text('누구의 행사'), findsNothing);
      await pickDate(tester, '2026. 2. 17.');
      expect(titleIn(tester), '2026년 2월 명절');

      // 명절에는 주인이 없으므로 다른 유형으로 바꾸면 다시 묻는다.
      await tapText(tester, '돌잔치');
      expect(titleIn(tester), '돌잔치');
      await tapText(tester, '저장');
      expect(find.text('누구의 행사인지 골라 주세요'), findsOneWidget);
      expect((await app.readLedger()).events, isEmpty);

      await tapText(tester, '다른 사람 행사');
      expect(find.text('누구의 행사인가요?'), findsOneWidget);
      await tester.enterText(field('이름 · 번호로 찾기'), '민수');
      await tester.pumpAndSettle();
      await tapText(tester, "'민수' 새로 추가");
      expect(titleIn(tester), '민수네 돌잔치');
      await tapText(tester, '장례');
      expect(titleIn(tester), '민수네 장례');
      await tester.enterText(field('행사 이름'), '민수 잔치');
      await tapText(tester, '결혼');
      expect(titleIn(tester), '민수 잔치');
      await tapText(tester, '저장');
      final ledger = await app.readLedger();
      expect(ledger.ownerOf(ledger.events.single)?.name, '민수');
      expect(ledger.events.single.typeId, BuiltinEventTypes.wedding);
    });

    testWidgets('저장을 두 번 눌러도 행사는 하나다', (tester) async {
      final app = await openNew(tester);
      await tester.tap(find.text('저장'));
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();
      expect((await app.readLedger()).events, hasLength(1));
      expect(form, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('새 유형을 만들면 바로 골라지고, 겹치면 까닭을 보인다', (tester) async {
      final app = await openNew(tester);
      await tapText(tester, '새 유형');
      await tester.enterText(field('유형 이름'), '생일');
      await tapText(tester, '만들기');
      expect(field('유형 이름'), findsOneWidget);
      await tester.enterText(field('유형 이름'), '환갑');
      await tapText(tester, '만들기');
      expect(field('유형 이름'), findsNothing);
      expect(isSelected(tester, '환갑'), isTrue);
      expect(titleIn(tester), '내 환갑');
      await tapText(tester, '저장');
      final ledger = await app.readLedger();
      expect(ledger.typeOf(ledger.events.single).name, '환갑');
    });

    testWidgets('이름은 50자까지 적힌다', (tester) async {
      await openNew(tester);
      await tester.enterText(field('행사 이름'), '가' * 60);
      expect(titleIn(tester), '가' * 50);
    });

    testWidgets('고친 채 닫으면 버리기를 확인하고, 그대로면 바로 닫힌다', (tester) async {
      await openNew(tester);
      await tapText(tester, '생일');
      await goBack(tester);
      expect(find.text('적던 것을 버릴까요?'), findsOneWidget);
      await tapText(tester, '취소');
      await tapText(tester, '결혼');
      await goBack(tester);
      expect(form, findsNothing);
    });

    testWidgets('다른 사람을 골랐다가 내 행사로 돌아오면 바로 닫힌다', (tester) async {
      await openNew(tester);
      await tapText(tester, '다른 사람 행사');
      await tester.enterText(field('이름 · 번호로 찾기'), '민수');
      await tester.pumpAndSettle();
      await tapText(tester, "'민수' 새로 추가");
      await tapText(tester, '내 행사');
      await goBack(tester);
      expect(form, findsNothing);
    });
  });

  group('고치기', () {
    testWidgets('날짜 · 유형 · 이름 · 주인을 바꾸면 상세에 보인다', (tester) async {
      final app = await openDetail(tester, seedMyWedding);
      await tapMenu(tester, '고치기');
      expect(titleIn(tester), '');
      expect(find.textContaining('내 결혼'), findsWidgets);
      await pickDate(tester, '2025. 5. 1.');
      await tapText(tester, '생일');
      await tapText(tester, '다른 사람 행사');
      await tapText(tester, '지연');
      await tapText(tester, '저장');
      expect(form, findsNothing);
      expect(find.text('지연 생일'), findsOneWidget);
      expect(find.text('생일 · 2025. 5. 1.'), findsOneWidget);

      await tapMenu(tester, '고치기');
      await tester.enterText(field('행사 이름'), '지연 서른');
      await tapText(tester, '저장');
      expect(find.text('지연 서른'), findsOneWidget);
      expect((await app.readLedger()).entries, hasLength(3));
    });

    testWidgets('명절을 다른 유형으로 바꾸면 주인을 골라야 저장된다', (tester) async {
      final app = await openDetail(
        tester,
        (app) async =>
            (await app.addEntry('민수', type: holiday, amount: 1)).eventId,
      );
      await tapMenu(tester, '고치기');
      expect(find.text('내 행사'), findsNothing);
      await tapText(tester, '생일');
      expect(isSelected(tester, '내 행사'), isFalse);
      await tapText(tester, '저장');
      expect(find.text('누구의 행사인지 골라 주세요'), findsOneWidget);
      expect(form, findsOneWidget);
      await tapText(tester, '내 행사');
      await tapText(tester, '저장');
      final event = await eventOf(app);
      expect((event.typeId, event.owner), (birthday, EventOwner.me));
    });

    testWidgets('주인을 지운 행사는 유형을 두면 저장되고, 바꾸면 주인을 묻는다', (tester) async {
      final app = await openDetail(tester, (app) async {
        final id = (await app.addEntry('민수', amount: 1)).eventId;
        await app.addEntry('지연', amount: 1, event: EventChoice.existing(id));
        final owner = await app.personNamed('민수');
        okOf(await app.ledger.deletePerson(owner.id, titleOf: (_) => '민수 결혼'));
        return id;
      });
      await tapMenu(tester, '고치기');
      await tester.enterText(field('행사 이름'), '민수네 결혼');
      await tapText(tester, '저장');
      expect(form, findsNothing);
      expect(find.text('민수네 결혼'), findsOneWidget);
      expect((await eventOf(app)).ownerPersonId, isNull);

      await tapMenu(tester, '고치기');
      await tapText(tester, '장례');
      await tapText(tester, '저장');
      expect(find.text('누구의 행사인지 골라 주세요'), findsOneWidget);
    });

    testWidgets('지워진 행사면 폼 대신 까닭을 보인다', (tester) async {
      await pumpGift(
        tester,
        open: (context) => EventEditPage.open(context, eventId: 'gone'),
      );
      expect(find.text('저장'), findsNothing);
      expect(find.byType(BackButton), findsOneWidget);
    });
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('360×640 · 1.3배 · $locale 에서 넘치지 않는다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final l10n = lookupAppLocalizations(locale);
      final long = '긴이름' * 10;
      await openDetail(tester, locale: locale, size: const Size(360, 640), (
        app,
      ) async {
        for (final direction in Direction.values) {
          await app.addEntry(
            long,
            direction: direction,
            type: holiday,
            amount: 999999999999,
            item: '아주 긴 물건 ' * 20,
          );
        }
        return (await app.readLedger()).events.single.id;
      });
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tapMenu(tester, l10n.walkGiftDelete);
      expect(tester.takeException(), isNull);
      await tapText(tester, l10n.commonCancel);
      await tapMenu(tester, l10n.walkGiftEdit);
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text(l10n.commonSave)).bottom, lessThan(640));
      await tapText(tester, l10n.walkGiveTypeWedding);
      await tapText(tester, l10n.walkGiveOwnerPerson);
      await tapText(tester, long);
      expect(find.text(long), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

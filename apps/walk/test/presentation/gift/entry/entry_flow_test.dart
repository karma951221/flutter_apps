import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/entry_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/entity/ledger.dart';
import 'package:walk/domain/gift/ledger/entity/person_ref.dart';
import 'package:walk/domain/gift/person/entity/device_contact.dart';
import 'package:walk/domain/gift/person/entity/person.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';
import 'package:walk/presentation/gift/entry/page/entry_edit_page.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/pump_gift.dart';

void main() {
  const wedding = BuiltinEventTypes.wedding;
  final today = CalendarDate(2026, 12, 25);

  Future<Ledger> ledgerOf(TestApp app) async => okOf(await app.ledger.get());

  Future<Person> addPerson(
    TestApp app,
    String name, [
    String phone = '',
  ]) async =>
      okOf(await app.people.save(PersonDraft(name: name, phone: phone)));

  Future<void> seedPeople(TestApp app) async {
    for (final name in ['민수', '영희', '지연']) {
      await addPerson(app, name);
    }
  }

  Future<Person> personNamed(TestApp app, String name) async =>
      (await ledgerOf(app)).people.firstWhere((p) => p.name == name);

  Future<GiftEntry> addEntry(
    TestApp app,
    String name, {
    Direction direction = Direction.given,
    String type = wedding,
    int? amount,
    String item = '',
    EventChoice? event,
    CalendarDate? on,
  }) async => okOf(
    await app.ledger.saveEntry(
      EntryDraft(
        person: PersonRef.existing(await personNamed(app, name)),
        direction: direction,
        typeId: type,
        amount: amount,
        item: item,
        event: event ?? EventChoice.auto(on ?? today),
      ),
    ),
  );

  Future<TestApp> openNew(
    WidgetTester tester, {
    Future<void> Function(TestApp app)? seed,
  }) => pumpGift(
    tester,
    seed: (app) async {
      await seedPeople(app);
      await seed?.call(app);
    },
    open: EntryEditPage.open,
  );

  Future<TestApp> openEntry(
    WidgetTester tester,
    Future<GiftEntry> Function(TestApp app) seed,
  ) async {
    late String id;
    return pumpGift(
      tester,
      seed: (app) async {
        await seedPeople(app);
        id = (await seed(app)).id;
      },
      open: (context) => EntryEditPage.open(context, entryId: id),
    );
  }

  Future<void> pickPerson(WidgetTester tester, String name) async {
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tapText(tester, name);
  }

  const sameEvent = '같은 행사를 찾았어요. 행사 날짜는 행사 고치기에서 바꿔요.';

  final eventRow = find.ancestor(
    of: find.byIcon(Icons.event_outlined),
    matching: find.byType(ListTile),
  );

  void expectEvent(String title, String when) {
    for (final text in [title, when]) {
      expect(
        find.descendant(of: eventRow, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }
  }

  Future<void> openEventSheet(WidgetTester tester) async {
    await tester.ensureVisible(eventRow);
    await tester.tap(eventRow);
    await tester.pumpAndSettle();
  }

  /// 열려 있는 날짜 창에 글로 적는다.
  Future<void> enterDate(WidgetTester tester, String date) async {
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

  Future<void> pickBaseDate(WidgetTester tester, String date) async {
    await openEventSheet(tester);
    await tester.tap(find.textContaining('기준 날짜'));
    await tester.pumpAndSettle();
    await enterDate(tester, date);
  }

  Future<void> makeNewEvent(WidgetTester tester, {String? title}) async {
    await openEventSheet(tester);
    await tapText(tester, '새 행사로 만들기');
    if (title != null) {
      await tester.enterText(field('행사 이름'), title);
    }
    await tapText(tester, '만들기');
  }

  final banner = find.textContaining('민수에게');
  final form = find.byType(EntryEditPage);

  group('저장', () {
    testWidgets('사람 · 유형 · 금액만으로 저장된다', (tester) async {
      final app = await openNew(tester);
      await pickPerson(tester, '민수');
      await tapText(tester, '결혼');
      await tester.enterText(field('금액'), '100000');
      expectEvent('민수 결혼', '새 행사 · 오늘');
      await tapText(tester, '저장');

      expect(form, findsNothing);
      final ledger = await ledgerOf(app);
      final event = ledger.events.single;
      expect(event.typeId, wedding);
      expect(event.title, isNull);
      expect(event.occurredOn, today);
      expect(ledger.ownerOf(event)?.name, '민수');
      final entry = ledger.entries.single;
      expect(entry.amount, 100000);
      expect(entry.direction, Direction.given);
    });

    testWidgets('물건만 적어도 저장되고 둘 다 비면 까닭을 보이고 남는다', (tester) async {
      final app = await openNew(tester);
      await tapText(tester, '저장');
      expect(find.text('누구와 주고받았는지 골라 주세요'), findsOneWidget);
      await pickPerson(tester, '민수');
      await tapText(tester, '저장');
      final reason = lookupAppLocalizations(
        const Locale('ko'),
      ).failureGiveEntryEmpty;
      expect(find.text(reason), findsOneWidget);
      expect(form, findsOneWidget);
      expect((await ledgerOf(app)).entries, isEmpty);

      await tester.enterText(field('물건 (선택)'), '핸드크림');
      await tapText(tester, '저장');
      expect(form, findsNothing);
      final entry = (await ledgerOf(app)).entries.single;
      expect((entry.item, entry.amount), ('핸드크림', null));
    });

    testWidgets('[10만]을 누르면 100,000', (tester) async {
      await openNew(tester);
      await tapText(tester, '10만');
      expect(find.widgetWithText(TextField, '100,000'), findsOneWidget);
    });

    testWidgets('칸마다 정한 길이를 넘겨 적을 수 없다', (tester) async {
      await openNew(tester);
      String textOf(String label) =>
          tester.widget<TextField>(field(label)).controller!.text;

      await tester.enterText(field('금액'), '9' * 12);
      await tester.enterText(field('금액'), '1' * 13);
      expect(textOf('금액'), '999,999,999,999');
      await tester.enterText(field('물건 (선택)'), '가' * 201);
      expect(textOf('물건 (선택)'), hasLength(200));
      await tester.enterText(field('메모 (선택)'), '가' * 501);
      expect(textOf('메모 (선택)'), hasLength(500));
      await openEventSheet(tester);
      await tapText(tester, '새 행사로 만들기');
      await tester.enterText(field('행사 이름'), '가' * 51);
      expect(textOf('행사 이름'), hasLength(50));
    });

    testWidgets('저장을 두 번 눌러도 기록은 하나다', (tester) async {
      final app = await openNew(tester);
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await tester.enterText(field('이름 · 번호로 찾기'), '새사람');
      await tester.pumpAndSettle();
      await tapText(tester, "'새사람' 새로 추가");
      await tapText(tester, '5만');
      await tester.tap(find.text('저장'));
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      final ledger = await ledgerOf(app);
      expect(ledger.entries, hasLength(1));
      expect(ledger.events, hasLength(1));
      expect(ledger.people.where((p) => p.name == '새사람'), hasLength(1));
      expect(form, findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('행사 줄', () {
    testWidgets('찾은 행사가 있으면 그 이름과 날짜, 없으면 "새 행사 · 오늘"이 보인다', (tester) async {
      final app = await openNew(
        tester,
        seed: (app) =>
            addEntry(app, '민수', amount: 1, on: CalendarDate(2026, 6, 13)),
      );
      expectEvent('결혼', '새 행사 · 오늘');
      await pickPerson(tester, '민수');
      expectEvent('민수 결혼', '2026. 6. 13.');
      await tapText(tester, '생일');
      expectEvent('민수 생일', '새 행사 · 오늘');
      await tapText(tester, '받았어요');
      expectEvent('내 생일', '새 행사 · 오늘');
      await tapText(tester, '명절');
      expectEvent('2026년 12월 명절', '새 행사 · 오늘');

      await tapText(tester, '줬어요');
      await tapText(tester, '결혼');
      await tapText(tester, '5만');
      await tapText(tester, '저장');
      expect((await ledgerOf(app)).events, hasLength(1));
    });

    testWidgets('지난해 12월 결혼식을 시트에서 골라 붙인다', (tester) async {
      late GiftEntry old;
      final app = await openNew(
        tester,
        seed: (app) async => old = await addEntry(
          app,
          '민수',
          amount: 100000,
          on: CalendarDate(2025, 12, 28),
        ),
      );
      await pickPerson(tester, '민수');
      expectEvent('민수 결혼', '새 행사 · 오늘');
      await openEventSheet(tester);
      await tapText(tester, '2025. 12. 28.');
      expectEvent('민수 결혼', '2025. 12. 28.');
      await tester.enterText(field('물건 (선택)'), '화환');
      await tapText(tester, '저장');

      final ledger = await ledgerOf(app);
      expect(ledger.events, hasLength(1));
      expect(ledger.entriesOf(old.eventId), hasLength(2));
    });

    testWidgets('"새 행사로 만들기"를 고르면 같은 해 행사가 있어도 따로 만든다', (tester) async {
      final app = await openNew(
        tester,
        seed: (app) =>
            addEntry(app, '민수', amount: 1, on: CalendarDate(2026, 6, 13)),
      );
      await pickPerson(tester, '민수');
      await openEventSheet(tester);
      await tapText(tester, '새 행사로 만들기');
      expect(
        tester.widget<TextField>(field('행사 이름')).controller!.text,
        '민수 결혼',
      );
      await tester.enterText(field('행사 이름'), ' ');
      await tapText(tester, '만들기');
      expect(field('행사 이름'), findsOneWidget, reason: '이름은 꼭 적는다');
      await tester.enterText(field('행사 이름'), '민수 피로연');
      await tapText(tester, '만들기');
      expectEvent('민수 피로연', '새 행사 · 오늘');
      await tapText(tester, '5만');
      await tapText(tester, '저장');

      final events = (await ledgerOf(app)).events;
      expect(events.map((e) => e.title), unorderedEquals([null, '민수 피로연']));
    });

    testWidgets('새 행사의 날짜를 바꾸면 고치지 않은 이름도 따라 바뀐다', (tester) async {
      await openNew(tester);
      await tapText(tester, '명절');
      await openEventSheet(tester);
      await tapText(tester, '새 행사로 만들기');
      await tapText(tester, '2026. 12. 25.');
      await enterDate(tester, '2026. 2. 17.');
      await tapText(tester, '만들기');
      expectEvent('2026년 2월 명절', '새 행사 · 2026. 2. 17.');
    });

    testWidgets('기준 날짜를 지난해로 바꾸면 지난해 행사를 찾는다', (tester) async {
      await openNew(
        tester,
        seed: (app) =>
            addEntry(app, '민수', amount: 1, on: CalendarDate(2025, 6, 13)),
      );
      await pickPerson(tester, '민수');
      expectEvent('민수 결혼', '새 행사 · 오늘');
      await pickBaseDate(tester, '2025. 3. 1.');
      expectEvent('민수 결혼', '2025. 6. 13.');
      await tapText(tester, '생일');
      expectEvent('민수 생일', '새 행사 · 2025. 3. 1.');
    });

    testWidgets('기준 날짜를 바꿔도 같은 행사를 찾으면 까닭을 알린다', (tester) async {
      await openNew(
        tester,
        seed: (app) async {
          await addEntry(app, '민수', amount: 1, on: CalendarDate(2026, 6, 13));
          await addEntry(app, '민수', amount: 1, on: CalendarDate(2025, 6, 13));
        },
      );
      await pickPerson(tester, '민수');
      await pickBaseDate(tester, '2026. 3. 1.');
      expectEvent('민수 결혼', '2026. 6. 13.');
      expect(find.text(sameEvent), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      // 다른 행사로 바뀌면 행사 줄이 보여 주므로 알리지 않는다.
      await pickBaseDate(tester, '2025. 3. 1.');
      expectEvent('민수 결혼', '2025. 6. 13.');
      expect(find.text(sameEvent), findsNothing);
    });

    testWidgets('기준 날짜로 새 행사가 되면 알리지 않는다', (tester) async {
      await openNew(tester);
      await pickPerson(tester, '민수');
      await pickBaseDate(tester, '2026. 3. 1.');
      expectEvent('민수 결혼', '새 행사 · 2026. 3. 1.');
      expect(find.text(sameEvent), findsNothing);
    });

    testWidgets('새 행사로 만들기에 채운 장례 이름은 그 집의 것이다', (tester) async {
      await openNew(tester);
      await pickPerson(tester, '민수');
      await tapText(tester, '장례');
      await openEventSheet(tester);
      await tapText(tester, '새 행사로 만들기');
      expect(find.widgetWithText(TextField, '민수네 장례'), findsOneWidget);
    });

    testWidgets('고른 행사는 유형을 바꾸면 풀린다', (tester) async {
      await openNew(
        tester,
        seed: (app) =>
            addEntry(app, '영희', amount: 1, on: CalendarDate(2025, 6, 13)),
      );
      await pickPerson(tester, '민수');
      await openEventSheet(tester);
      await tapText(tester, '영희 결혼');
      expectEvent('영희 결혼', '2025. 6. 13.');
      await tapText(tester, '결혼');
      expectEvent('영희 결혼', '2025. 6. 13.');
      await tapText(tester, '장례');
      expectEvent('민수네 장례', '새 행사 · 2025. 6. 13.');
    });

    testWidgets('준 것의 새 행사는 사람을 바꾸면 풀린다', (tester) async {
      await openNew(tester);
      await pickPerson(tester, '민수');
      await makeNewEvent(tester, title: '민수 피로연');
      await pickPerson(tester, '민수');
      expectEvent('민수 피로연', '새 행사 · 오늘');
      await pickPerson(tester, '영희');
      expectEvent('영희 결혼', '새 행사 · 오늘');
    });

    testWidgets('저장 전인 사람의 새 행사도 사람을 바꾸면 풀린다', (tester) async {
      await openNew(tester);
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await tester.enterText(field('이름 · 번호로 찾기'), '새사람');
      await tester.pumpAndSettle();
      await tapText(tester, "'새사람' 새로 추가");
      await makeNewEvent(tester, title: '새사람 피로연');
      await pickPerson(tester, '영희');
      expectEvent('영희 결혼', '새 행사 · 오늘');
    });

    testWidgets('받은 것의 새 행사는 사람을 바꿔도 그대로다', (tester) async {
      await openNew(tester);
      await tapText(tester, '받았어요');
      await pickPerson(tester, '민수');
      await makeNewEvent(tester, title: '우리 결혼식');
      await pickPerson(tester, '영희');
      expectEvent('우리 결혼식', '새 행사 · 오늘');
    });

    testWidgets('사람을 고르기 전에 만든 새 행사는 사람을 골라도 그대로다', (tester) async {
      await openNew(tester);
      await makeNewEvent(tester, title: '피로연');
      await pickPerson(tester, '영희');
      expectEvent('피로연', '새 행사 · 오늘');
    });
  });

  group('지난 기록 띠', () {
    Future<void> seedReceived(TestApp app) => addEntry(
      app,
      '민수',
      direction: Direction.received,
      amount: 80000,
      on: CalendarDate(2025, 10, 18),
    );

    testWidgets('민수 결혼을 고르면 받은 8만과 내 결혼 이름이 띠로 보이고, 없으면 띠가 없다', (tester) async {
      await openNew(tester, seed: seedReceived);
      expect(find.textContaining('에게 받은 것'), findsNothing);
      await pickPerson(tester, '민수');
      expect(find.text('민수에게 받은 것 (결혼)'), findsOneWidget);
      expect(find.text('80,000원 · 내 결혼'), findsOneWidget);
      await tapText(tester, '장례');
      expect(banner, findsNothing);
      await tapText(tester, '결혼');
      await tapText(tester, '받았어요');
      expect(banner, findsNothing);
      await tapText(tester, '줬어요');
      await pickPerson(tester, '영희');
      expect(find.textContaining('에게 받은 것'), findsNothing);
    });

    testWidgets('최근 두 건까지 보이고 생일에는 연도를 붙인다', (tester) async {
      await openNew(
        tester,
        seed: (app) async {
          for (final year in [2023, 2024, 2025]) {
            await addEntry(
              app,
              '민수',
              direction: Direction.received,
              type: BuiltinEventTypes.birthday,
              item: '선물$year',
              on: CalendarDate(year, 3, 2),
            );
          }
        },
      );
      await pickPerson(tester, '민수');
      await tapText(tester, '생일');
      expect(
        find.text('2025 선물2025 · 내 생일\n2024 선물2024 · 내 생일\n외 1건'),
        findsOneWidget,
      );
    });

    testWidgets('번호를 채울 사람이면 그 사람의 지난 기록과 행사를 쓴다', (tester) async {
      await openNew(
        tester,
        seed: (app) async {
          app.contacts.result = const Ok([
            DeviceContact(
              id: '1',
              name: '민수',
              phones: [(raw: '010-1234-5678', isMobileLabel: true)],
            ),
          ]);
          await seedReceived(app);
          await addEntry(app, '민수', amount: 1, on: CalendarDate(2026, 6, 13));
        },
      );
      await pickPerson(tester, '010-1234-5678');
      await tapText(tester, '같은 사람');
      expect(banner, findsOneWidget);
      expectEvent('민수 결혼', '2026. 6. 13.');
    });

    testWidgets('고칠 때 자기 자신은 띠에 나오지 않는다', (tester) async {
      await openEntry(tester, (app) => addEntry(app, '민수', amount: 100000));
      await tapText(tester, '받았어요');
      expect(banner, findsNothing);
    });
  });

  group('고치기', () {
    testWidgets('원래 값으로 열고 사람까지 바꾼다', (tester) async {
      final app = await openEntry(
        tester,
        (app) => addEntry(
          app,
          '민수',
          amount: 100000,
          item: '화환',
          on: CalendarDate(2025, 6, 13),
        ),
      );
      expectEvent('민수 결혼', '2025. 6. 13.');
      expect(find.widgetWithText(TextField, '100,000'), findsOneWidget);
      expect(find.widgetWithText(TextField, '화환'), findsOneWidget);

      await pickPerson(tester, '영희');
      // 오늘이 아니라 원래 행사의 날짜로 다시 찾는다.
      expectEvent('영희 결혼', '새 행사 · 2025. 6. 13.');
      await tapText(tester, '저장');
      final ledger = await ledgerOf(app);
      expect(ledger.personOf(ledger.entries.single).name, '영희');
      expect(ledger.ownerOf(ledger.events.single)?.name, '영희');
    });

    testWidgets('확인하고 지운다', (tester) async {
      final app = await openEntry(
        tester,
        (app) => addEntry(app, '민수', amount: 100000),
      );
      await tapMenu(tester, '지우기');
      await tapText(tester, '지우기');
      expect(form, findsNothing);
      expect((await ledgerOf(app)).entries, isEmpty);
    });

    testWidgets('지워진 기록이면 폼 대신 까닭을 보인다', (tester) async {
      await pumpGift(
        tester,
        open: (context) => EntryEditPage.open(context, entryId: 'gone'),
      );
      expect(field('금액'), findsNothing);
      expect(form, findsOneWidget);
    });
  });

  group('적는 사이 지워지면 오류 없이 저장이 실패하고 적은 것이 남는다', () {
    Future<void> expectKept(WidgetTester tester, TestApp app) async {
      await tapText(tester, '저장');
      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.widgetWithText(TextField, '50,000'), findsOneWidget);
      expect(
        (await ledgerOf(app)).entries.where((e) => e.amount == 50000),
        isEmpty,
      );
    }

    testWidgets('고른 행사', (tester) async {
      late GiftEntry other;
      final app = await openNew(
        tester,
        seed: (app) async => other = await addEntry(
          app,
          '영희',
          amount: 1,
          on: CalendarDate(2025, 6, 13),
        ),
      );
      await pickPerson(tester, '민수');
      await openEventSheet(tester);
      await tapText(tester, '영희 결혼');
      await tapText(tester, '5만');
      okOf(await app.ledger.deleteEvent(other.eventId));
      await tester.pumpAndSettle();
      expect(find.text('지워진 행사예요'), findsOneWidget);
      await expectKept(tester, app);

      await pickBaseDate(tester, '2026. 12. 1.');
      await tapText(tester, '저장');
      expect(form, findsNothing);
    });

    for (final (what, change, title) in [
      ('유형', (WidgetTester t) => tapText(t, '생일'), '민수 생일'),
      ('방향', (WidgetTester t) => tapText(t, '받았어요'), '내 결혼'),
      ('사람', (WidgetTester t) => pickPerson(t, '지연'), '지연 결혼'),
    ]) {
      testWidgets('고른 행사가 지워진 뒤 $what을 바꾸면 기준 날짜로 다시 찾는다', (tester) async {
        late GiftEntry other;
        final app = await openNew(
          tester,
          seed: (app) async => other = await addEntry(
            app,
            '영희',
            amount: 1,
            on: CalendarDate(2025, 6, 13),
          ),
        );
        await pickPerson(tester, '민수');
        await openEventSheet(tester);
        await tapText(tester, '영희 결혼');
        okOf(await app.ledger.deleteEvent(other.eventId));
        await tester.pumpAndSettle();
        await change(tester);
        expectEvent(title, '새 행사 · 오늘');
      });
    }

    testWidgets('고른 사람', (tester) async {
      final app = await openNew(tester);
      await pickPerson(tester, '민수');
      await tapText(tester, '5만');
      final minsu = await personNamed(app, '민수');
      okOf(await app.ledger.deletePerson(minsu.id, titleOf: (_) => ''));
      await tester.pumpAndSettle();
      await expectKept(tester, app);
    });

    testWidgets('고른 유형', (tester) async {
      late EventType type;
      final app = await openNew(
        tester,
        seed: (app) async =>
            type = okOf(await app.ledger.addType('집들이', shownNames: [])),
      );
      await pickPerson(tester, '민수');
      await tapText(tester, '집들이');
      await tapText(tester, '5만');
      okOf(await app.ledger.deleteType(type.id));
      await tester.pumpAndSettle();
      await expectKept(tester, app);
    });
  });

  group('행사를 정해 두고 열기', () {
    late String eventId;

    Future<TestApp> openAt(
      WidgetTester tester,
      EventOwner owner, {
      String? ownerName,
    }) => pumpGift(
      tester,
      seed: (app) async {
        await seedPeople(app);
        eventId = okOf(
          await app.ledger.saveEvent(
            EventDraft(
              typeId: wedding,
              owner: owner,
              ownerPerson: ownerName == null
                  ? null
                  : PersonRef.existing(await personNamed(app, ownerName)),
              title: '결혼식',
              date: CalendarDate(2025, 10, 18),
            ),
          ),
        ).id;
      },
      open: (context) => EntryEditPage.open(context, eventId: eventId),
    );

    testWidgets('eventId 로 열면 유형 · 행사가 고정이고 [저장하고 계속 추가]가 있다', (tester) async {
      final app = await openAt(tester, EventOwner.me);
      expect(find.widgetWithText(ChoiceChip, '장례'), findsNothing);
      expectEvent('결혼식', '결혼 · 2025. 10. 18.');
      await openEventSheet(tester);
      expect(find.text('어느 행사인가요?'), findsNothing);

      await pickPerson(tester, '민수');
      for (final (name, count) in [('민수', 1), ('영희', 2), ('지연', 3)]) {
        if (count > 1) await tapText(tester, name);
        await tapText(tester, '5만');
        await tapText(tester, '저장하고 계속 추가');
        expect(find.textContaining('이번에 $count명'), findsOneWidget);
        expect(find.widgetWithText(TextField, '50,000'), findsNothing);
      }
      final ledger = await ledgerOf(app);
      expect(ledger.entries, hasLength(3));
      expect(ledger.entries.map((e) => e.direction).toSet(), {
        Direction.received,
      });
      expect(ledger.events, hasLength(1));

      // 더 적지 않았으면 묻지 않고 닫힌다.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await goBack(tester);
      expect(form, findsNothing);
    });

    testWidgets('같은 사람에게 두 번 적어도 한 명으로 센다', (tester) async {
      await openAt(tester, EventOwner.me);
      await pickPerson(tester, '민수');
      for (var i = 0; i < 2; i++) {
        if (i > 0) await tapText(tester, '민수');
        await tapText(tester, '5만');
        await tapText(tester, '저장하고 계속 추가');
      }
      expect(find.textContaining('이번에 1명'), findsOneWidget);
    });

    testWidgets('남의 행사는 줬어요로 열고, 방향과 사람을 바꿔도 풀지 않는다', (tester) async {
      final app = await openAt(tester, EventOwner.person, ownerName: '민수');
      await pickPerson(tester, '민수');
      await tapText(tester, '받았어요');
      await pickPerson(tester, '영희');
      await tapText(tester, '줬어요');
      await tapText(tester, '5만');
      await tapText(tester, '저장');
      final entry = (await ledgerOf(app)).entries.single;
      expect(entry.eventId, eventId);
      expect(entry.direction, Direction.given);
    });

    testWidgets('다른 길로 열면 계속 추가가 없다', (tester) async {
      await openNew(tester);
      expect(find.text('저장하고 계속 추가'), findsNothing);
    });
  });

  testWidgets('지난 기록 띠의 연도는 행사 이름에 이미 있으면 붙이지 않는다', (tester) async {
    await openNew(
      tester,
      seed: (app) async {
        const holiday = BuiltinEventTypes.holiday;
        await addEntry(
          app,
          '민수',
          direction: Direction.received,
          type: holiday,
          item: '떡',
          on: CalendarDate(2026, 2, 17),
        );
        await addEntry(
          app,
          '민수',
          direction: Direction.received,
          type: holiday,
          item: '과일',
          event: EventChoice.create(
            date: CalendarDate(2025, 10, 6),
            title: '추석',
          ),
        );
      },
    );
    await pickPerson(tester, '민수');
    await tapText(tester, '명절');
    expect(
      find.textContaining('떡 · 2026년 2월 명절\n2025 과일 · 추석'),
      findsOneWidget,
    );
    expect(find.textContaining('2026 떡'), findsNothing);
  });

  testWidgets('personId 로 열면 그 사람이 정해져 있다', (tester) async {
    late String id;
    await pumpGift(
      tester,
      seed: (app) async => id = (await addPerson(app, '민수')).id,
      open: (context) => EntryEditPage.open(context, personId: id),
    );
    expectEvent('민수 결혼', '새 행사 · 오늘');
    await goBack(tester);
    expect(form, findsNothing);
  });

  group('닫기', () {
    testWidgets('적은 뒤 닫으면 버리기를 확인하고, 안 적었으면 바로 닫는다', (tester) async {
      final app = await openNew(tester);
      await tester.enterText(field('메모 (선택)'), '메모');
      await tester.pump();
      await goBack(tester);
      expect(find.text('적던 것을 버릴까요?'), findsOneWidget);
      await tapText(tester, '취소');
      expect(find.widgetWithText(TextField, '메모'), findsWidgets);

      await goBack(tester);
      await tapText(tester, '버리기');
      expect(form, findsNothing);
      expect((await ledgerOf(app)).entries, isEmpty);
    });

    testWidgets('안 적었으면 바로 닫는다', (tester) async {
      await openNew(tester);
      await goBack(tester);
      expect(form, findsNothing);
    });

    testWidgets('고르기만 바꿔도 확인한다', (tester) async {
      await openNew(tester);
      await pickPerson(tester, '민수');
      await goBack(tester);
      expect(find.text('적던 것을 버릴까요?'), findsOneWidget);
    });
  });

  group('유형', () {
    bool isSelected(WidgetTester tester, String label) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
        .selected;

    testWidgets('유형은 마지막에 쓴 것으로 시작한다', (tester) async {
      final app = await openNew(tester);
      expect(isSelected(tester, '결혼'), isTrue);
      await pickPerson(tester, '민수');
      await tapText(tester, '장례');
      await tapText(tester, '5만');
      expect(app.lastEventType.lastTypeId, isNull);
      await tapText(tester, '저장');
      expect(app.lastEventType.lastTypeId, BuiltinEventTypes.funeral);
    });

    testWidgets('적어 둔 유형으로 열린다', (tester) async {
      await openNew(
        tester,
        seed: (app) =>
            app.lastEventType.setLastTypeId(BuiltinEventTypes.funeral),
      );
      expect(isSelected(tester, '장례'), isTrue);
    });

    testWidgets('지워진 유형이면 결혼', (tester) async {
      await openNew(
        tester,
        seed: (app) => app.lastEventType.setLastTypeId('gone'),
      );
      expect(isSelected(tester, '결혼'), isTrue);
    });

    testWidgets('새 유형을 만들면 바로 골라지고, 겹치면 까닭을 보인다', (tester) async {
      await openNew(tester);
      await tapText(tester, '새 유형');
      await tester.enterText(field('유형 이름'), '생일');
      await tapText(tester, '만들기');
      expect(find.text('이미 있는 유형이에요'), findsOneWidget);
      await tester.enterText(field('유형 이름'), '집들이');
      await tapText(tester, '만들기');
      expect(field('유형 이름'), findsNothing);
      expect(isSelected(tester, '집들이'), isTrue);
      expectEvent('집들이', '새 행사 · 오늘');
    });
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('360×640 · 1.3배 · $locale 에서 넘치지 않고 저장이 보인다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final l10n = lookupAppLocalizations(locale);
      final long = '긴이름' * 10;
      late String eventId;
      await pumpGift(
        tester,
        size: const Size(360, 640),
        locale: locale,
        seed: (app) async {
          await addPerson(app, long);
          app.contacts.result = Ok([
            DeviceContact(
              id: '1',
              name: long,
              phones: const [(raw: '010-1234-5678', isMobileLabel: true)],
            ),
          ]);
          eventId = (await addEntry(
            app,
            long,
            direction: Direction.received,
            amount: 999999999999,
            item: '아주 긴 물건 ' * 10,
          )).eventId;
        },
        open: EntryEditPage.open,
      );
      void expectFits() {
        expect(tester.takeException(), isNull);
      }

      expectFits();
      expect(tester.getRect(find.text(l10n.commonSave)).bottom, lessThan(640));

      // 사람 고르기 시트와 같은 사람 확인 창.
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expectFits();
      await tester.enterText(field(l10n.walkGiftSearchPeople), long);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(l10n.walkGiveAddName(long)),
        100,
        scrollable: find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expectFits();
      await tapText(tester, '010-1234-5678');
      expect(find.text(l10n.walkGiveSamePerson), findsOneWidget);
      expectFits();
      await tapText(tester, l10n.walkGiveSamePerson);

      await tester.enterText(field(l10n.walkGiftAmount), '9' * 12);
      await tester.pumpAndSettle();
      expectFits();
      await tester.ensureVisible(
        find.text(l10n.walkGiveReceivedFrom(long, l10n.walkGiveTypeWedding)),
      );
      await tester.pumpAndSettle();
      expectFits();

      await openEventSheet(tester);
      expectFits();
      await tapText(tester, l10n.walkGiveNewEvent);
      expectFits();
      await tapText(tester, l10n.walkGiftCreate);
      await tester.ensureVisible(find.text(l10n.walkGiftNewType));
      await tester.pumpAndSettle();
      await tapText(tester, l10n.walkGiftNewType);
      expectFits();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      EntryEditPage.open(
        tester.element(find.byType(EntryEditPage)),
        eventId: eventId,
      ).ignore();
      await tester.pumpAndSettle();
      expectFits();
      expect(find.text(l10n.walkGiftSaveAndAdd), findsOneWidget);
      expect(
        tester.getRect(find.text(l10n.walkGiftSaveAndAdd)).bottom,
        lessThan(640),
      );
    });
  }
}

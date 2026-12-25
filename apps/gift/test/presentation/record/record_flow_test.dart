import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift/core/router/app_router.dart';
import 'package:gift/domain/common/calendar_date.dart';
import 'package:gift/domain/person/entity/device_contact.dart';
import 'package:gift/domain/person/entity/person_draft.dart';
import 'package:gift/domain/record/entity/builtin_record_types.dart';
import 'package:gift/domain/record/entity/direction.dart';
import 'package:gift/domain/record/entity/record_draft.dart';

import '../../support/fakes.dart';
import '../../support/pump_gift.dart';

void main() {
  Future<void> seedPeople(TestApp app) async {
    for (final name in ['민수', '영희']) {
      okOf(await app.people.save(PersonDraft(name: name)));
    }
  }

  Future<void> seedRecords(TestApp app) async {
    await seedPeople(app);
    final minsu = okOf(await app.personRepository.getAll()).first.id;
    RecordDraft draft(
      String type,
      int year, {
      String title = '',
      int? amount,
    }) => RecordDraft(
      personId: minsu,
      typeId: type,
      title: title,
      amount: amount,
      occurredOn: CalendarDate(year, 5, 2),
    );
    okOf(
      await app.records.save(
        draft(BuiltinRecordTypes.gift, 2025, title: '머그컵'),
      ),
    );
    okOf(
      await app.records.save(
        draft(
          BuiltinRecordTypes.congratulation,
          2026,
          amount: 100000,
        ).copyWith(direction: Direction.received),
      ),
    );
  }

  testWidgets('선물을 적으면 홈에 보인다', (tester) async {
    final app = await pumpGift(tester, seed: seedPeople);
    await tapText(tester, '기록 적기');
    await tapText(tester, '저장');
    expect(find.text('누구와 주고받았는지 골라 주세요'), findsOneWidget);

    await tapText(tester, '사람 고르기');
    await tapText(tester, '민수');
    await tester.enterText(field('이름'), '핸드드립 세트');
    await tester.enterText(field('금액 (선택)'), '38000');
    await tapText(tester, '저장');

    expect(find.text('민수 · 핸드드립 세트'), findsOneWidget);
    expect(find.text('38,000원'), findsOneWidget);
    final record = okOf(await app.records.getEntries()).single.record;
    expect(record.occurredOn, CalendarDate(2026, 12, 25));
  });

  testWidgets('유형을 바꾸면 필수 칸이 바뀌고 적은 값은 남는다', (tester) async {
    await pumpGift(tester, location: GiftPaths.newRecord, seed: seedPeople);
    await tester.enterText(field('이름'), '컵');
    await tapText(tester, '축의금');
    expect(find.widgetWithText(TextField, '컵'), findsOneWidget);
    expect(field('이름 (선택)'), findsOneWidget);
    await tapText(tester, '10만');
    expect(find.text('100,000'), findsOneWidget);
    await tapText(tester, '선물');
    expect(field('금액 (선택)'), findsOneWidget);
    expect(find.text('100,000'), findsOneWidget);
  });

  testWidgets('저장하고 계속 추가하면 사람 · 금액만 비운다', (tester) async {
    final app = await pumpGift(
      tester,
      location: GiftPaths.newRecord,
      seed: seedPeople,
    );
    await tapText(tester, '받았어요');
    await tapText(tester, '축의금');
    await tester.enterText(field('계기 (선택)'), '결혼식');
    await tapText(tester, '사람 고르기');
    await tapText(tester, '민수');
    await tapText(tester, '5만');
    await tapText(tester, '저장하고 계속 추가');

    // 시트 밖(스낵바)에 두면 시트에 가려 보이지 않는다.
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('민수 님을 적었어요 · 이번에 1건'),
      ),
      findsOneWidget,
    );
    expect(find.text('누구와 주고받았나요?'), findsOneWidget);
    await tapText(tester, '영희');
    expect(find.text('50,000'), findsNothing);
    await tapText(tester, '10만');
    await tapText(tester, '저장');

    final entries = okOf(await app.records.getEntries());
    expect(
      {for (final e in entries) e.person.name: e.record.amount},
      {'민수': 50000, '영희': 100000},
    );
    for (final e in entries) {
      expect(e.record.direction, Direction.received);
      expect(e.record.reason, '결혼식');
      expect(e.type.name, '축의금');
    }
  });

  testWidgets('새 유형을 만들면 바로 골라진다', (tester) async {
    await pumpGift(tester, location: GiftPaths.newRecord, seed: seedPeople);
    await tapText(tester, '새 유형');
    await tester.enterText(field('유형 이름'), '용돈');
    await tapText(tester, '만들기');
    expect(find.text('이미 있는 유형이에요'), findsOneWidget);

    await tester.enterText(field('유형 이름'), '병문안');
    await tapText(tester, '돈');
    await tapText(tester, '만들기');
    expect(find.text('유형 이름'), findsNothing);
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '병문안'),
    );
    expect(chip.selected, isTrue);
    expect(field('금액'), findsOneWidget);
  });

  testWidgets('적던 중에 연락처에서 한 명을 가져오면 바로 골라진다', (tester) async {
    await pumpGift(
      tester,
      location: GiftPaths.newRecord,
      seed: (app) async => app.contacts.result = const Ok([
        DeviceContact(
          id: '1',
          name: '철수',
          phones: [(raw: '010-1111-2222', isMobileLabel: true)],
        ),
      ]),
    );
    await tester.enterText(field('이름'), '컵');
    await tapText(tester, '사람 고르기');
    await tapText(tester, '전화번호부에서 가져오기');
    await tapText(tester, '철수');
    await tapText(tester, '1명 가져오기');

    expect(find.text('기록 적기'), findsOneWidget);
    expect(find.text('철수'), findsOneWidget);
    expect(find.text('컵'), findsOneWidget);
  });

  testWidgets('목록을 연도로 묶고 방향으로 거른다', (tester) async {
    await pumpGift(tester, location: GiftPaths.records, seed: seedRecords);
    expect(find.text('2026년'), findsOneWidget);
    expect(find.text('2025년'), findsOneWidget);
    expect(find.text('민수 · 축의금'), findsOneWidget);

    await tapText(tester, '줬어요');
    expect(find.text('2026년'), findsNothing);
    expect(find.text('민수 · 머그컵'), findsOneWidget);
    await tapText(tester, '용돈');
    expect(find.text('맞는 기록이 없어요'), findsOneWidget);
  });

  testWidgets('고치고 지운다', (tester) async {
    final app = await pumpGift(
      tester,
      location: GiftPaths.records,
      seed: seedRecords,
    );
    await tapText(tester, '민수 · 머그컵');
    expect(find.text('사람은 바꿀 수 없어요'), findsOneWidget);
    expect(find.text('저장하고 계속 추가'), findsNothing);
    await tester.enterText(field('이름'), '큰 컵');
    await tapText(tester, '저장');
    await tapText(tester, '민수 · 큰 컵');
    await tester.tap(find.byTooltip('지우기'));
    await tester.pumpAndSettle();
    await tapText(tester, '지우기');
    expect(find.text('민수 · 큰 컵'), findsNothing);
    expect(okOf(await app.records.getEntries()), hasLength(1));
  });
}

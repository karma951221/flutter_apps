import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/policy/tally.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';
import 'package:walk/presentation/gift/common/event_label.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final ko = lookupAppLocalizations(const Locale('ko'));
  final en = lookupAppLocalizations(const Locale('en'));
  final ja = lookupAppLocalizations(const Locale('ja'));
  final now = DateTime(2026, 12, 25);

  const wedding = EventType(
    id: BuiltinEventTypes.wedding,
    name: '결혼',
    isBuiltin: true,
    sortOrder: 0,
  );
  const holiday = EventType(
    id: BuiltinEventTypes.holiday,
    name: '명절',
    isBuiltin: true,
    sortOrder: 4,
  );
  const custom = EventType(id: 'c', name: '집들이', sortOrder: 9);

  GiftEvent event(EventOwner owner, {String? title}) => GiftEvent(
    id: 'e',
    typeId: 'unused',
    owner: owner,
    title: title,
    occurredOn: CalendarDate(2026, 2, 17),
    createdAt: now,
    updatedAt: now,
  );

  GiftEntry entry({int? amount, String? item}) => GiftEntry(
    id: 'x',
    eventId: 'e',
    personId: 'p',
    direction: Direction.given,
    amount: amount,
    item: item,
    createdAt: now,
    updatedAt: now,
  );

  test('기본 유형은 화면 언어로, 만든 유형은 그 이름으로', () {
    expect(wedding.label(ko), '결혼');
    expect(wedding.label(en), 'Wedding');
    expect(custom.label(en), '집들이');
    expect(shownBuiltinTypeNames(ko), [
      for (final seed in BuiltinEventTypes.seeds) seed.name,
    ]);
  });

  test('이름 없는 행사는 주인 · 유형 · 날짜로 이름을 만든다', () {
    final person = event(EventOwner.person);
    expect(eventLabel(ko, person, wedding, '민수'), '민수 결혼');
    expect(eventLabel(en, person, wedding, 'Minsu'), 'Minsu’s Wedding');
    expect(eventLabel(ja, person, wedding, 'ミンス'), 'ミンスさんの結婚');
    expect(eventLabel(ko, person, wedding, null), '결혼');
    expect(eventLabel(ko, event(EventOwner.me), wedding, null), '내 결혼');
    final none = event(EventOwner.none);
    expect(eventLabel(ko, none, holiday, null), '2026년 2월 명절');
    expect(eventLabel(en, none, holiday, null), 'Holiday, February 2026');
  });

  test('이름을 붙인 행사는 언어와 주인에 상관없이 그대로다', () {
    final named = event(EventOwner.person, title: '우리 민수 장가');
    expect(eventLabel(en, named, wedding, '민수'), '우리 민수 장가');
  });

  test('합계는 금액과 금액 없는 물건 수, 비면 –', () {
    String given(List<GiftEntry> entries) =>
        sideLabel(ko, tallyOf(entries).given);
    expect(given([]), '–');
    expect(given([entry(amount: 100000)]), '100,000원');
    expect(
      given([entry(amount: 100000, item: '컵'), entry(item: '핸드크림')]),
      '100,000원 · 물건 1개',
    );
    expect(given([entry(item: '컵'), entry(item: '핸드크림')]), '물건 2개');
    expect(given([entry(item: '핸드크림')]), '핸드크림');
  });

  test('한 건은 물건과 금액을 함께 보인다', () {
    expect(entryLabel(ko, entry(amount: 80000)), '80,000원');
    expect(entryLabel(ko, entry(item: '핸드크림')), '핸드크림');
    expect(
      entryLabel(ko, entry(amount: 50000, item: '핸드크림')),
      '핸드크림 · 50,000원',
    );
  });

  test('명절은 일본어로 季節の行事', () {
    expect(holiday.label(ja), '季節の行事');
  });
}

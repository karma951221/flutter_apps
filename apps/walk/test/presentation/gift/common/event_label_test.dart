import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/policy/ledger_validator.dart';
import 'package:walk/domain/gift/ledger/policy/tally.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';
import 'package:walk/domain/gift/person/policy/person_validator.dart';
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
  const funeral = EventType(
    id: BuiltinEventTypes.funeral,
    name: '장례',
    isBuiltin: true,
    sortOrder: 1,
  );
  const firstBirthday = EventType(
    id: BuiltinEventTypes.firstBirthday,
    name: '돌잔치',
    isBuiltin: true,
    sortOrder: 3,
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
    expect(eventLabel(en, person, wedding, 'Minsu'), 'Minsu’s wedding');
    expect(eventLabel(ja, person, wedding, 'ミンス'), 'ミンスさんの結婚');
    expect(eventLabel(ko, person, wedding, null), '결혼');
    expect(eventLabel(ko, event(EventOwner.me), wedding, null), '내 결혼');
    expect(eventLabel(en, event(EventOwner.me), wedding, null), 'My wedding');
    // 만든 유형은 고유 이름일 수 있어 적은 그대로 둔다.
    expect(eventLabel(en, person, custom, 'Minsu'), 'Minsu’s 집들이');
    final none = event(EventOwner.none);
    expect(eventLabel(ko, none, holiday, null), '2026년 2월 명절');
    expect(eventLabel(en, none, holiday, null), 'Holiday, February 2026');
  });

  test('장례 · 돌잔치는 주고받은 사람이 아니라 그 집의 행사로 부른다', () {
    for (final (l10n, type, name, theirs, mine) in [
      (ko, funeral, '민수', '민수네 장례', '우리 집 장례'),
      (ko, firstBirthday, '민수', '민수네 돌잔치', '우리 집 돌잔치'),
      (en, funeral, 'Minsu', 'Funeral (Minsu’s family)', 'Funeral (my family)'),
      (
        en,
        firstBirthday,
        'Minsu',
        'First birthday (Minsu’s family)',
        'First birthday (my family)',
      ),
      (ja, funeral, 'ミンス', 'ミンスさんのご家族の葬儀', '身内の葬儀'),
      (ja, firstBirthday, 'ミンス', 'ミンスさんのご家族の1歳のお祝い', 'わが家の1歳のお祝い'),
    ]) {
      expect(eventLabel(l10n, event(EventOwner.person), type, name), theirs);
      expect(eventLabel(l10n, event(EventOwner.me), type, null), mine);
      // 주인을 아직 모르면 유형만.
      expect(
        eventLabel(l10n, event(EventOwner.person), type, null),
        type.label(l10n),
      );
    }
  });

  test('이름이 30자여도 자동 이름은 행사 이름 칸에 들어간다', () {
    final long = 'a' * PersonLimits.name;
    for (final l10n in [ko, en, ja]) {
      for (final type in [wedding, funeral, firstBirthday]) {
        final label = eventLabel(l10n, event(EventOwner.person), type, long);
        expect(validateEventTitle(label), isNull, reason: label);
      }
    }
    // 넘칠 때만 사람 이름을 줄인다. 뒤의 말은 남는다.
    expect(
      eventLabel(en, event(EventOwner.person), firstBirthday, long),
      'First birthday (${'a' * 23}…’s family)',
    );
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
    // 긴 이름은 한 건을 적을 때와 똑같이 줄인다.
    final long = entry(item: '긴' * 30);
    expect(given([long]), '${'긴' * 20}…');
    expect(given([long]), entryLabel(ko, long));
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

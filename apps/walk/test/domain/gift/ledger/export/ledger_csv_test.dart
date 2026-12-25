import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/entity/ledger.dart';
import 'package:walk/domain/gift/ledger/export/ledger_csv.dart';
import 'package:walk/domain/gift/person/entity/person.dart';

final _stamp = DateTime(2026, 1, 1);

Person _person(String id, String name, [String? phone]) => Person(
  id: id,
  name: name,
  phone: phone,
  createdAt: _stamp,
  updatedAt: _stamp,
);

GiftEvent _event(String id, String date, {String? title}) => GiftEvent(
  id: id,
  typeId: BuiltinEventTypes.wedding,
  owner: EventOwner.person,
  ownerPersonId: 'm',
  title: title,
  occurredOn: CalendarDate.parse(date),
  createdAt: _stamp,
  updatedAt: _stamp,
);

GiftEntry _entry(
  String id, {
  String eventId = 'e',
  String personId = 'm',
  Direction direction = Direction.given,
  int? amount,
  String? item,
  String? memo,
  int minute = 0,
}) => GiftEntry(
  id: id,
  eventId: eventId,
  personId: personId,
  direction: direction,
  amount: amount,
  item: item,
  memo: memo,
  createdAt: _stamp.add(Duration(minutes: minute)),
  updatedAt: _stamp,
);

Ledger _ledger(
  List<GiftEvent> events,
  List<GiftEntry> entries, {
  List<Person>? people,
}) => Ledger(
  people: people ?? [_person('m', '민수', '01012345678')],
  types: const [
    EventType(id: BuiltinEventTypes.wedding, name: '결혼', sortOrder: 0),
  ],
  events: events,
  entries: entries,
);

CsvLabels _labels({String typeName = '결혼', String title = '민수 결혼'}) => (
  headers: const ['날짜', '행사', '유형', '사람', '전화번호', '방향', '금액', '물건', '메모'],
  given: '줬어요',
  received: '받았어요',
  eventTitle: (e) => e.title ?? title,
  typeName: (_) => typeName,
);

/// 첫 기록 줄.
String _csvOf({String? item, String? memo, int? amount}) => buildLedgerCsv(
  _ledger(
    [_event('e', '2026-06-13')],
    [_entry('1', item: item, memo: memo, amount: amount)],
  ),
  _labels(),
);

void main() {
  test('BOM · CRLF · 열 순서', () {
    final csv = _csvOf(amount: 100000);
    expect(csv, startsWith('\uFEFF날짜,행사,유형,사람,전화번호,방향,금액,물건,메모\r\n'));
    expect(
      csv,
      contains('2026-06-13,민수 결혼,결혼,민수,010-1234-5678,줬어요,100000,,\r\n'),
    );
    expect(csv, endsWith('\r\n'));
  });

  test('받은 것 · 전화번호 없는 사람 · 금액 없는 물건', () {
    final csv = buildLedgerCsv(
      _ledger(
        [_event('e', '2026-06-13')],
        [_entry('1', direction: Direction.received, item: '커피 머신')],
        people: [_person('m', '민수')],
      ),
      _labels(),
    );
    expect(csv, contains('2026-06-13,민수 결혼,결혼,민수,,받았어요,,커피 머신,\r\n'));
  });

  test('행사 날짜가 이른 순, 같으면 적은 순. 기록 없는 행사는 빠진다', () {
    final csv = buildLedgerCsv(
      _ledger(
        [
          _event('new', '2026-06-13', title: '나중'),
          _event('old', '2025-10-18', title: '먼저'),
          _event('none', '2024-01-01', title: '빈 행사'),
        ],
        [
          _entry('1', eventId: 'new', amount: 1),
          _entry('2', eventId: 'old', amount: 3, minute: 2),
          _entry('3', eventId: 'old', amount: 2, minute: 1),
        ],
      ),
      _labels(),
    );
    final rows = csv.split('\r\n').skip(1).where((r) => r.isNotEmpty);
    expect(
      [for (final r in rows) '${r.split(',')[1]} ${r.split(',')[6]}'],
      ['먼저 2', '먼저 3', '나중 1'],
    );
  });

  test(
    '쉼표 · 따옴표 · 줄바꿈은 감싼다',
    () => expect(_csvOf(memo: 'a,"b"\nc'), contains('"a,""b""\nc"')),
  );

  test('CR 도 감싼다', () => expect(_csvOf(memo: 'a\rb'), contains('"a\rb"')));

  for (final s in ['=1+1', '+1', '-1', '@a', '\ta']) {
    test('수식 막기 $s', () => expect(_csvOf(item: s), contains(",'$s,")));
  }

  test('탭 · CR 하나뿐인 칸도 막는다', () {
    expect(_csvOf(item: '\t'), contains(",'\t,"));
    expect(_csvOf(item: '\r'), contains(',"\'\r",'));
  });

  test('막은 뒤에 감싼다', () {
    expect(_csvOf(memo: '=a,b'), contains(',"\'=a,b"\r\n'));
  });

  test('행사 · 유형 · 사람 · 전화번호도 막고, 날짜 · 금액은 그대로', () {
    final csv = buildLedgerCsv(
      _ledger(
        [_event('e', '2026-06-13')],
        [_entry('1', amount: 5000)],
        people: [_person('m', '@민수', '+14155550123')],
      ),
      _labels(typeName: '=유형', title: '-행사'),
    );
    expect(
      csv,
      contains("2026-06-13,'-행사,'=유형,'@민수,'+14155550123,줬어요,5000,,\r\n"),
    );
  });

  test('0 으로 시작하는데 하이픈이 없는 번호는 엑셀이 0 을 지우지 않게 막는다', () {
    String row(String phone) => buildLedgerCsv(
      _ledger(
        [_event('e', '2026-06-13')],
        [_entry('1', amount: 1)],
        people: [_person('m', '민수', phone)],
      ),
      _labels(),
    );
    expect(row('012345'), contains(",민수,'012345,줬어요,"));
    expect(row('01012345678'), contains(',민수,010-1234-5678,줬어요,'));
    expect(row('114'), contains(',민수,114,줬어요,'));
  });

  group('파일 이름', () {
    final on = CalendarDate(2026, 12, 25);

    for (final (name, expected) in const [
      ('주고받기', '주고받기_20261225.csv'),
      ('Give & Take', 'Give-and-Take_20261225.csv'),
      ('やりとり', 'やりとり_20261225.csv'),
      ('a/b:c', 'a-b-c_20261225.csv'),
    ]) {
      test(name, () => expect(ledgerCsvFileName(name, on), expected));
    }
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/policy/comparison.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';

import 'ledger_fixtures.dart';

const _wedding = BuiltinEventTypes.wedding;
const _birthday = BuiltinEventTypes.birthday;
const _holiday = BuiltinEventTypes.holiday;

void main() {
  test('민수에게 결혼 10만을 주고 내 결혼식에서 8만을 받으면 한 줄이다', () {
    final ledger = ledgerOf(
      [
        event('theirs', _wedding, '2025-06-13'),
        event('mine', _wedding, '2026-10-18', owner: EventOwner.me),
      ],
      [
        entry('g', eventId: 'theirs', amount: 100000),
        entry(
          'r',
          eventId: 'mine',
          direction: Direction.received,
          amount: 80000,
        ),
        entry('other', eventId: 'mine', personId: 'j', amount: 1),
      ],
    );
    final row = compareWith(ledger, 'm').single;
    expect(
      (
        row.type.id,
        row.year,
        row.given.single.amount,
        row.received.single.amount,
      ),
      (_wedding, null, 100000, 80000),
    );
  });

  test('생일은 해마다 한 줄, 새 해가 위. 한쪽만 있으면 다른 쪽은 빈 목록이다', () {
    final ledger = ledgerOf(
      [
        event('g25', _birthday, '2025-03-02'),
        event('g26', _birthday, '2026-03-02'),
        event('r26', _birthday, '2026-05-01', owner: EventOwner.me),
      ],
      [
        entry('a', eventId: 'g25', amount: 50000),
        entry('b', eventId: 'g26', item: '핸드크림'),
        entry('c', eventId: 'r26', direction: Direction.received, item: '쿠폰'),
      ],
    );
    final rows = compareWith(ledger, 'm');
    expect([for (final r in rows) r.year], [2026, 2025]);
    expect(rows.last.received, isEmpty);
  });

  test('명절도 해마다 한 줄이고, 같은 해의 설과 추석은 한 줄에 쌓인다', () {
    final ledger = ledgerOf(
      [
        event('s25', _holiday, '2025-01-29', owner: EventOwner.none),
        event('s26', _holiday, '2026-02-17', owner: EventOwner.none),
        event('c26', _holiday, '2026-09-25', owner: EventOwner.none),
      ],
      [
        entry('old', eventId: 's25', item: '한과'),
        entry('seol', eventId: 's26', item: '배'),
        entry('chuseok', eventId: 'c26', item: '사과'),
        entry('got', eventId: 'c26', direction: Direction.received, item: '김'),
      ],
    );
    final rows = compareWith(ledger, 'm');
    expect([for (final r in rows) r.year], [2026, 2025]);
    expect([for (final e in rows.first.given) e.id], ['chuseok', 'seol']);
    expect(rows.first.received.single.id, 'got');
    expect(rows.last.given.single.id, 'old');
    expect(rows.last.received, isEmpty);
  });

  test('줄은 유형 순이고 칸 안은 최근 것이 위다', () {
    final ledger = ledgerOf(
      [
        event('b', _birthday, '2026-03-02'),
        event('w1', _wedding, '2024-01-01'),
        event('w2', _wedding, '2025-01-01'),
      ],
      [
        entry('birthday', eventId: 'b', amount: 1),
        entry('old', eventId: 'w1', amount: 1),
        entry('first', eventId: 'w2', amount: 1, createdAt: DateTime(2026, 1)),
        entry('second', eventId: 'w2', amount: 1, createdAt: DateTime(2026, 2)),
      ],
    );
    final rows = compareWith(ledger, 'm');
    expect([for (final r in rows) r.type.id], [_wedding, _birthday]);
    expect(
      [for (final e in rows.first.given) e.id],
      ['second', 'first', 'old'],
    );
  });

  test('반대쪽은 최근 두 건과 나머지 수다', () {
    final ledger = ledgerOf(
      [
        event('a', _birthday, '2024-05-01', owner: EventOwner.me),
        event('b', _birthday, '2026-05-01', owner: EventOwner.me),
        event('c', _birthday, '2025-05-01', owner: EventOwner.me),
        event('w', _wedding, '2026-06-01', owner: EventOwner.me),
      ],
      [
        entry('oldest', eventId: 'a', direction: Direction.received),
        entry('latest', eventId: 'b', direction: Direction.received),
        entry('middle', eventId: 'c', direction: Direction.received),
        entry('wedding', eventId: 'w', direction: Direction.received),
        entry(
          'other',
          eventId: 'b',
          personId: 'j',
          direction: Direction.received,
        ),
        entry('same', eventId: 'b'),
      ],
    );
    Counterpart find({String? exclude}) => counterpartOf(
      ledger,
      personId: 'm',
      direction: Direction.given,
      typeId: _birthday,
      excludeEntryId: exclude,
    );
    final c = find();
    expect((c.recent.length, c.more), (2, 1));
    expect(c.recent.first.id, 'latest');
    expect(
      [for (final e in find(exclude: 'latest').recent) e.id],
      ['middle', 'oldest'],
    );
  });

  test('행사의 주인과 기록을 찾는다', () {
    final ledger = ledgerOf(
      [
        event('theirs', _wedding, '2025-06-13'),
        event('mine', _wedding, '2026-10-18', owner: EventOwner.me),
      ],
      [entry('g', eventId: 'theirs', amount: 1)],
    );
    final [theirs, mine] = ledger.events;
    final g = ledger.entries.single;
    expect(ledger.ownerOf(theirs)?.id, 'm');
    expect(ledger.ownerOf(mine), isNull);
    expect(ledger.personOf(g).id, 'm');
    expect(ledger.typeOf(ledger.eventOf(g)).id, _wedding);
    expect(ledger.entriesOf('theirs'), [g]);
    expect(ledger.entriesOf('mine'), isEmpty);
  });
}

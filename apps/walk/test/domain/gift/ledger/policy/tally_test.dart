import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/ledger/policy/tally.dart';
import 'package:walk/domain/gift/record/entity/direction.dart';

import 'ledger_fixtures.dart';

void main() {
  test('금액 없는 물건은 개수로만 세고 합계에 넣지 않는다', () {
    final t = tallyOf([
      entry('1', amount: 100000),
      entry('2', item: '핸드크림'),
      entry('3', amount: 50000, item: '와인'),
      entry('4', direction: Direction.received, item: '커피'),
    ]);
    expect((t.given.amount, t.given.items, t.given.entries), (150000, 1, 3));
    expect(t.given.singleItem, isNull);
    expect(
      (t.received.amount, t.received.items, t.received.singleItem),
      (0, 1, '커피'),
    );
  });

  test('사람 수는 겹치지 않게 센다', () {
    final t = tallyOf([
      entry('1', amount: 1, personId: 'm'),
      entry('2', amount: 1, personId: 'm'),
      entry('3', amount: 1, personId: 'j'),
    ]);
    expect(t.given.people, 2);
    expect(t.received.isEmpty, isTrue);
  });

  test('금액이 있는 한 건은 물건 이름 대신 금액을 보인다', () {
    final t = tallyOf([entry('1', amount: 50000, item: '와인')]);
    expect(t.given.singleItem, isNull);
  });
}

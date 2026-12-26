import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/policy/event_matching.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';

import 'ledger_fixtures.dart';

const _wedding = BuiltinEventTypes.wedding;
const _funeral = BuiltinEventTypes.funeral;
const _birthday = BuiltinEventTypes.birthday;
const _firstBirthday = BuiltinEventTypes.firstBirthday;
const _holiday = BuiltinEventTypes.holiday;
const _other = BuiltinEventTypes.other;

void main() {
  test('주인은 방향으로 정하고 명절은 주인이 없다', () {
    expect(ownerFor(Direction.given, _wedding), EventOwner.person);
    expect(ownerFor(Direction.received, _wedding), EventOwner.me);
    expect(ownerFor(Direction.given, _holiday), EventOwner.none);
    expect(ownerFor(Direction.received, _holiday), EventOwner.none);
  });

  group('findMatchingEvent', () {
    String? find(
      List<GiftEvent> events,
      String typeId,
      String date, {
      Direction direction = Direction.given,
      String? personId = 'm',
    }) => findMatchingEvent(
      events,
      direction: direction,
      personId: personId,
      typeId: typeId,
      date: CalendarDate.parse(date),
    )?.id;

    test('결혼은 같은 해', () {
      final events = [event('e', _wedding, '2026-01-02')];
      expect(find(events, _wedding, '2026-12-30'), 'e');
    });

    test('돌잔치도 같은 해', () {
      final events = [event('e', _firstBirthday, '2026-01-02')];
      expect(find(events, _firstBirthday, '2026-12-30'), 'e');
      expect(find(events, _firstBirthday, '2025-12-31'), isNull);
    });

    test('해가 다르면 아님', () {
      final events = [event('e', _wedding, '2025-12-31')];
      expect(find(events, _wedding, '2026-01-01'), isNull);
    });

    test('남의 행사는 아님', () {
      final events = [event('e', _wedding, '2026-01-02')];
      expect(find(events, _wedding, '2026-01-02', personId: 'j'), isNull);
    });

    test('받은 것은 내 행사', () {
      final events = [
        event('theirs', _birthday, '2026-05-03'),
        event('mine', _birthday, '2026-05-01', owner: EventOwner.me),
      ];
      expect(
        find(events, _birthday, '2026-05-03', direction: Direction.received),
        'mine',
      );
    });

    test('장례는 앞뒤 31일', () {
      final events = [event('e', _funeral, '2026-01-01')];
      expect(find(events, _funeral, '2026-02-01'), 'e');
      expect(find(events, _funeral, '2026-02-02'), isNull);
      expect(find(events, _funeral, '2025-12-01'), 'e');
      expect(find(events, _funeral, '2025-11-30'), isNull);
    });

    test('명절은 방향 · 사람 무관', () {
      final events = [
        event('e', _holiday, '2026-02-17', owner: EventOwner.none),
      ];
      expect(
        find(
          events,
          _holiday,
          '2026-02-20',
          direction: Direction.received,
          personId: 'j',
        ),
        'e',
      );
    });

    test('기타는 같은 날', () {
      final events = [event('e', _other, '2026-03-01')];
      expect(find(events, _other, '2026-03-01'), 'e');
      expect(find(events, _other, '2026-03-02'), isNull);
    });

    test('사용자 유형은 같은 날', () {
      final events = [event('e', 'type-1', '2026-03-01')];
      expect(find(events, 'type-1', '2026-03-02'), isNull);
    });

    test('가까운 것 먼저', () {
      final events = [
        event('early', _funeral, '2026-01-01'),
        event('late', _funeral, '2026-01-20'),
      ];
      expect(find(events, _funeral, '2026-01-15'), 'late');
    });

    test('거리가 같으면 나중에 만든 것', () {
      final events = [
        event('new', _funeral, '2026-01-01', createdAt: DateTime(2026, 2)),
        event('old', _funeral, '2026-01-21', createdAt: DateTime(2026, 1)),
      ];
      expect(find(events, _funeral, '2026-01-11'), 'new');
      expect(find(events.reversed.toList(), _funeral, '2026-01-11'), 'new');
    });

    test('사람을 안 골랐으면 없다', () {
      final events = [event('e', _wedding, '2026-01-02')];
      expect(find(events, _wedding, '2026-01-02', personId: null), isNull);
    });
  });

  group('choiceAfterChange', () {
    final theirs = event('e', _wedding, '2026-01-02');
    final mine = event('e', _wedding, '2026-01-02', owner: EventOwner.me);
    final date = CalendarDate(2026, 4, 4);
    final created = EventChoice.create(date: date, title: '민수 결혼');
    const existing = EventChoice.existing('e');

    EventChoice after(
      EventChoice current, {
      GiftEvent? currentEvent,
      bool typeOrDirectionChanged = false,
      String? previous = 'm',
      String? next = 'j',
    }) => choiceAfterChange(
      current,
      currentEvent: currentEvent,
      typeOrDirectionChanged: typeOrDirectionChanged,
      previousPersonId: previous,
      personId: next,
    );

    test('유형이나 방향을 바꾸면 그 행사의 날짜로 다시 찾는다', () {
      expect(
        after(existing, currentEvent: mine, typeOrDirectionChanged: true),
        EventChoice.auto(CalendarDate(2026, 1, 2)),
      );
      expect(
        after(created, typeOrDirectionChanged: true, next: 'm'),
        EventChoice.auto(date),
      );
    });

    test('사람을 바꾸면 주인이 바꾸기 전 사람인 행사만 푼다', () {
      expect(
        after(existing, currentEvent: theirs),
        EventChoice.auto(CalendarDate(2026, 1, 2)),
      );
      expect(after(existing, currentEvent: mine), existing);
    });

    // 새 행사는 아직 저장 전이라 화면이 보이는 모습을 currentEvent 로 넘긴다.
    test('새 행사도 주인이 바꾸기 전 사람이면 풀고, 받은 것이면 둔다', () {
      final given = event('new', _wedding, '2026-04-04');
      final received = event(
        'new',
        _wedding,
        '2026-04-04',
        owner: EventOwner.me,
      );
      expect(after(created, currentEvent: given), EventChoice.auto(date));
      expect(after(created, currentEvent: received), created);
    });

    test('처음 사람을 고르거나 같은 사람이면 둔다', () {
      expect(
        after(existing, currentEvent: theirs, previous: null, next: 'm'),
        existing,
      );
      expect(after(existing, currentEvent: theirs, next: 'm'), existing);
    });

    test('자동은 늘 그대로다', () {
      final auto = EventChoice.auto(date);
      expect(
        after(auto, currentEvent: theirs, typeOrDirectionChanged: true),
        auto,
      );
    });
  });
}

import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/gift_event.dart';
import 'package:walk/domain/gift/ledger/entity/ledger.dart';
import 'package:walk/domain/gift/person/entity/person.dart';
import 'package:walk/domain/gift/person/entity/relation.dart';
import 'package:walk/domain/gift/record/entity/direction.dart';

final _stamp = DateTime(2026, 1, 1);

Person person(String id) => Person(
  id: id,
  name: id,
  relation: Relation.other,
  createdAt: _stamp,
  updatedAt: _stamp,
);

GiftEvent event(
  String id,
  String typeId,
  String date, {
  EventOwner owner = EventOwner.person,
  String? ownerPersonId = 'm',
  DateTime? createdAt,
}) => GiftEvent(
  id: id,
  typeId: typeId,
  owner: owner,
  ownerPersonId: owner == EventOwner.person ? ownerPersonId : null,
  occurredOn: CalendarDate.parse(date),
  createdAt: createdAt ?? _stamp,
  updatedAt: _stamp,
);

GiftEntry entry(
  String id, {
  String eventId = 'e',
  String personId = 'm',
  Direction direction = Direction.given,
  int? amount,
  String? item,
  DateTime? createdAt,
}) => GiftEntry(
  id: id,
  eventId: eventId,
  personId: personId,
  direction: direction,
  amount: amount,
  item: item,
  createdAt: createdAt ?? _stamp,
  updatedAt: _stamp,
);

/// 유형은 기본 유형 그대로, 사람은 민수(m) · 지연(j).
Ledger ledgerOf(List<GiftEvent> events, List<GiftEntry> entries) => Ledger(
  people: [person('m'), person('j')],
  types: [
    for (final (i, seed) in BuiltinEventTypes.seeds.indexed)
      EventType(id: seed.id, name: seed.name, isBuiltin: true, sortOrder: i),
  ],
  events: events,
  entries: entries,
);

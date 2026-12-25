import 'package:drift/drift.dart';

import '../../../domain/gift/common/calendar_date.dart';
import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../domain/gift/person/entity/person.dart';
import 'gift_database.dart';

Person personFromRow(PersonRow row) => Person(
  id: row.id,
  name: row.name,
  phone: row.phone,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);

PeopleCompanion personToCompanion(Person person) => PeopleCompanion.insert(
  id: person.id,
  name: person.name,
  phone: Value(person.phone),
  createdAt: person.createdAt,
  updatedAt: person.updatedAt,
);

EventType eventTypeFromRow(EventTypeRow row) => EventType(
  id: row.id,
  name: row.name,
  isBuiltin: row.isBuiltin,
  sortOrder: row.sortOrder,
);

GiftEvent eventFromRow(GiftEventRow row) => GiftEvent(
  id: row.id,
  typeId: row.typeId,
  owner: row.owner,
  ownerPersonId: row.ownerPersonId,
  title: row.title,
  occurredOn: CalendarDate.parse(row.occurredOn),
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);

GiftEventsCompanion eventToCompanion(GiftEvent event) =>
    GiftEventsCompanion.insert(
      id: event.id,
      typeId: event.typeId,
      owner: event.owner,
      ownerPersonId: Value(event.ownerPersonId),
      title: Value(event.title),
      occurredOn: event.occurredOn.toIso(),
      createdAt: event.createdAt,
      updatedAt: event.updatedAt,
    );

GiftEntry entryFromRow(GiftEntryRow row) => GiftEntry(
  id: row.id,
  eventId: row.eventId,
  personId: row.personId,
  direction: row.direction,
  amount: row.amount,
  item: row.item,
  memo: row.memo,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);

GiftEntriesCompanion entryToCompanion(GiftEntry entry) =>
    GiftEntriesCompanion.insert(
      id: entry.id,
      eventId: entry.eventId,
      personId: entry.personId,
      direction: entry.direction,
      amount: Value(entry.amount),
      item: Value(entry.item),
      memo: Value(entry.memo),
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
    );

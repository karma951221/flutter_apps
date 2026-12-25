import 'package:drift/drift.dart';

import '../../../domain/gift/common/calendar_date.dart';
import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../domain/gift/note/entity/note.dart';
import '../../../domain/gift/person/entity/person.dart';
import '../../../domain/gift/record/entity/gift_record.dart';
import '../../../domain/gift/record/entity/record_type.dart';
import 'gift_database.dart';

Person personFromRow(PersonRow row) => Person(
  id: row.id,
  name: row.name,
  phone: row.phone,
  relation: row.relation,
  memo: row.memo,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);

PeopleCompanion personToCompanion(Person person) => PeopleCompanion.insert(
  id: person.id,
  name: person.name,
  phone: Value(person.phone),
  relation: Value(person.relation),
  memo: Value(person.memo),
  createdAt: person.createdAt,
  updatedAt: person.updatedAt,
);

Note noteFromRow(NoteRow row) => Note(
  id: row.id,
  personId: row.personId,
  kind: row.kind,
  body: row.body,
  recordId: row.recordId,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);

RecordType recordTypeFromRow(RecordTypeRow row) => RecordType(
  id: row.id,
  name: row.name,
  isCash: row.isCash,
  isBuiltin: row.isBuiltin,
  sortOrder: row.sortOrder,
  hiddenAt: row.hiddenAt,
);

GiftRecord recordFromRow(GiftRecordRow row) => GiftRecord(
  id: row.id,
  personId: row.personId,
  direction: row.direction,
  typeId: row.typeId,
  title: row.title,
  amount: row.amount,
  occurredOn: CalendarDate.parse(row.occurredOn),
  reason: row.reason,
  memo: row.memo,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
);

GiftRecordsCompanion recordToCompanion(GiftRecord record) =>
    GiftRecordsCompanion.insert(
      id: record.id,
      personId: record.personId,
      direction: record.direction,
      typeId: record.typeId,
      title: Value(record.title),
      amount: Value(record.amount),
      occurredOn: record.occurredOn.toIso(),
      reason: Value(record.reason),
      memo: Value(record.memo),
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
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

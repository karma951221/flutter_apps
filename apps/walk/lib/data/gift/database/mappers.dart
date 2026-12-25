import 'package:drift/drift.dart';

import '../../../domain/gift/common/calendar_date.dart';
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
  relation: person.relation,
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

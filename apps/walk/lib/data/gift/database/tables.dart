import 'package:drift/drift.dart';

import '../../../domain/gift/note/entity/note_kind.dart';
import '../../../domain/gift/occasion/entity/occasion_kind.dart';
import '../../../domain/gift/person/entity/relation.dart';
import '../../../domain/gift/record/entity/direction.dart';

@DataClassName('PersonRow')
class People extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// 맞춘 번호. 비면 null — 빈 글이면 unique 가 번호 없는 둘째 사람을 막는다.
  TextColumn get phone => text().nullable().unique()();
  TextColumn get relation => textEnum<Relation>()();
  TextColumn get memo => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('RecordTypeRow')
class RecordTypes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  BoolColumn get isCash => boolean()();
  BoolColumn get isBuiltin => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer()();
  DateTimeColumn get hiddenAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('GiftRecordRow')
@TableIndex(name: 'gift_records_person_id', columns: {#personId})
@TableIndex(name: 'gift_records_occurred_on', columns: {#occurredOn})
class GiftRecords extends Table {
  TextColumn get id => text()();
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get direction => textEnum<Direction>()();

  /// 기록이 있는 유형은 지울 수 없다.
  TextColumn get typeId =>
      text().references(RecordTypes, #id, onDelete: KeyAction.restrict)();
  TextColumn get title => text().nullable()();

  /// 원. 유형에 따라 필수인지는 표가 알 수 없어 도메인이 확인한다.
  IntColumn get amount =>
      // ignore: recursive_getters — drift 의 check 문법.
      integer().nullable().check(amount.isBiggerThanValue(0))();

  /// 날짜만 담는 `yyyy-MM-dd`.
  TextColumn get occurredOn => text()();
  TextColumn get reason => text().nullable()();
  TextColumn get memo => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('NoteRow')
@TableIndex(name: 'notes_person_id', columns: {#personId})
class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<NoteKind>()();
  TextColumn get body => text()();

  /// 아이디어가 기록이 되면 그 기록. 기록을 지우면 다시 아이디어로 돌아온다.
  TextColumn get recordId => text().nullable().unique().references(
    GiftRecords,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
    "CHECK (record_id IS NULL OR kind = 'idea')",
  ];
}

@DataClassName('OccasionRow')
@TableIndex(name: 'occasions_person_id', columns: {#personId})
@TableIndex.sql(
  "CREATE UNIQUE INDEX occasions_one_birthday ON occasions (person_id) WHERE kind = 'birthday'",
)
class Occasions extends Table {
  TextColumn get id => text()();
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<OccasionKind>()();
  TextColumn get title => text().nullable()();
  // ignore: recursive_getters — drift 의 check 문법.
  IntColumn get month => integer().check(month.isBetweenValues(1, 12))();
  // ignore: recursive_getters — drift 의 check 문법.
  IntColumn get day => integer().check(day.isBetweenValues(1, 31))();

  /// 알면 적는다. 몇 번째인지 보일 때 쓴다.
  IntColumn get year => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

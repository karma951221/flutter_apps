import 'package:drift/drift.dart';

import '../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../domain/gift/ledger/entity/direction.dart';

@DataClassName('PersonRow')
class People extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// 맞춘 번호. 비면 null — 빈 글이면 unique 가 번호 없는 둘째 사람을 막는다.
  TextColumn get phone => text().nullable().unique()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('EventTypeRow')
class EventTypes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  BoolColumn get isBuiltin => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('GiftEventRow')
@TableIndex(name: 'events_type_id', columns: {#typeId})
@TableIndex(name: 'events_occurred_on', columns: {#occurredOn})
class GiftEvents extends Table {
  TextColumn get id => text()();

  /// 행사가 있는 유형은 지울 수 없다.
  TextColumn get typeId =>
      text().references(EventTypes, #id, onDelete: KeyAction.restrict)();

  /// 주인을 지워 [ownerPersonId] 가 비어도 내 행사로 바뀌지 않게 따로 둔다.
  TextColumn get owner => textEnum<EventOwner>()();
  TextColumn get ownerPersonId =>
      text().nullable().references(People, #id, onDelete: KeyAction.setNull)();

  /// 비면 자동으로 만든 행사다. 마지막 기록과 함께 지운다.
  TextColumn get title => text().nullable()();

  /// 날짜만 담는 `yyyy-MM-dd`.
  TextColumn get occurredOn => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  String get tableName => 'events';

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('GiftEntryRow')
@TableIndex(name: 'entries_event_id', columns: {#eventId})
@TableIndex(name: 'entries_person_id', columns: {#personId})
class GiftEntries extends Table {
  TextColumn get id => text()();
  TextColumn get eventId =>
      text().references(GiftEvents, #id, onDelete: KeyAction.cascade)();
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get direction => textEnum<Direction>()();

  /// 원.
  IntColumn get amount =>
      // ignore: recursive_getters — drift 의 check 문법.
      integer().nullable().check(amount.isBiggerThanValue(0))();
  TextColumn get item => text().nullable()();
  TextColumn get memo => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  String get tableName => 'entries';

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => const [
    'CHECK (amount IS NOT NULL OR item IS NOT NULL)',
  ];
}

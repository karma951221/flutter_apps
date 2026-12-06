import 'package:drift/drift.dart';

/// 분류. 기본 분류의 이름은 빈 문자열 — 표시 때 l10n 문구로 바꾼다.
@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get color => integer()();
  BoolColumn get visible => boolean().withDefault(const Constant(true))();
  IntColumn get sort => integer()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 시각 열은 벽시계 글(`yyyy-MM-ddTHH:mm`, 종일은 `yyyy-MM-dd`)이다.
@DataClassName('EventRow')
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text()();
  TextColumn get title => text()();
  TextColumn get note => text()();
  TextColumn get place => text()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  BoolColumn get allDay => boolean()();
  TextColumn get startAt => text()();
  TextColumn get endAt => text()();
  TextColumn get rule => text().nullable()();
  TextColumn get reminders => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 따로 둔 회차. 내용 열은 `cancelled` 면 비운다.
@DataClassName('ExceptionRow')
class Exceptions extends Table {
  TextColumn get eventId => text()();
  TextColumn get occurrenceDay => text()();
  BoolColumn get cancelled => boolean()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get place => text().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  BoolColumn get allDay => boolean().nullable()();
  TextColumn get startAt => text().nullable()();
  TextColumn get endAt => text().nullable()();
  TextColumn get reminders => text().nullable()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {eventId, occurrenceDay};
}

/// 할 일(스키마 2). 날짜 · 시각은 벽시계 글 — [due] 는 `yyyy-MM-dd`, 나머지는 `yyyy-MM-ddTHH:mm`.
@DataClassName('TodoRow')
class Todos extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get note => text()();
  TextColumn get due => text().nullable()();
  TextColumn get doneAt => text().nullable()();
  IntColumn get sort => integer()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

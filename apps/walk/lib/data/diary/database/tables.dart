import 'package:drift/drift.dart';

import '../../../domain/diary/entity/entry_media.dart';
import '../../../domain/diary/entity/story.dart';

@DataClassName('StoryRow')
class Stories extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get status => textEnum<StoryStatus>()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get coverMediaId => text().nullable()();
  DateTimeColumn get lastPostedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// 스키마 2(2026-12-16). AI 가 같은 날 기록을 묶어 만든 스토리면 true. null 은 false 로 읽는다 —
  /// 스키마 1 의 행 · 예전 백업에는 이 열이 없어 null 로 남는다.
  BoolColumn get autoCreated => boolean().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PlaceRow')
class Places extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 일기 장소 묶음(스펙 2026-12-17, 스키마 3). 기록이 [Entries.spotId] 로 가리킨다.
@DataClassName('SpotRow')
class Spots extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get anchorLat => real()();
  RealColumn get anchorLng => real()();
  RealColumn get radiusM => real()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('TagRow')
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('EntryRow')
@TableIndex(name: 'entries_story_occurred', columns: {#storyId, #occurredAt})
@TableIndex(name: 'entries_deleted_at', columns: {#deletedAt})
@TableIndex(name: 'entries_spot', columns: {#spotId})
class Entries extends Table {
  TextColumn get id => text()();
  TextColumn get storyId => text().references(Stories, #id)();
  TextColumn get body => text()();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get placeId =>
      text().nullable().references(Places, #id, onDelete: KeyAction.setNull)();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();

  /// 자세한 주소(스키마 3). 보여 주는 이름은 [placeId] 의 places 행.
  TextColumn get addressDetail => text().nullable()();

  /// 장소 묶음(스키마 3). 장소가 지워지면 null.
  TextColumn get spotId =>
      text().nullable().references(Spots, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('MediaRow')
@TableIndex(name: 'media_entry_sort', columns: {#entryId, #sortOrder})
class Media extends Table {
  TextColumn get id => text()();
  TextColumn get entryId =>
      text().references(Entries, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<MediaKind>()();
  TextColumn get path => text()();
  TextColumn get thumbPath => text().nullable()();
  IntColumn get sortOrder => integer()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get bytes => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('EntryTagRow')
@TableIndex(name: 'entry_tags_tag', columns: {#tagId})
class EntryTags extends Table {
  TextColumn get entryId =>
      text().references(Entries, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {entryId, tagId};
}

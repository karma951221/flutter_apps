import 'package:drift/drift.dart';

/// 번역 한 건(설계 §7). 시각은 UTC ISO-8601 글, 영역은 `l,t,r,b`(0~1).
@DataClassName('TranslationRow')
class Translations extends Table {
  TextColumn get id => text()();

  /// 여러 장을 한 건으로 묶을 여지(D2). v1 은 늘 null.
  TextColumn get groupId => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get photoPath => text()();
  TextColumn get rect => text()();
  TextColumn get targetLang => text()();
  TextColumn get model => text()();

  /// `TranslationStatus` 이름.
  TextColumn get status => text()();
  TextColumn get srcLang => text().nullable()();

  /// `TranslationKind` 이름.
  TextColumn get kind => text().nullable()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get currency => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get conversationId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 번역 결과 한 줄. [type] 은 `item` · `text` · `section`.
@DataClassName('TranslationLineRow')
class TranslationLines extends Table {
  TextColumn get translationId => text()();
  IntColumn get seq => integer()();
  TextColumn get type => text()();
  TextColumn get orig => text()();
  TextColumn get tr => text()();
  TextColumn get reading => text().withDefault(const Constant(''))();
  TextColumn get desc => text().withDefault(const Constant(''))();
  TextColumn get price => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {translationId, seq};
}

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/chat/chat_usage_log.dart';
import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/chat/entity/wiki_note_kind.dart';

/// 인용한 일기 id 목록을 JSON 배열 글로 둔다.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<Object?>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

@DataClassName('ConversationRow')
class Conversations extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  BoolColumn get titleEdited => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// 자동 기억이 정리를 마친 마지막 턴 seq(v4). 새 대화는 0 으로 만든다. null 은 v4 전에
  /// 있던 대화(또는 그런 백업에서 돌아온 대화) — 자동 기억이 돌아보지 않는다.
  IntColumn get memorizedSeq => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ChatTurnRow')
class ChatTurns extends Table {
  TextColumn get conversationId =>
      text().references(Conversations, #id, onDelete: KeyAction.cascade)();
  IntColumn get seq => integer()();
  TextColumn get question => text()();
  TextColumn get answer => text()();
  TextColumn get citedEntryIds => text().map(const StringListConverter())();
  BoolColumn get stopped => boolean().withDefault(const Constant(false))();
  TextColumn get vendor => textEnum<ChatVendor>()();
  TextColumn get model => text()();
  DateTimeColumn get askedAt => dateTime()();

  /// 첨부 ref(이름 · 종류 · 작업 폴더 경로) JSON 배열. 본문은 두지 않는다.
  TextColumn get attachments => text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {conversationId, seq};
}

/// 요청(도구 라운드) 하나의 토큰 사용량. 쓰기 · 읽기는 Task 2.
@DataClassName('ChatUsageRow')
@TableIndex(name: 'chat_usage_at', columns: {#at})
class ChatUsageRows extends Table {
  @override
  String get tableName => 'chat_usage';

  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  TextColumn get questionKey => text()();
  TextColumn get vendor => textEnum<ChatVendor>()();
  TextColumn get model => text()();
  BoolColumn get fastMode => boolean().withDefault(const Constant(false))();
  TextColumn get purpose => textEnum<ChatUsagePurpose>()();
  IntColumn get round => integer()();
  BoolColumn get temporary => boolean()();
  IntColumn get inputTokens => integer()();
  IntColumn get outputTokens => integer()();
  IntColumn get cacheReadTokens => integer()();
  IntColumn get cacheWriteTokens => integer()();
  IntColumn get reasoningTokens => integer().nullable()();
  IntColumn get wikiIndexNotes => integer().withDefault(const Constant(0))();
  IntColumn get wikiIndexChars => integer().withDefault(const Constant(0))();
  IntColumn get readWikiCalls => integer().withDefault(const Constant(0))();
}

/// 위키 메모(D5). id 는 모델에게 보이는 짧은 정수. 출처 대화를 지우면 출처만 null.
@DataClassName('WikiNoteRow')
@TableIndex(name: 'wiki_notes_updated_at', columns: {#updatedAt})
class WikiNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  TextColumn get body => text()();
  TextColumn get sourceConversationId => text().nullable().references(
    Conversations,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// 대화 자동 기억이 만든 메모(v4). null 은 false — 예전 백업에는 열이 없다.
  BoolColumn get autoMemory => boolean().nullable()();

  /// 메모 종류(v5). null 은 보통 메모 — 예전 백업에는 열이 없다. '내 취향' 프로필([WikiNoteKind.tasteProfile])은
  /// 하나만 두고 목록 맨 위에 고정한다.
  TextColumn get kind => textEnum<WikiNoteKind>().nullable()();
}

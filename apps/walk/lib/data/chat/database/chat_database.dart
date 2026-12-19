import 'package:drift/drift.dart';

import '../../../domain/chat/chat_usage_log.dart';
import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/chat/persona/answer_feedback.dart';
import '../../../domain/chat/persona/persona_trait.dart';
import '../../../domain/chat/entity/wiki_note_kind.dart';
import 'chat_tables.dart';

part 'chat_database.g.dart';

@DriftDatabase(
  tables: [Conversations, ChatTurns, ChatUsageRows, WikiNotes, PersonaTraits],
)
class ChatDatabase extends _$ChatDatabase {
  ChatDatabase(super.e);

  /// 1: conversations · chat_turns · chat_usage. 2(위키 단계): wiki_notes 를 더한다.
  /// 3(첨부): chat_turns.attachments(첨부 ref JSON)를 더한다.
  /// 4(자동 기억): conversations.memorized_seq · wiki_notes.auto_memory 를 더한다(둘 다 null 허용 —
  /// 예전 대화는 null 로 남아 자동 기억이 돌아보지 않는다).
  /// 5(취향 프로필): wiki_notes.kind 를 더한다(null 허용 — 보통 메모, 예전 백업에는 열이 없다).
  /// 6("AI가 아는 나"): conversations.persona_seq · chat_turns 의 평가 열 다섯 · persona_traits 를 더한다.
  /// 있던 대화의 persona_seq 는 0 — 지난 대화에서도 배운다.
  /// drift_schemas/chat/ 에 버전마다 덤프를 두고, 그 덤프에서 만든
  /// test/data/chat/database/generated/ 의 도우미로 migration 테스트를 한다.
  ///
  /// 덤프 만들기: 저장소 lock 의 drift_dev 2.34.0 은 drift 2.34.4 와 컴파일이 안 되고
  /// (`dart run drift_dev schema dump` 실패), 새 drift_dev 는 analyzer ≥13 이 필요해
  /// freezed 3.2.5(analyzer <11)와 함께 못 올린다. 그래서 drift · drift_dev 를 2.34.0 으로
  /// 고정한 임시 패키지에 이 파일 · chat_tables.dart · chat_database.g.dart ·
  /// domain/chat/{chat_vendor,chat_usage_log(.freezed),entity/wiki_note_kind}.dart ·
  /// domain/chat/persona/{answer_feedback,persona_trait}(.freezed).dart · apps/walk/build.yaml 을 같은
  /// 경로로 복사한 뒤 거기서
  /// `dart run drift_dev schema dump lib/data/chat/database/chat_database.dart drift_schemas/chat/`
  /// 를 돌려 나온 JSON 을 apps/walk/drift_schemas/chat/ 에 둔다. 결과의
  /// `store_date_time_values_as_text` 가 true(날짜 열 TEXT)인지 확인한다.
  /// 같은 임시 패키지에서
  /// `dart run drift_dev schema generate --data-classes --companions drift_schemas/chat/ test/data/chat/database/generated/`
  /// 로 도우미(schema.dart · schema_vN.dart)를 만들어 옮긴다. 도우미는 drift 2.34.4 와
  /// 컴파일되지만 drift_dev 의 SchemaVerifier(api/migrations_native.dart)는 안 되어서,
  /// migration 테스트는 도우미로 옛 DB 를 만들고 PRAGMA 로 스키마를 비교한다.
  /// (임시 패키지에서는 SchemaVerifier.migrateAndValidate 로도 한 번 확인한다.)
  @override
  int get schemaVersion => 6;

  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // 둘 사이에서 앱이 죽어도 반쯤 올라간 채로 남지 않게 한 트랜잭션.
        await transaction(() async {
          await m.createTable(wikiNotes);
          await m.createIndex(wikiNotesUpdatedAt);
        });
      }
      if (from < 3) {
        await m.addColumn(chatTurns, chatTurns.attachments);
      }
      if (from < 4) {
        await transaction(() async {
          await m.addColumn(conversations, conversations.memorizedSeq);
          // from < 2 면 위에서 지금 모양(이 열 포함)으로 만들었다.
          if (from >= 2) await m.addColumn(wikiNotes, wikiNotes.autoMemory);
        });
      }
      // from < 2 면 위에서 지금 모양(이 열 포함)으로 만들었다.
      if (from >= 2 && from < 5) {
        await m.addColumn(wikiNotes, wikiNotes.kind);
      }
      if (from < 6) {
        await transaction(() async {
          await m.addColumn(conversations, conversations.personaSeq);
          await m.addColumn(chatTurns, chatTurns.rating);
          await m.addColumn(chatTurns, chatTurns.dislikeReasons);
          await m.addColumn(chatTurns, chatTurns.feedbackNote);
          await m.addColumn(chatTurns, chatTurns.ratedAt);
          await m.addColumn(chatTurns, chatTurns.learnedRating);
          await m.createTable(personaTraits);
          await customStatement('UPDATE conversations SET persona_seq = 0');
        });
      }
    },
    // 꺼져 있으면 대화를 지울 때 턴이 cascade 로 지워지지 않는다.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

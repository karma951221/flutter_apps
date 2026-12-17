import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/chat/chat_usage_log.dart';
import '../../../domain/chat/entity/chat_usage_summary.dart';
import '../../../domain/chat/repository/chat_usage_repository.dart';
import 'chat_database.dart';

/// ChatUsageRecord 한 건 = chat_usage 한 행. 내용 · 대화 id 는 담지 않는다.
@LazySingleton(as: ChatUsageLog)
class DriftChatUsageLog implements ChatUsageLog {
  DriftChatUsageLog(this._db);

  final ChatDatabase _db;

  @override
  Future<void> record(ChatUsageRecord r) async {
    await _db
        .into(_db.chatUsageRows)
        .insert(
          ChatUsageRowsCompanion.insert(
            at: r.at,
            questionKey: r.questionKey,
            vendor: r.vendor,
            model: r.model,
            fastMode: Value(r.fastMode),
            purpose: r.purpose,
            round: r.round,
            temporary: r.temporary,
            inputTokens: r.inputTokens,
            outputTokens: r.outputTokens,
            cacheReadTokens: r.cacheReadTokens,
            cacheWriteTokens: r.cacheWriteTokens,
            reasoningTokens: Value(r.reasoningTokens),
            wikiIndexNotes: Value(r.wikiIndexNotes),
            wikiIndexChars: Value(r.wikiIndexChars),
            readWikiCalls: Value(r.readWikiCalls),
          ),
        );
  }
}

@LazySingleton(as: ChatUsageRepository)
class DriftChatUsageRepository implements ChatUsageRepository {
  DriftChatUsageRepository(this._db);

  final ChatDatabase _db;

  @override
  Future<List<ChatUsageDailyRow>> daily(DateTime from, DateTime to) async {
    final u = _db.chatUsageRows;
    // 저장값은 시간대 오프셋이 붙은 ISO 글이다. SQLite DATE(at, 'localtime') 로 기기 시간대의
    // 달력 날짜를 얻는다 — 시각 하나하나를 바꾸므로 서머타임 경계에서도 날짜가 어긋나지 않는다.
    final day = u.at.modify(const DateTimeModifier.localTime()).date;
    final requests = u.id.count();
    final input = u.inputTokens.sum();
    final output = u.outputTokens.sum();
    final cacheRead = u.cacheReadTokens.sum();
    final cacheWrite = u.cacheWriteTokens.sum();
    final rows =
        await (_db.selectOnly(u)
              ..addColumns([
                day,
                u.vendor,
                u.model,
                u.purpose,
                u.fastMode,
                requests,
                input,
                output,
                cacheRead,
                cacheWrite,
              ])
              ..where(
                u.at.isBiggerOrEqualValue(from) & u.at.isSmallerThanValue(to),
              )
              ..groupBy([day, u.vendor, u.model, u.purpose, u.fastMode]))
            .get();
    return [
      for (final r in rows)
        ChatUsageDailyRow(
          date: _parseDay(r.read(day)!),
          vendor: u.vendor.converter.fromSql(r.read(u.vendor)!),
          model: r.read(u.model)!,
          purpose: u.purpose.converter.fromSql(r.read(u.purpose)!),
          fastMode: r.read(u.fastMode) ?? false,
          requests: r.read(requests) ?? 0,
          inputTokens: r.read(input) ?? 0,
          outputTokens: r.read(output) ?? 0,
          cacheReadTokens: r.read(cacheRead) ?? 0,
          cacheWriteTokens: r.read(cacheWrite) ?? 0,
        ),
    ];
  }

  /// `YYYY-MM-DD` → 그날 로컬 자정.
  static DateTime _parseDay(String text) {
    final parts = text.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  @override
  Future<ChatUsageWikiStats> wikiStats(DateTime from, DateTime to) {
    final u = _db.chatUsageRows;
    return _wikiStats(
      u.at.isBiggerOrEqualValue(from) & u.at.isSmallerThanValue(to),
    );
  }

  /// 일반 대화(chat · 임시 아님) 질문별로 묶어 1라운드 색인 값과 read_wiki 여부를 모은다.
  Future<ChatUsageWikiStats> _wikiStats(Expression<bool> inRange) async {
    final u = _db.chatUsageRows;
    final isFirst = u.round.equals(1);
    final notes = u.wikiIndexNotes.sum(filter: isFirst);
    final chars = u.wikiIndexChars.sum(filter: isFirst);
    final reads = u.readWikiCalls.sum();
    final perQuestion =
        await (_db.selectOnly(u)
              ..addColumns([u.questionKey, notes, chars, reads])
              ..where(
                inRange &
                    u.purpose.equalsValue(ChatUsagePurpose.chat) &
                    u.temporary.equals(false),
              )
              ..groupBy([u.questionKey]))
            .get();
    final questions = perQuestion.length;
    if (questions == 0) return ChatUsageWikiStats.empty;
    var totalNotes = 0;
    var totalChars = 0;
    var withRead = 0;
    for (final r in perQuestion) {
      totalNotes += r.read(notes) ?? 0;
      totalChars += r.read(chars) ?? 0;
      if ((r.read(reads) ?? 0) >= 1) withRead++;
    }
    return ChatUsageWikiStats(
      questions: questions,
      avgIndexNotes: totalNotes / questions,
      avgIndexChars: totalChars / questions,
      questionsWithReadWiki: withRead,
    );
  }

  @override
  Future<int> deleteOlderThan(DateTime cutoff) => (_db.delete(
    _db.chatUsageRows,
  )..where((u) => u.at.isSmallerThanValue(cutoff))).go();

  @override
  Future<void> deleteAll() => _db.delete(_db.chatUsageRows).go();
}

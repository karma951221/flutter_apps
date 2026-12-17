import 'package:walk/domain/chat/chat_history_settings.dart';
import 'package:walk/domain/chat/entity/chat_usage_summary.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';
import 'package:walk/domain/chat/repository/chat_usage_repository.dart';

/// 메모리 위의 대화 보관 기간 · 색인 크기 · 내 기록 참고. [failSet] 이면 set 들이 던진다.
class FakeChatHistorySettings implements ChatHistorySettings {
  FakeChatHistorySettings([this.retention = ChatRetention.fallback]);

  @override
  ChatRetention retention;

  @override
  WikiIndexSize wikiIndexSize = WikiIndexSize.fallback;

  @override
  bool useRecords = true;

  bool failSet = false;

  @override
  Future<void> setRetention(ChatRetention value) async {
    if (failSet) throw StateError('prefs');
    retention = value;
  }

  @override
  Future<void> setWikiIndexSize(WikiIndexSize value) async {
    if (failSet) throw StateError('prefs');
    wikiIndexSize = value;
  }

  @override
  Future<void> setUseRecords(bool value) async {
    if (failSet) throw StateError('prefs');
    useRecords = value;
  }
}

/// 대화 수와 모두 지우기만 쓰는 대화 저장소. [failDeleteAll] 이면 모두 지우기가,
/// [failCount] 면 대화 수 읽기가 던진다.
class FakeChatHistoryCount implements ChatHistoryRepository {
  FakeChatHistoryCount([this.stored = 0]);

  int stored;
  bool failDeleteAll = false;
  bool failCount = false;
  int deleteAllCalls = 0;

  @override
  Future<int> count() async {
    if (failCount) throw StateError('count failed');
    return stored;
  }

  @override
  Future<int> deleteAll() async {
    deleteAllCalls++;
    if (failDeleteAll) throw StateError('delete failed');
    final n = stored;
    stored = 0;
    return n;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 하루 묶음 [rows] 중 [from, to) 를 돌려준다. 위키 숫자는 [wiki].
class FakeChatUsageRepository implements ChatUsageRepository {
  FakeChatUsageRepository([List<ChatUsageDailyRow>? rows]) : rows = [...?rows];

  final List<ChatUsageDailyRow> rows;
  ChatUsageWikiStats wiki = ChatUsageWikiStats.empty;
  final List<(DateTime, DateTime)> reads = [];
  final List<(DateTime, DateTime)> wikiReads = [];
  int deleteAllCalls = 0;
  bool failDeleteAll = false;
  bool failDaily = false;

  @override
  Future<List<ChatUsageDailyRow>> daily(DateTime from, DateTime to) async {
    reads.add((from, to));
    if (failDaily) throw StateError('read failed');
    return [
      for (final r in rows)
        if (!r.date.isBefore(from) && r.date.isBefore(to)) r,
    ];
  }

  @override
  Future<ChatUsageWikiStats> wikiStats(DateTime from, DateTime to) async {
    wikiReads.add((from, to));
    return wiki;
  }

  @override
  Future<void> deleteAll() async {
    deleteAllCalls++;
    if (failDeleteAll) throw StateError('clear failed');
    rows.clear();
  }

  @override
  Future<int> deleteOlderThan(DateTime cutoff) async => 0;
}

import 'package:walk/domain/chat/memory/chat_memory_settings.dart';
import 'package:walk/domain/chat/memory/chat_memory_store.dart';
import 'package:walk/domain/chat/memory/memory_schedule.dart';

/// 메모리 자동 기억 설정.
class FakeChatMemorySettings implements ChatMemorySettings {
  FakeChatMemorySettings({
    this.autoMemory = true,
    this.diaryMemory = true,
    this.tasteProfile = true,
  });

  @override
  bool autoMemory;

  @override
  bool diaryMemory;

  @override
  bool tasteProfile;

  @override
  Future<void> setDiaryMemory(bool value) async => diaryMemory = value;

  @override
  Future<void> setTasteProfile(bool value) async => tasteProfile = value;

  final List<String> forgotten = [];

  @override
  Future<void> setAutoMemory(bool value) async => autoMemory = value;

  @override
  List<String> get forgottenTitles => List.unmodifiable(forgotten);

  @override
  Future<void> forget(String title) async {
    final key = memoryTitleKey(title);
    forgotten
      ..remove(key)
      ..add(key);
  }

  @override
  Future<void> clearForgotten() async => forgotten.clear();
}

/// 메모리 저장 대화 표시 · 찾기. [memorized] 는 대화 id → 정리한 seq(null 이면 자동 기억 전 대화).
/// [lastSeq] 는 대화 id → 마지막 턴 seq. [hits] 는 searchTurns 가 그대로 돌려준다.
class FakeChatMemoryStore implements ChatMemoryStore {
  final Map<String, int?> memorized = {};
  final Map<String, int> lastSeq = {};
  List<ChatSearchHit> hits = const [];
  final List<({List<String> terms, DateTime? from, DateTime? to})> searches =
      [];
  int markAllCalls = 0;

  @override
  Future<List<MemoryBacklog>> backlog({required int limit}) async => [
    for (final MapEntry(:key, :value) in memorized.entries)
      if (value != null && (lastSeq[key] ?? 0) > value)
        (conversationId: key, memorizedSeq: value, lastSeq: lastSeq[key]!),
  ].take(limit).toList();

  @override
  Future<void> markMemorized(String conversationId, int seq) async {
    if (memorized.containsKey(conversationId)) memorized[conversationId] = seq;
  }

  @override
  Future<void> markAllMemorized() async {
    markAllCalls++;
    for (final id in memorized.keys.toList()) {
      memorized[id] = lastSeq[id] ?? 0;
    }
  }

  @override
  Future<List<ChatSearchHit>> searchTurns({
    required List<String> terms,
    DateTime? from,
    DateTime? to,
    required int limit,
  }) async {
    searches.add((terms: terms, from: from, to: to));
    return hits.take(limit).toList();
  }
}

/// 메모리 정리 시각 · 위치.
class FakeMemorySchedule implements MemorySchedule {
  @override
  DateTime? diaryTriedAt;

  @override
  DateTime? diaryWatermark;

  @override
  DateTime? tasteTriedAt;

  @override
  Future<void> setDiaryTriedAt(DateTime at) async => diaryTriedAt = at;

  @override
  Future<void> setDiaryWatermark(DateTime at) async => diaryWatermark = at;

  @override
  Future<void> setTasteTriedAt(DateTime? at) async => tasteTriedAt = at;
}

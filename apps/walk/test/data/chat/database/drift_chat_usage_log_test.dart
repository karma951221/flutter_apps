import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/chat/database/chat_database.dart';
import 'package:walk/data/chat/database/drift_chat_usage_log.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';

ChatUsageRecord _rec({
  DateTime? at,
  String key = 'q1',
  ChatVendor vendor = ChatVendor.anthropic,
  String model = 'opus',
  ChatUsagePurpose purpose = ChatUsagePurpose.chat,
  int round = 1,
  bool temporary = false,
  int input = 10,
  int output = 5,
  int cacheRead = 2,
  int? reasoning,
  int indexNotes = 0,
  int indexChars = 0,
  int readWiki = 0,
}) => ChatUsageRecord(
  at: at ?? DateTime(2026, 10, 15, 12),
  questionKey: key,
  vendor: vendor,
  model: model,
  fastMode: false,
  purpose: purpose,
  round: round,
  temporary: temporary,
  inputTokens: input,
  outputTokens: output,
  cacheReadTokens: cacheRead,
  cacheWriteTokens: 1,
  reasoningTokens: reasoning,
  wikiIndexNotes: indexNotes,
  wikiIndexChars: indexChars,
  readWikiCalls: readWiki,
);

void main() {
  late ChatDatabase db;
  late DriftChatUsageLog log;
  late DriftChatUsageRepository repo;

  setUp(() {
    db = ChatDatabase(NativeDatabase.memory());
    log = DriftChatUsageLog(db);
    repo = DriftChatUsageRepository(db);
  });
  tearDown(() => db.close());

  test('record 는 필드를 빠짐없이 한 행으로 쓴다', () async {
    final a = ChatUsageRecord(
      at: DateTime(2026, 10, 15, 12, 30),
      questionKey: 'k',
      vendor: ChatVendor.openai,
      model: 'gpt',
      fastMode: true,
      purpose: ChatUsagePurpose.wikiDistill,
      round: 3,
      temporary: true,
      inputTokens: 11,
      outputTokens: 22,
      cacheReadTokens: 33,
      cacheWriteTokens: 44,
      reasoningTokens: 55,
      wikiIndexNotes: 6,
      wikiIndexChars: 77,
      readWikiCalls: 8,
    );
    await log.record(a);
    await log.record(_rec(key: 'k2'));
    final rows = await db.select(db.chatUsageRows).get();
    expect(rows, hasLength(2));
    final r = rows.first;
    expect(r.at, a.at);
    expect(r.questionKey, 'k');
    expect(r.vendor, ChatVendor.openai);
    expect(r.model, 'gpt');
    expect(r.fastMode, isTrue);
    expect(r.purpose, ChatUsagePurpose.wikiDistill);
    expect(r.round, 3);
    expect(r.temporary, isTrue);
    expect(r.inputTokens, 11);
    expect(r.outputTokens, 22);
    expect(r.cacheReadTokens, 33);
    expect(r.cacheWriteTokens, 44);
    expect(r.reasoningTokens, 55);
    expect(r.wikiIndexNotes, 6);
    expect(r.wikiIndexChars, 77);
    expect(r.readWikiCalls, 8);
    expect(rows.last.reasoningTokens, isNull);
  });

  final oct = (DateTime(2026, 10), DateTime(2026, 11));

  test('daily 는 [from, to) 만 센다 — 앞뒤 경계', () async {
    await log.record(
      _rec(key: 'before', at: DateTime(2026, 9, 30, 23, 59, 59)),
    );
    await log.record(_rec(key: 'first', at: DateTime(2026, 10, 1)));
    await log.record(_rec(key: 'last', at: DateTime(2026, 10, 31, 23, 59, 59)));
    await log.record(_rec(key: 'next', at: DateTime(2026, 11, 1)));
    final rows = await repo.daily(oct.$1, oct.$2);
    expect(rows.map((r) => r.date).toSet(), {
      DateTime(2026, 10, 1),
      DateTime(2026, 10, 31),
    });
    expect(rows.fold(0, (a, r) => a + r.requests), 2);
  });

  test('daily 는 로컬 날짜로 묶는다 — 자정 직전 · 직후는 다른 날', () async {
    await log.record(_rec(key: 'a', at: DateTime(2026, 10, 14, 23, 59)));
    await log.record(_rec(key: 'b', at: DateTime(2026, 10, 15, 0, 0, 1)));
    await log.record(_rec(key: 'c', at: DateTime(2026, 10, 15, 23, 30)));
    final rows = await repo.daily(oct.$1, oct.$2);
    final byDay = {for (final r in rows) r.date: r.requests};
    expect(byDay, {DateTime(2026, 10, 14): 1, DateTime(2026, 10, 15): 2});
  });

  test('daily 는 날짜 · 벤더 · 모델 · 쓰임 · 빠른 출력으로 묶어 토큰을 더한다', () async {
    for (var i = 1; i <= 3; i++) {
      await log.record(_rec(key: 'a', round: i, input: 100, output: 7));
    }
    await log.record(
      _rec(key: 'b', vendor: ChatVendor.openai, model: 'gpt', input: 300),
    );
    await log.record(
      _rec(key: 'w', purpose: ChatUsagePurpose.wikiDistill, input: 50),
    );
    await log.record(
      ChatUsageRecord(
        at: DateTime(2026, 10, 15, 13),
        questionKey: 'f',
        vendor: ChatVendor.anthropic,
        model: 'opus',
        fastMode: true,
        purpose: ChatUsagePurpose.chat,
        round: 1,
        temporary: false,
        inputTokens: 1,
        outputTokens: 1,
        cacheReadTokens: 0,
        cacheWriteTokens: 0,
      ),
    );
    final rows = await repo.daily(oct.$1, oct.$2);
    expect(rows, hasLength(4));
    final chat = rows.singleWhere(
      (r) =>
          r.model == 'opus' &&
          r.purpose == ChatUsagePurpose.chat &&
          !r.fastMode,
    );
    expect(chat.requests, 3);
    expect(chat.inputTokens, 300);
    expect(chat.outputTokens, 21);
    expect(chat.cacheReadTokens, 6);
    expect(chat.cacheWriteTokens, 3);
    expect(chat.date, DateTime(2026, 10, 15));
    final fast = rows.singleWhere((r) => r.fastMode);
    expect(fast.requests, 1);
    final gpt = rows.singleWhere((r) => r.vendor == ChatVendor.openai);
    expect(gpt.model, 'gpt');
    expect(gpt.inputTokens, 300);
    expect(
      rows
          .singleWhere((r) => r.purpose == ChatUsagePurpose.wikiDistill)
          .inputTokens,
      50,
    );
  });

  test('임시 대화 행도 daily 에 들어간다', () async {
    await log.record(_rec(key: 't', temporary: true, input: 7));
    final rows = await repo.daily(oct.$1, oct.$2);
    expect(rows.single.inputTokens, 7);
  });

  test('빈 범위는 빈 목록', () async {
    expect(await repo.daily(DateTime(2026, 3), DateTime(2026, 4)), isEmpty);
  });

  test('deleteOlderThan 은 기준 전만 지우고 수를 돌려준다', () async {
    await log.record(_rec(key: 'old1', at: DateTime(2026, 8, 1)));
    await log.record(_rec(key: 'old2', at: DateTime(2026, 9, 1)));
    await log.record(_rec(key: 'edge', at: DateTime(2026, 10, 1)));
    final n = await repo.deleteOlderThan(DateTime(2026, 10, 1));
    expect(n, 2);
    expect(await db.select(db.chatUsageRows).get(), hasLength(1));
  });

  test('deleteAll 은 대화를 지우지 않는다', () async {
    await db
        .into(db.conversations)
        .insert(
          ConversationsCompanion.insert(
            id: 'c1',
            title: 't',
            createdAt: DateTime(2026, 10, 1),
            updatedAt: DateTime(2026, 10, 1),
          ),
        );
    await log.record(_rec());
    await repo.deleteAll();
    expect(await db.select(db.chatUsageRows).get(), isEmpty);
    expect(await db.select(db.conversations).get(), hasLength(1));
  });
  group('위키 숫자', () {
    test('질문별 1라운드 색인 값의 평균, read_wiki 를 한 번이라도 부른 질문 수', () async {
      // a: 1라운드 10개 · 400자, 2라운드에서 read_wiki 2번.
      await log.record(_rec(key: 'a', indexNotes: 10, indexChars: 400));
      await log.record(
        _rec(key: 'a', round: 2, indexNotes: 99, indexChars: 9999, readWiki: 2),
      );
      // b: 20개 · 800자, read_wiki 없음.
      await log.record(_rec(key: 'b', indexNotes: 20, indexChars: 800));
      // c: 0개, 1라운드에서 read_wiki 1번.
      await log.record(_rec(key: 'c', readWiki: 1));
      final w = await repo.wikiStats(oct.$1, oct.$2);
      expect(w.questions, 3);
      expect(w.avgIndexNotes, 10);
      expect(w.avgIndexChars, 400);
      expect(w.questionsWithReadWiki, 2);
    });

    test('wikiDistill · 임시 대화 행은 위키 숫자에서 빠진다', () async {
      await log.record(_rec(key: 'a', indexNotes: 4, indexChars: 100));
      await log.record(
        _rec(
          key: 'w',
          purpose: ChatUsagePurpose.wikiDistill,
          indexNotes: 50,
          indexChars: 5000,
          readWiki: 3,
        ),
      );
      await log.record(
        _rec(
          key: 't',
          temporary: true,
          indexNotes: 50,
          indexChars: 5000,
          readWiki: 3,
        ),
      );
      await log.record(
        _rec(key: 'next', at: DateTime(2026, 11, 1), readWiki: 1),
      );
      final w = await repo.wikiStats(oct.$1, oct.$2);
      expect(w.questions, 1);
      expect(w.avgIndexNotes, 4);
      expect(w.avgIndexChars, 100);
      expect(w.questionsWithReadWiki, 0);
    });

    test('질문이 없으면 0', () async {
      await log.record(_rec(key: 'w', purpose: ChatUsagePurpose.wikiDistill));
      final w = await repo.wikiStats(oct.$1, oct.$2);
      expect(w.questions, 0);
      expect(w.avgIndexNotes, 0);
      expect(w.avgIndexChars, 0);
      expect(w.questionsWithReadWiki, 0);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/chat_usage_summary.dart';
import 'package:walk/domain/chat/usage_cost/chat_cost_dashboard.dart';
import 'package:walk/domain/chat/usage_cost/chat_usage_feature.dart';
import 'package:walk/domain/chat/usage_cost/chat_usage_period.dart';
import 'package:walk/domain/chat/usage_cost/model_price_table.dart';

/// 입력 100만 토큰 = $1 인 단가표 — 금액을 셈하기 쉽게.
final _table = ModelPriceTable(
  pricesAsOf: DateTime(2026, 12, 1),
  rules: const [
    ModelPriceRule(
      ChatVendor.anthropic,
      r'^claude-a',
      ModelPrice(
        inputPerM: 1,
        outputPerM: 0,
        cacheReadPerM: 0,
        cacheWritePerM: 0,
      ),
    ),
    ModelPriceRule(
      ChatVendor.anthropic,
      r'^claude-b',
      ModelPrice(
        inputPerM: 2,
        outputPerM: 0,
        cacheReadPerM: 0,
        cacheWritePerM: 0,
      ),
    ),
  ],
);

ChatUsageDailyRow _row(
  DateTime date, {
  ChatVendor vendor = ChatVendor.anthropic,
  String model = 'claude-a',
  ChatUsagePurpose purpose = ChatUsagePurpose.chat,
  int requests = 1,
  int input = 1000000,
  int output = 0,
  int cacheRead = 0,
}) => ChatUsageDailyRow(
  date: date,
  vendor: vendor,
  model: model,
  purpose: purpose,
  fastMode: false,
  requests: requests,
  inputTokens: input,
  outputTokens: output,
  cacheReadTokens: cacheRead,
  cacheWriteTokens: 0,
);

void main() {
  final now = DateTime(2026, 12, 17, 9); // 목요일.

  List<ChatCostBucket> build(
    ChatUsagePeriod period,
    List<ChatUsageDailyRow> rows,
  ) => buildCostBuckets(period: period, now: now, rows: rows, table: _table);

  test('막대 수와 시작 · 끝이 단위를 따른다', () {
    final days = build(ChatUsagePeriod.day, const []);
    expect(days, hasLength(30));
    expect(days.last.start, DateTime(2026, 12, 17));
    expect(days.last.end, DateTime(2026, 12, 18));
    expect(days.every((b) => b.isEmpty), isTrue);
    final weeks = build(ChatUsagePeriod.week, const []);
    expect(weeks, hasLength(12));
    expect(weeks.last.end, DateTime(2026, 12, 21));
    expect(build(ChatUsagePeriod.month, const []), hasLength(13));
  });

  test('주 경계 — 일요일은 그 주, 월요일은 다음 주', () {
    final buckets = build(ChatUsagePeriod.week, [
      _row(DateTime(2026, 12, 13)), // 일 → 12-07 주.
      _row(DateTime(2026, 12, 14)), // 월 → 12-14 주.
      _row(DateTime(2026, 12, 17)),
    ]);
    expect(buckets.last.start, DateTime(2026, 12, 14));
    expect(buckets.last.total.pricedRequests, 2);
    expect(buckets[10].start, DateTime(2026, 12, 7));
    expect(buckets[10].total.pricedRequests, 1);
  });

  test('달 경계 — 말일은 그 달, 1일은 다음 달', () {
    final buckets = build(ChatUsagePeriod.month, [
      _row(DateTime(2026, 11, 30)),
      _row(DateTime(2026, 12, 1), input: 3000000),
    ]);
    expect(buckets.last.total.knownUsd, closeTo(3, 1e-9));
    expect(buckets[11].start, DateTime(2026, 11));
    expect(buckets[11].total.knownUsd, closeTo(1, 1e-9));
  });

  test('그래프 밖(더 오래된 · 앞날) 행은 버린다', () {
    final buckets = build(ChatUsagePeriod.day, [
      _row(DateTime(2026, 11, 17)), // 31일 전.
      _row(DateTime(2026, 12, 18)),
      _row(DateTime(2026, 11, 18)), // 첫 막대.
    ]);
    expect(buckets.first.total.pricedRequests, 1);
    expect(buckets.fold(0, (a, b) => a + b.total.pricedRequests), 1);
  });

  test('벤더 · 기능 · 모델 줄 — 금액 큰 순, 벤더는 enum 순', () {
    final day = DateTime(2026, 12, 17);
    final buckets = build(ChatUsagePeriod.day, [
      _row(day, requests: 3),
      _row(day, purpose: ChatUsagePurpose.chatSuggest, input: 500000),
      _row(day, model: 'claude-b', purpose: ChatUsagePurpose.diaryDraft),
      _row(day, purpose: ChatUsagePurpose.storyClassify, input: 100000),
      _row(
        day,
        vendor: ChatVendor.openai,
        model: 'gpt-x',
        requests: 4,
        input: 900,
        cacheRead: 100,
      ),
    ]);
    final b = buckets.last;
    expect(b.total.knownUsd, closeTo(1 + 0.5 + 2 + 0.1, 1e-9));
    expect(b.total.pricedRequests, 6);
    expect(b.total.unpricedRequests, 4);
    expect(b.vendors.map((l) => l.vendor), [
      ChatVendor.anthropic,
      ChatVendor.openai,
    ]);
    expect(b.vendors.last.cost.isUnknown, isTrue);
    // OpenAI input 은 캐시 읽기를 이미 포함 — 화면 입력은 그대로.
    expect(b.vendors.last.inputTokens, 900);
    expect(b.features.map((l) => l.feature), [
      ChatUsageFeature.diary, // 2 + 0.1
      ChatUsageFeature.chat, // 1 + 0.5 (+ 모르는 GPT)
    ]);
    expect(b.features.last.requests, 3 + 1 + 4);
    expect(b.models.map((l) => l.model), ['claude-b', 'claude-a', 'gpt-x']);
    expect(b.models.first.vendor, ChatVendor.anthropic);
    expect(b.knownUsdOf(ChatVendor.anthropic), closeTo(3.6, 1e-9));
    expect(b.knownUsdOf(ChatVendor.openai), 0);
  });

  test('Anthropic 줄의 입력 토큰은 캐시 읽기 · 쓰기를 더한 값', () {
    final b = build(ChatUsagePeriod.day, [
      ChatUsageDailyRow(
        date: DateTime(2026, 12, 17),
        vendor: ChatVendor.anthropic,
        model: 'claude-a',
        purpose: ChatUsagePurpose.chat,
        fastMode: false,
        requests: 1,
        inputTokens: 10,
        outputTokens: 5,
        cacheReadTokens: 100,
        cacheWriteTokens: 20,
      ),
    ]).last;
    expect(b.models.single.inputTokens, 130);
    expect(b.models.single.outputTokens, 5);
  });

  test('UsageCost 더하기 · isUnknown', () {
    const a = UsageCost(knownUsd: 1, pricedRequests: 1);
    const u = UsageCost(unpricedRequests: 2);
    expect(u.isUnknown, isTrue);
    expect((a + u).isUnknown, isFalse);
    expect((a + u).unpricedRequests, 2);
    expect(UsageCost.zero.isUnknown, isFalse);
  });
}

import 'package:freezed_annotation/freezed_annotation.dart';

import '../chat_vendor.dart';
import '../entity/chat_usage_summary.dart';
import 'chat_usage_feature.dart';
import 'chat_usage_period.dart';
import 'model_price_table.dart';

part 'chat_cost_dashboard.freezed.dart';

/// 추정 금액 — 단가를 아는 요청의 합과, 단가를 몰라 금액에서 빠진 요청 수.
@freezed
class UsageCost with _$UsageCost {
  @override
  final double knownUsd;

  /// 금액에 들어간 요청 수.
  @override
  final int pricedRequests;

  /// 단가를 몰라 금액에서 빠진 요청 수.
  @override
  final int unpricedRequests;

  const UsageCost({
    this.knownUsd = 0,
    this.pricedRequests = 0,
    this.unpricedRequests = 0,
  });

  static const zero = UsageCost();

  /// 요청이 있는데 하나도 금액을 모른다 — 화면은 "—".
  bool get isUnknown => pricedRequests == 0 && unpricedRequests > 0;

  UsageCost operator +(UsageCost other) => UsageCost(
    knownUsd: knownUsd + other.knownUsd,
    pricedRequests: pricedRequests + other.pricedRequests,
    unpricedRequests: unpricedRequests + other.unpricedRequests,
  );
}

/// 상세의 한 줄 — 벤더 · 기능 · 모델 중 하나로 묶인 합계. 묶은 기준만 채운다.
@freezed
class ChatCostLine with _$ChatCostLine {
  /// 벤더 줄 · 모델 줄에서 채운다.
  @override
  final ChatVendor? vendor;

  /// 기능 줄에서만 채운다.
  @override
  final ChatUsageFeature? feature;

  /// 모델 줄에서만 채운다.
  @override
  final String? model;
  @override
  final UsageCost cost;
  @override
  final int requests;

  /// 캐시 읽기 · 쓰기를 포함한 입력.
  @override
  final int inputTokens;
  @override
  final int outputTokens;

  const ChatCostLine({
    this.vendor,
    this.feature,
    this.model,
    required this.cost,
    required this.requests,
    required this.inputTokens,
    required this.outputTokens,
  });
}

/// 그래프 막대 하나 = 기간 하나. 상세 세 묶음을 함께 들고 있다(30개 남짓이라 미리 만든다).
@freezed
class ChatCostBucket with _$ChatCostBucket {
  /// 시작(로컬 자정, 포함).
  @override
  final DateTime start;

  /// 끝(다음 묶음 시작, 제외).
  @override
  final DateTime end;
  @override
  final UsageCost total;

  /// 벤더 순서(enum)대로, 요청이 있는 벤더만.
  @override
  final List<ChatCostLine> vendors;

  /// 금액 큰 순(같으면 요청 많은 순).
  @override
  final List<ChatCostLine> features;

  /// 금액 큰 순(같으면 요청 많은 순).
  @override
  final List<ChatCostLine> models;

  const ChatCostBucket({
    required this.start,
    required this.end,
    required this.total,
    this.vendors = const [],
    this.features = const [],
    this.models = const [],
  });

  bool get isEmpty => total.pricedRequests + total.unpricedRequests == 0;

  /// 벤더의 아는 금액. 없으면 0 — 막대 쌓기용.
  double knownUsdOf(ChatVendor vendor) {
    for (final line in vendors) {
      if (line.vendor == vendor) return line.cost.knownUsd;
    }
    return 0;
  }
}

/// 하루 묶음 행을 [period] 의 막대로 모은다. 그래프 밖(더 오래된) 행은 버린다.
/// 금액은 행마다 [table] 로 계산해 더한다 — 단가가 토큰에 비례하므로 묶어서 계산해도 같다.
List<ChatCostBucket> buildCostBuckets({
  required ChatUsagePeriod period,
  required DateTime now,
  required List<ChatUsageDailyRow> rows,
  required ModelPriceTable table,
}) {
  final starts = period.bucketStarts(now);
  final index = {for (final (i, s) in starts.indexed) s: i};
  final grouped = List.generate(starts.length, (_) => <ChatUsageDailyRow>[]);
  for (final row in rows) {
    final i = index[period.startOf(row.date)];
    if (i != null) grouped[i].add(row);
  }
  return [
    for (final (i, start) in starts.indexed)
      _bucket(start, period.shift(start, 1), grouped[i], table),
  ];
}

ChatCostBucket _bucket(
  DateTime start,
  DateTime end,
  List<ChatUsageDailyRow> rows,
  ModelPriceTable table,
) {
  final vendors = <ChatVendor, _Acc>{};
  final features = <ChatUsageFeature, _Acc>{};
  final models = <(ChatVendor, String), _Acc>{};
  var total = UsageCost.zero;
  for (final row in rows) {
    final usd = table.costUsd(row);
    final cost = usd == null
        ? UsageCost(unpricedRequests: row.requests)
        : UsageCost(knownUsd: usd, pricedRequests: row.requests);
    total += cost;
    vendors.putIfAbsent(row.vendor, _Acc.new).add(row, cost);
    features
        .putIfAbsent(ChatUsageFeature.of(row.purpose), _Acc.new)
        .add(row, cost);
    models.putIfAbsent((row.vendor, row.model), _Acc.new).add(row, cost);
  }
  return ChatCostBucket(
    start: start,
    end: end,
    total: total,
    vendors: [
      for (final v in ChatVendor.values)
        if (vendors[v] case final acc?) acc.line(vendor: v),
    ],
    features: _sorted([
      for (final MapEntry(:key, :value) in features.entries)
        value.line(feature: key),
    ]),
    models: _sorted([
      for (final MapEntry(:key, :value) in models.entries)
        value.line(vendor: key.$1, model: key.$2),
    ]),
  );
}

List<ChatCostLine> _sorted(List<ChatCostLine> lines) => lines
  ..sort((a, b) {
    final byCost = b.cost.knownUsd.compareTo(a.cost.knownUsd);
    return byCost != 0 ? byCost : b.requests.compareTo(a.requests);
  });

final class _Acc {
  var cost = UsageCost.zero;
  var requests = 0;
  var input = 0;
  var output = 0;

  void add(ChatUsageDailyRow row, UsageCost rowCost) {
    cost += rowCost;
    requests += row.requests;
    input += row.totalInputTokens;
    output += row.outputTokens;
  }

  ChatCostLine line({
    ChatVendor? vendor,
    ChatUsageFeature? feature,
    String? model,
  }) => ChatCostLine(
    vendor: vendor,
    feature: feature,
    model: model,
    cost: cost,
    requests: requests,
    inputTokens: input,
    outputTokens: output,
  );
}

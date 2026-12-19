import '../chat_model_rules.dart';
import '../chat_vendor.dart';
import '../entity/chat_usage_summary.dart';

/// 모델 하나의 단가. 모두 USD / 100만 토큰.
final class ModelPrice {
  const ModelPrice({
    required this.inputPerM,
    required this.outputPerM,
    required this.cacheReadPerM,
    required this.cacheWritePerM,
    this.fastFactor = 1,
  });

  /// 캐시를 거치지 않은 입력.
  final double inputPerM;

  /// 출력. 생각(reasoning) 토큰도 출력 값으로 받는다.
  final double outputPerM;
  final double cacheReadPerM;

  /// 캐시 쓰기. Anthropic 은 5분 TTL 값(입력의 1.25배) — 앱은 5분 캐시만 쓴다.
  final double cacheWritePerM;

  /// 빠른 출력 요금 배수. 빠른 출력 지원 표([fastModeSpecs])에 맞는 줄이 있으면 그 배수가 우선한다.
  final double fastFactor;
}

/// 모델 id 패턴 하나 → 단가. 날짜 스냅샷(`…-20251001`)까지 같은 단가로 본다.
final class ModelPriceRule {
  const ModelPriceRule(this.vendor, this.pattern, this.price);

  final ChatVendor vendor;
  final String pattern;
  final ModelPrice price;
}

/// 토큰 → 추정 금액(USD). 금액은 추정치다 — 실제 청구는 벤더 콘솔이 기준이다.
///
/// 표는 데이터다: 가격이 바뀌면 [standard] 의 줄과 [pricesAsOf] 만 고친다. 줄은 위에서부터
/// 처음 맞는 것을 쓰므로 좁은 패턴(`claude-opus-5-5`)을 넓은 패턴(`claude-opus-5`)보다 먼저 둔다.
/// 표에 없는 모델(지금은 OpenAI 전부 — 공식 가격표를 확인하지 못했다)은 금액을 모른다(null).
final class ModelPriceTable {
  const ModelPriceTable({required this.rules, required this.pricesAsOf});

  final List<ModelPriceRule> rules;

  /// 단가 기준일. 화면 안내 문구에 그대로 보인다.
  final DateTime pricesAsOf;

  /// Anthropic 1차 API 단가(Claude API 레퍼런스, 2026-11-03 캐시 기준).
  /// 캐시 쓰기 = 입력 × 1.25(5분), 캐시 읽기는 모델별 값이 공개된 것은 그 값, 아니면 입력 × 0.1.
  static final standard = ModelPriceTable(
    pricesAsOf: DateTime(2026, 11, 3),
    rules: const [
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-(?:fable|mythos)-5-2(?!\d)',
        ModelPrice(
          inputPerM: 8,
          outputPerM: 40,
          cacheReadPerM: 0.20,
          cacheWritePerM: 10,
          fastFactor: 2,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-(?:fable|mythos)-5-1(?!\d)',
        ModelPrice(
          inputPerM: 10,
          outputPerM: 50,
          cacheReadPerM: 0.25,
          cacheWritePerM: 12.5,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-(?:fable|mythos)-5(?!-\d{1,2}(?!\d))',
        ModelPrice(
          inputPerM: 10,
          outputPerM: 50,
          cacheReadPerM: 1,
          cacheWritePerM: 12.5,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-opus-5-5(?!\d)',
        ModelPrice(
          inputPerM: 4,
          outputPerM: 20,
          cacheReadPerM: 0.20,
          cacheWritePerM: 5,
          fastFactor: 2,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-opus-5(?!-\d{1,2}(?!\d))',
        ModelPrice(
          inputPerM: 5,
          outputPerM: 25,
          cacheReadPerM: 0.50,
          cacheWritePerM: 6.25,
          fastFactor: 2,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-opus-4-[678](?!\d)',
        ModelPrice(
          inputPerM: 5,
          outputPerM: 25,
          cacheReadPerM: 0.50,
          cacheWritePerM: 6.25,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-sonnet-5-5(?!\d)',
        ModelPrice(
          inputPerM: 2,
          outputPerM: 10,
          cacheReadPerM: 0.10,
          cacheWritePerM: 2.5,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-sonnet-5(?!-\d{1,2}(?!\d))',
        ModelPrice(
          inputPerM: 2,
          outputPerM: 10,
          cacheReadPerM: 0.20,
          cacheWritePerM: 2.5,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-sonnet-4-6(?!\d)',
        ModelPrice(
          inputPerM: 3,
          outputPerM: 15,
          cacheReadPerM: 0.30,
          cacheWritePerM: 3.75,
        ),
      ),
      // 100K 토큰 이하 프롬프트 단가. 하루 묶음에서는 요청별 크기를 모르므로 이 값으로 센다.
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-haiku-5-5(?!\d)',
        ModelPrice(
          inputPerM: 0.10,
          outputPerM: 0.50,
          cacheReadPerM: 0.01,
          cacheWritePerM: 0.125,
        ),
      ),
      ModelPriceRule(
        ChatVendor.anthropic,
        r'^claude-haiku-4-5(?!\d)',
        ModelPrice(
          inputPerM: 1,
          outputPerM: 5,
          cacheReadPerM: 0.10,
          cacheWritePerM: 1.25,
        ),
      ),
    ],
  );

  /// [vendor] 의 [model] 단가. 표에 없으면 null.
  ModelPrice? priceOf(ChatVendor vendor, String model) {
    for (final rule in rules) {
      if (rule.vendor == vendor && RegExp(rule.pattern).hasMatch(model)) {
        return rule.price;
      }
    }
    return null;
  }

  /// 빠른 출력 배수 — 지원 표에 맞는 줄의 [FastModeSpec.priceFactor], 없으면 단가의 [ModelPrice.fastFactor].
  static double fastFactorOf(
    ChatVendor vendor,
    String model,
    ModelPrice price,
  ) {
    for (final spec in fastModeSpecs[vendor] ?? const <FastModeSpec>[]) {
      if (spec.pattern.hasMatch(model)) return spec.priceFactor;
    }
    return price.fastFactor;
  }

  /// 한 묶음의 추정 금액(USD). 단가를 모르면 null.
  ///
  /// - Anthropic: input 은 캐시를 뺀 값, 캐시 읽기 · 쓰기는 따로 온다.
  /// - OpenAI: input 이 캐시 읽기를 포함하므로 뺀 나머지를 입력 단가로 센다. 생각 토큰은 output
  ///   안에 이미 들어 있어 따로 더하지 않는다(두 벤더 같음).
  double? costUsd(ChatUsageDailyRow row) {
    final price = priceOf(row.vendor, row.model);
    if (price == null) return null;
    final uncachedInput = switch (row.vendor) {
      ChatVendor.anthropic => row.inputTokens,
      ChatVendor.openai => (row.inputTokens - row.cacheReadTokens).clamp(
        0,
        row.inputTokens,
      ),
    };
    final base =
        (uncachedInput * price.inputPerM +
            row.outputTokens * price.outputPerM +
            row.cacheReadTokens * price.cacheReadPerM +
            row.cacheWriteTokens * price.cacheWritePerM) /
        1000000;
    return row.fastMode
        ? base * fastFactorOf(row.vendor, row.model, price)
        : base;
  }
}

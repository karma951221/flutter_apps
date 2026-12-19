import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/chat_usage_summary.dart';
import 'package:walk/domain/chat/usage_cost/model_price_table.dart';

ChatUsageDailyRow _row({
  ChatVendor vendor = ChatVendor.anthropic,
  String model = 'claude-sonnet-5-5',
  bool fastMode = false,
  int input = 0,
  int output = 0,
  int cacheRead = 0,
  int cacheWrite = 0,
  ChatUsagePurpose purpose = ChatUsagePurpose.chat,
}) => ChatUsageDailyRow(
  date: DateTime(2026, 12, 1),
  vendor: vendor,
  model: model,
  purpose: purpose,
  fastMode: fastMode,
  requests: 1,
  inputTokens: input,
  outputTokens: output,
  cacheReadTokens: cacheRead,
  cacheWriteTokens: cacheWrite,
);

void main() {
  final table = ModelPriceTable.standard;

  group('priceOf — 패턴', () {
    test('좁은 패턴이 먼저 — opus-5-5 와 opus-5 는 다른 단가', () {
      expect(
        table.priceOf(ChatVendor.anthropic, 'claude-opus-5-5')!.inputPerM,
        4,
      );
      expect(
        table.priceOf(ChatVendor.anthropic, 'claude-opus-5')!.inputPerM,
        5,
      );
    });

    test('날짜 스냅샷도 같은 단가', () {
      final p = table.priceOf(
        ChatVendor.anthropic,
        'claude-haiku-4-5-20251001',
      );
      expect(p!.inputPerM, 1);
      expect(p.outputPerM, 5);
      expect(
        table
            .priceOf(ChatVendor.anthropic, 'claude-opus-5-20260101')!
            .inputPerM,
        5,
      );
    });

    test('Mythos 는 같은 세대 Fable 단가', () {
      expect(
        table.priceOf(ChatVendor.anthropic, 'claude-mythos-5-2')!.outputPerM,
        40,
      );
      expect(
        table.priceOf(ChatVendor.anthropic, 'claude-fable-5')!.cacheReadPerM,
        1,
      );
      expect(
        table.priceOf(ChatVendor.anthropic, 'claude-fable-5-1')!.cacheReadPerM,
        0.25,
      );
    });

    test('표에 없는 모델 · 다른 벤더는 null', () {
      expect(table.priceOf(ChatVendor.anthropic, 'claude-opus-4-5'), isNull);
      expect(table.priceOf(ChatVendor.anthropic, 'claude-opus-5-55'), isNull);
      expect(table.priceOf(ChatVendor.openai, 'claude-sonnet-5-5'), isNull);
      expect(table.priceOf(ChatVendor.openai, 'gpt-5.6-sol'), isNull);
      expect(table.priceOf(ChatVendor.openai, 'gpt-image-2'), isNull);
    });

    test('모든 Anthropic 줄은 캐시 쓰기 = 입력 × 1.25', () {
      for (final rule in table.rules) {
        expect(
          rule.price.cacheWritePerM,
          closeTo(rule.price.inputPerM * 1.25, 1e-9),
          reason: rule.pattern,
        );
      }
    });
  });

  group('costUsd', () {
    test('Anthropic — 입력 · 출력 · 캐시 읽기 · 캐시 쓰기를 따로 센다', () {
      // sonnet-5-5: 2 / 10 / 0.10 / 2.5 per 1M.
      final usd = table.costUsd(
        _row(
          input: 1000000,
          output: 100000,
          cacheRead: 2000000,
          cacheWrite: 400000,
        ),
      );
      expect(usd, closeTo(2 + 1 + 0.2 + 1, 1e-9));
    });

    test('OpenAI — input 이 캐시 읽기를 포함하므로 빼고 센다', () {
      final openAi = ModelPriceTable(
        pricesAsOf: DateTime(2026, 12, 1),
        rules: const [
          ModelPriceRule(
            ChatVendor.openai,
            r'^gpt-x',
            ModelPrice(
              inputPerM: 1,
              outputPerM: 10,
              cacheReadPerM: 0.1,
              cacheWritePerM: 0,
            ),
          ),
        ],
      );
      final usd = openAi.costUsd(
        _row(
          vendor: ChatVendor.openai,
          model: 'gpt-x',
          input: 1000000,
          cacheRead: 600000,
          output: 100000,
        ),
      );
      // (1M − 0.6M) × 1 + 0.6M × 0.1 + 0.1M × 10 (생각 토큰은 output 안 — 더하지 않음).
      expect(usd, closeTo(0.4 + 0.06 + 1, 1e-9));
    });

    test('빠른 출력은 배수를 곱한다', () {
      final normal = table.costUsd(
        _row(model: 'claude-opus-5-5', input: 1000000, output: 1000000),
      )!;
      final fast = table.costUsd(
        _row(
          model: 'claude-opus-5-5',
          fastMode: true,
          input: 1000000,
          output: 1000000,
        ),
      )!;
      expect(normal, closeTo(24, 1e-9));
      expect(fast, closeTo(48, 1e-9));
    });

    test('그림 만들기 행도 모델 단가로 센다 — 표에 없으면 null', () {
      expect(
        table.costUsd(
          _row(
            vendor: ChatVendor.openai,
            model: 'gpt-image-2',
            purpose: ChatUsagePurpose.imageGenerate,
            input: 50,
            output: 4000,
          ),
        ),
        isNull,
      );
    });

    test('표에 없는 모델은 null', () {
      expect(table.costUsd(_row(model: 'claude-unknown-9')), isNull);
    });

    test('토큰이 0 이면 0', () {
      expect(table.costUsd(_row()), 0);
    });
  });
}

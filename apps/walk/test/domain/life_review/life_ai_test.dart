import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_connection.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/life_review/life_ai.dart';

import '../../support/diary_fixtures.dart';
import '../../support/fake_chat_model_catalog.dart';
import '../../support/fake_chat_model_registry.dart';
import '../../support/fake_chat_settings.dart';
import '../../support/fake_chat_usage_log.dart';
import '../../support/scripted_chat_model.dart';

class _Ids implements IdGenerator {
  @override
  String newId() => 'q1';
}

const _haiku = 'claude-haiku-9-5';
const _sonnet = 'claude-sonnet-9-9';
const _opus = 'claude-opus-9-9';

void main() {
  late FakeChatSettings settings;
  late FakeChatModelCatalog catalog;
  late FakeChatUsageLog usage;

  setUp(() async {
    settings = FakeChatSettings('sk-ant-test-key')
      ..consentedVendor = ChatVendor.anthropic;
    catalog = FakeChatModelCatalog();
    await catalog.replace(ChatVendor.anthropic, [
      for (final id in [_opus, _sonnet, _haiku])
        ModelInfo(id: id, displayName: id, createdAt: DateTime.utc(2026, 1)),
    ], DateTime(2026, 12, 19));
    usage = FakeChatUsageLog();
  });

  LifeAi aiOf(ScriptedChatModel model) => LifeAi(
    FakeChatModelRegistry({ChatVendor.anthropic: model}),
    settings,
    catalog,
    usage,
    _Ids(),
    MutableClock(DateTime(2026, 12, 19, 21)),
  );

  Future<LifeAiResult> complete(
    LifeAi ai, {
    LifeAiTier tier = LifeAiTier.draft,
  }) => ai.complete(
    system: 's',
    user: 'u',
    maxOutputTokens: 100,
    purpose: ChatUsagePurpose.dayRecap,
    tier: tier,
  );

  group('availability', () {
    test('키가 없으면 unavailable', () async {
      settings.key = null;
      expect(
        await aiOf(ScriptedChatModel([])).availability(),
        isA<LifeAiUnavailable>(),
      );
    });

    test('물어보기 · 초안 동의가 모두 없으면 needsConsent, 동의하면 초안 동의로 남는다', () async {
      settings.consentedVendor = null;
      final ai = aiOf(ScriptedChatModel([]));
      expect(await ai.availability(), isA<LifeAiConsentNeeded>());
      await ai.consent(ChatVendor.anthropic);
      expect(settings.draftConsentedVendor, ChatVendor.anthropic);
      expect(await ai.availability(), isA<LifeAiReady>());
    });

    test('초안 동의만 있어도 ready', () async {
      settings
        ..consentedVendor = null
        ..draftConsentedVendor = ChatVendor.anthropic;
      expect(
        await aiOf(ScriptedChatModel([])).availability(),
        isA<LifeAiReady>(),
      );
    });
  });

  test('글을 돌려주고 쓰임 · 모델을 사용량에 남긴다(초안 모델, 생각 · 도구 없음)', () async {
    final model = ScriptedChatModel([scriptedText('  안녕  ')]);
    final result = await complete(aiOf(model));
    expect(result, const LifeAiResult.text('안녕'));
    final request = model.requests.single;
    expect(request.model, _haiku);
    expect(request.thinking, isFalse);
    expect(request.tools, isEmpty);
    await pumpEventQueue();
    expect(usage.records.single.purpose, ChatUsagePurpose.dayRecap);
    expect(usage.records.single.model, _haiku);
  });

  test('quality 는 물어보기에서 고른 모델, 없으면 추천 모델', () async {
    final model = ScriptedChatModel([scriptedText('글')]);
    final ai = aiOf(model);
    settings.selectedModel = _opus;
    await complete(ai, tier: LifeAiTier.quality);
    settings.selectedModel = 'claude-gone-1';
    await complete(ai, tier: LifeAiTier.quality);
    expect(model.requests.map((r) => r.model), [_opus, _sonnet]);
  });

  test('동의가 없으면 부르지 않고 unavailable', () async {
    settings.consentedVendor = null;
    final model = ScriptedChatModel([scriptedText('x')]);
    expect(
      await complete(aiOf(model)),
      const LifeAiResult.failed(LifeAiError.unavailable),
    );
    expect(model.requests, isEmpty);
  });

  group('실패 까닭', () {
    Future<LifeAiResult> failWith(Object error) => complete(
      aiOf(
        ScriptedChatModel([
          [error],
        ]),
      ),
    );

    test('키 거부는 invalidKey 이고 키 상태를 invalid 로', () async {
      expect(
        await failWith(const ChatModelException(ChatModelErrorKind.invalidKey)),
        const LifeAiResult.failed(LifeAiError.invalidKey),
      );
      await pumpEventQueue();
      expect(settings.status, ChatKeyStatus.invalid);
    });

    test('할당량 · 네트워크 · 거절 · 빈 답', () async {
      expect(
        await failWith(
          const ChatModelException(ChatModelErrorKind.quotaExceeded),
        ),
        const LifeAiResult.failed(LifeAiError.quota),
      );
      expect(
        await failWith(const ChatModelException(ChatModelErrorKind.network)),
        const LifeAiResult.failed(LifeAiError.network),
      );
      expect(
        await complete(
          aiOf(ScriptedChatModel([scriptedText('no', stop: StopKind.refusal)])),
        ),
        const LifeAiResult.failed(LifeAiError.unusable),
      );
      expect(
        await complete(aiOf(ScriptedChatModel([scriptedText('   ')]))),
        const LifeAiResult.failed(LifeAiError.unusable),
      );
    });
  });
}

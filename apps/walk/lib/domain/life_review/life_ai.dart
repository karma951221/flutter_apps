import 'dart:async';

import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../chat/chat_connection.dart';
import '../chat/chat_model.dart';
import '../chat/chat_model_catalog.dart';
import '../chat/chat_model_rules.dart';
import '../chat/chat_settings.dart';
import '../chat/chat_usage_log.dart';
import '../chat/chat_vendor.dart';

part 'life_ai.freezed.dart';

/// 하루 되짚기 · 돌아보기 글을 만들 수 있는가 — 키 · 동의.
@freezed
sealed class LifeAiAvailability with _$LifeAiAvailability {
  /// 물어보기 키가 없다.
  const factory LifeAiAvailability.unavailable() = LifeAiUnavailable;

  /// [vendor] 로 기록을 보내는 동의가 없다 — 처음 한 번 묻는다.
  const factory LifeAiAvailability.needsConsent(ChatVendor vendor) =
      LifeAiConsentNeeded;

  const factory LifeAiAvailability.ready(ChatVendor vendor) = LifeAiReady;
}

/// 실패 까닭 — 화면 문구와 [다시 시도] · [설정 열기] 를 가른다.
enum LifeAiError {
  /// 키 · 동의가 없다.
  unavailable,

  /// 오프라인 · 시간 초과 · 서버 · 한도 — 다시 시도하면 될 수 있다.
  network,

  /// 키가 거부됐다 — 설정에서 고친다.
  invalidKey,

  /// 크레딧 · 할당량이 바닥났다 — 설정(벤더 콘솔)에서 고친다.
  quota,

  /// 거절 · 빈 답 · 읽을 수 없는 답.
  unusable,
}

/// 모델 한 번 부르기의 결과.
@freezed
sealed class LifeAiResult with _$LifeAiResult {
  const factory LifeAiResult.text(String text) = LifeAiText;
  const factory LifeAiResult.failed(LifeAiError error) = LifeAiFailed;
}

/// 어느 모델로 쓸까. [draft] = 일기 초안 모델(빠르고 싸다), [quality] = 물어보기에서 고른 모델.
enum LifeAiTier { draft, quality }

/// 하루 되짚기 · 돌아보기가 함께 쓰는 '모델 한 번 부르기'. 도구 · 생각 없이 한 라운드, 사용량을 남긴다.
///
/// 동의는 물어보기 동의([ChatSettings.consentedVendor] — 일기 · 걸음 · 기상 · 머문 곳을 읽는 범위) 또는
/// 일기 초안 동의([ChatSettings.draftConsentedVendor]) 중 하나면 된다. 여기서 받는 동의는 초안 동의로 남긴다 —
/// 두 기능 모두 결국 일기 글을 만든다. **던지지 않는다.**
@lazySingleton
class LifeAi {
  LifeAi(
    this._registry,
    this._settings,
    this._catalog,
    this._usage,
    this._ids,
    this._clock,
  );

  final ChatModelRegistry _registry;
  final ChatSettings _settings;
  final ChatModelCatalog _catalog;
  final ChatUsageLog _usage;
  final IdGenerator _ids;
  final Clock _clock;

  static const defaultTimeout = Duration(seconds: 60);

  Future<LifeAiAvailability> availability() async {
    final bool hasKey;
    try {
      hasKey = await _settings.hasApiKey();
    } catch (_) {
      return const LifeAiAvailability.unavailable();
    }
    final vendor = _settings.connectedVendor;
    if (!hasKey || vendor == null) {
      return const LifeAiAvailability.unavailable();
    }
    if (_settings.consentedVendor != vendor &&
        _settings.draftConsentedVendor != vendor) {
      return LifeAiAvailability.needsConsent(vendor);
    }
    return LifeAiAvailability.ready(vendor);
  }

  Future<void> consent(ChatVendor vendor) =>
      _settings.setDraftConsented(vendor);

  /// [tier] 모델 id. 연결이 없으면 null.
  String? modelFor(LifeAiTier tier) {
    final vendor = _settings.connectedVendor;
    if (vendor == null) return null;
    final models = _catalog.vendor == vendor ? _catalog.models : <ModelInfo>[];
    if (tier == LifeAiTier.draft) return draftModelOf(vendor, models);
    final chosen = _settings.selectedModel;
    if (chosen != null && models.any((m) => m.id == chosen)) return chosen;
    return recommendedModelOf(vendor, models) ?? draftModelOf(vendor, models);
  }

  Future<LifeAiResult> complete({
    required String system,
    required String user,
    required int maxOutputTokens,
    required ChatUsagePurpose purpose,
    LifeAiTier tier = LifeAiTier.draft,
    Duration timeout = defaultTimeout,
  }) async {
    try {
      return await _complete(
        system: system,
        user: user,
        maxOutputTokens: maxOutputTokens,
        purpose: purpose,
        tier: tier,
      ).timeout(timeout);
    } on TimeoutException {
      return const LifeAiResult.failed(LifeAiError.network);
    } catch (_) {
      return const LifeAiResult.failed(LifeAiError.network);
    }
  }

  Future<LifeAiResult> _complete({
    required String system,
    required String user,
    required int maxOutputTokens,
    required ChatUsagePurpose purpose,
    required LifeAiTier tier,
  }) async {
    if (await availability() is! LifeAiReady) {
      return const LifeAiResult.failed(LifeAiError.unavailable);
    }
    final apiKey = await _settings.apiKey();
    final vendor = _settings.connectedVendor;
    final model = modelFor(tier);
    if (apiKey == null || vendor == null || model == null) {
      return const LifeAiResult.failed(LifeAiError.unavailable);
    }
    final request = ModelRequest(
      apiKey: apiKey,
      model: model,
      system: system,
      messages: [ChatMessage.user(user)],
      tools: const [],
      maxOutputTokens: maxOutputTokens,
      thinking: false,
    );
    ModelCompleted? done;
    try {
      await for (final event in _registry.of(vendor).stream(request)) {
        if (event is ModelCompleted) done = event;
      }
    } on ChatModelException catch (e) {
      switch (e.kind) {
        case ChatModelErrorKind.invalidKey:
          unawaited(
            _safe(
              () =>
                  _settings.setKeyStatus(ChatKeyStatus.invalid, forKey: apiKey),
            ),
          );
          return const LifeAiResult.failed(LifeAiError.invalidKey);
        case ChatModelErrorKind.quotaExceeded:
          return const LifeAiResult.failed(LifeAiError.quota);
        case ChatModelErrorKind.modelUnavailable ||
            ChatModelErrorKind.imagesUnsupported:
          return const LifeAiResult.failed(LifeAiError.unusable);
        case ChatModelErrorKind.rateLimited ||
            ChatModelErrorKind.overloaded ||
            ChatModelErrorKind.network ||
            ChatModelErrorKind.server:
          return const LifeAiResult.failed(LifeAiError.network);
      }
    }
    if (done == null) return const LifeAiResult.failed(LifeAiError.network);
    _record(vendor, model, purpose, done);
    if (done.stop == StopKind.refusal) {
      return const LifeAiResult.failed(LifeAiError.unusable);
    }
    final text = done.message.parts
        .whereType<TextPart>()
        .map((p) => p.text)
        .join()
        .trim();
    if (text.isEmpty) return const LifeAiResult.failed(LifeAiError.unusable);
    return LifeAiResult.text(text);
  }

  void _record(
    ChatVendor vendor,
    String model,
    ChatUsagePurpose purpose,
    ModelCompleted event,
  ) {
    final usage = event.usage;
    if (usage == null) return;
    final record = ChatUsageRecord(
      at: _clock.now(),
      questionKey: _ids.newId(),
      vendor: vendor,
      model: model,
      fastMode: false,
      purpose: purpose,
      round: 1,
      temporary: false,
      inputTokens: usage.inputTokens,
      outputTokens: usage.outputTokens,
      cacheReadTokens: usage.cacheReadTokens,
      cacheWriteTokens: usage.cacheWriteTokens,
      reasoningTokens: usage.reasoningTokens,
    );
    unawaited(_safe(() => _usage.record(record)));
  }

  static Future<void> _safe(FutureOr<void> Function() run) async {
    try {
      await run();
    } catch (_) {}
  }
}

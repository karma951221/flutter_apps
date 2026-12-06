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
import 'ai_fill_draft.dart';
import 'ai_fill_form.dart';
import 'ai_fill_prompt.dart';
import 'ai_fill_settings.dart';

part 'ai_filler.freezed.dart';

/// 작성 화면 안 "AI로 채우기"를 쓸 수 있나 — 키 · 설정 · 동의.
@freezed
sealed class AiFillAvailability with _$AiFillAvailability {
  /// 키가 없거나 연결이 없거나 껐다 — 입력 줄을 보이지 않는다.
  const factory AiFillAvailability.unavailable() = AiFillUnavailable;

  /// [vendor] 로의 전송 동의가 없다 — 처음 보낼 때 한 번 묻는다.
  const factory AiFillAvailability.needsConsent(ChatVendor vendor) =
      AiFillConsentNeeded;

  /// [vendor] 로 보낼 수 있다.
  const factory AiFillAvailability.ready(ChatVendor vendor) = AiFillReady;
}

/// 한 번 호출의 결과.
@Freezed(toStringOverride: false)
sealed class AiFillResult<D extends AiFillDraft> with _$AiFillResult<D> {
  const AiFillResult._();

  const factory AiFillResult.filled(D draft) = AiFillDone<D>;

  /// 준비 안 됨 · 동의 없음 · 호출 실패 · 오프라인 · 시간 초과 · 도구를 안 부름 · 검증 거절.
  /// 화면은 조용히 직접 입력으로 떨어진다.
  const factory AiFillResult.failed() = AiFillFailed<D>;

  /// 초안 내용은 찍지 않는다.
  @override
  String toString() => switch (this) {
    AiFillDone() => 'AiFillResult.filled',
    AiFillFailed() => 'AiFillResult.failed',
  };
}

/// 작성 화면 안 "AI로 채우기"의 한 곳 — 동의 · 사용량 기록 · 보내는 데이터 범위를 여기서만 다룬다.
///
/// 물어보기 세션과 따로, 연결 벤더의 초안 모델([draftModelOf])로 생각 없이 한 라운드. 도구는 폼 하나
/// ([AiFillForm.spec])만 싣고 모델이 부른 입력을 같은 [AiFillForm.fill] 로 검증한다. 보내는 것은
/// [AiFillPrompt] 가 정한다. **던지지 않는다.**
@lazySingleton
class AiFiller {
  AiFiller(
    this._registry,
    this._settings,
    this._catalog,
    this._fill,
    this._usage,
    this._ids,
    this._clock,
  );

  final ChatModelRegistry _registry;
  final ChatSettings _settings;
  final ChatModelCatalog _catalog;
  final AiFillSettings _fill;
  final ChatUsageLog _usage;
  final IdGenerator _ids;
  final Clock _clock;

  static const maxOutputTokens = 800;

  static const defaultTimeout = Duration(seconds: 10);

  /// [defaultTimeout]. 테스트만 줄인다.
  Duration timeout = defaultTimeout;

  /// 키 · 설정 · 동의. 동의는 이 기능의 동의([AiFillSettings.consentedVendor]) 또는 물어보기 동의
  /// ([ChatSettings.consentedVendor]) 중 하나면 된다. 던지지 않는다.
  Future<AiFillAvailability> availability() async {
    try {
      if (!_fill.enabled) return const AiFillAvailability.unavailable();
      final hasKey = await _settings.hasApiKey();
      final vendor = _settings.connectedVendor;
      if (!hasKey || vendor == null) {
        return const AiFillAvailability.unavailable();
      }
      if (_fill.consentedVendor != vendor &&
          _settings.consentedVendor != vendor) {
        return AiFillAvailability.needsConsent(vendor);
      }
      return AiFillAvailability.ready(vendor);
    } catch (_) {
      return const AiFillAvailability.unavailable();
    }
  }

  /// 첫 사용 동의 — [vendor] 로 보내도 된다.
  Future<void> consent(ChatVendor vendor) =>
      _safe(() => _fill.setConsentedVendor(vendor));

  /// 첫 사용 동의에서 '안 함' — 끈다(물어보기 설정에서 다시 켠다).
  Future<void> decline() => _safe(() => _fill.setEnabled(false));

  /// [text] 로 [form] 을 채운다. 준비가 안 됐거나 실패하면 [AiFillResult.failed].
  Future<AiFillResult<D>> fill<D extends AiFillDraft>(
    AiFillForm<D> form,
    String text,
  ) async {
    if (text.trim().isEmpty) return AiFillResult<D>.failed();
    try {
      final draft = await _fillOnce(form, text).timeout(timeout);
      return draft == null
          ? AiFillResult<D>.failed()
          : AiFillResult<D>.filled(draft);
    } catch (_) {
      return AiFillResult<D>.failed();
    }
  }

  Future<D?> _fillOnce<D extends AiFillDraft>(
    AiFillForm<D> form,
    String text,
  ) async {
    if (await availability() is! AiFillReady) return null;
    final apiKey = await _settings.apiKey();
    final vendor = _settings.connectedVendor;
    if (apiKey == null || vendor == null) return null;

    final models = _catalog.vendor == vendor ? _catalog.models : <ModelInfo>[];
    final modelId = draftModelOf(vendor, models);
    final request = ModelRequest(
      apiKey: apiKey,
      model: modelId,
      system: AiFillPrompt.system(form),
      messages: [ChatMessage.user(AiFillPrompt.user(text, _clock.now()))],
      tools: [form.spec],
      maxOutputTokens: maxOutputTokens,
      thinking: false,
    );

    ModelCompleted? done;
    try {
      await for (final event in _registry.of(vendor).stream(request)) {
        if (event is ModelCompleted) done = event;
      }
    } on ChatModelException catch (e) {
      if (e.kind == ChatModelErrorKind.invalidKey) {
        unawaited(
          _safe(
            () => _settings.setKeyStatus(ChatKeyStatus.invalid, forKey: apiKey),
          ),
        );
      }
      return null;
    }
    if (done == null) return null;
    _recordUsage(vendor, modelId, done);
    if (done.stop == StopKind.refusal) return null;
    for (final part in done.message.parts) {
      if (part is ToolCallPart && part.name == form.name) {
        return switch (await form.fill(part.input)) {
          AiFillFilled(:final draft) => draft,
          AiFillRejected() => null,
        };
      }
    }
    return null;
  }

  /// 기다리지 않고 오류를 삼킨다.
  void _recordUsage(ChatVendor vendor, String model, ModelCompleted event) {
    final usage = event.usage;
    if (usage == null) return;
    final record = ChatUsageRecord(
      at: _clock.now(),
      questionKey: _ids.newId(),
      vendor: vendor,
      model: model,
      fastMode: false,
      purpose: ChatUsagePurpose.aiFill,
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

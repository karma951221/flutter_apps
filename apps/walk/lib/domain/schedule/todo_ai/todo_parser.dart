import 'dart:async';

import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../chat/chat_connection.dart';
import '../../chat/chat_model.dart';
import '../../chat/chat_model_catalog.dart';
import '../../chat/chat_model_rules.dart';
import '../../chat/chat_settings.dart';
import '../../chat/chat_usage_log.dart';
import '../../chat/chat_vendor.dart';
import '../entity/todo_item.dart';
import '../repository/schedule_preferences.dart';
import 'todo_parse_prompt.dart';

part 'todo_parser.freezed.dart';

/// 할 일 AI 정리를 할 수 있는가 — 키 · 설정 · 동의 상태.
@freezed
sealed class TodoAiAvailability with _$TodoAiAvailability {
  /// 키가 없거나 일정 설정에서 껐다 — 적은 그대로 넣는다.
  const factory TodoAiAvailability.unavailable() = TodoAiUnavailable;

  /// [vendor] 로의 전송 동의가 없다 — 한 번 묻는다.
  const factory TodoAiAvailability.needsConsent(ChatVendor vendor) =
      TodoAiConsentNeeded;

  /// [vendor] 로 보낼 수 있다.
  const factory TodoAiAvailability.ready(ChatVendor vendor) = TodoAiReady;
}

/// AI 정리의 결과.
@freezed
sealed class TodoParseResult with _$TodoParseResult {
  /// 항목 하나 이상.
  const factory TodoParseResult.items(List<TodoDraft> drafts) = TodoParsed;

  /// 준비 안 됨 · 호출 · 형식 실패 · 빈 결과.
  const factory TodoParseResult.failed() = TodoParseFailed;
}

/// 짧게 적은 글을 할 일 항목으로 나눈다(스펙 2026-12-06 §5).
///
/// `StoryClassifier` 처럼 세션과 따로 돈다 — 연결 벤더의 초안 모델([draftModelOf])로 도구 · 생각 없이
/// 한 라운드. 보내는 것은 적은 글과 오늘 날짜뿐. **던지지 않는다**.
@lazySingleton
class TodoParser {
  TodoParser(
    this._registry,
    this._settings,
    this._catalog,
    this._prefs,
    this._usage,
    this._ids,
    this._clock,
  );

  final ChatModelRegistry _registry;
  final ChatSettings _settings;
  final ChatModelCatalog _catalog;
  final SchedulePreferences _prefs;
  final ChatUsageLog _usage;
  final IdGenerator _ids;
  final Clock _clock;

  static const maxOutputTokens = 600;

  static const defaultTimeout = Duration(seconds: 10);

  /// [defaultTimeout]. 테스트만 줄인다.
  Duration timeout = defaultTimeout;

  /// 키 · 설정 · 동의. 동의는 이 기능의 동의([SchedulePreferences.todoAiVendor]) 또는 물어보기 동의
  /// ([ChatSettings.consentedVendor]) 중 하나면 된다. 던지지 않는다.
  Future<TodoAiAvailability> availability() async {
    if (!_prefs.todoAiEnabled) return const TodoAiAvailability.unavailable();
    final bool hasKey;
    try {
      hasKey = await _settings.hasApiKey();
    } catch (_) {
      return const TodoAiAvailability.unavailable();
    }
    final vendor = _settings.connectedVendor;
    if (!hasKey || vendor == null) {
      return const TodoAiAvailability.unavailable();
    }
    if (_prefs.todoAiVendor != vendor && _settings.consentedVendor != vendor) {
      return TodoAiAvailability.needsConsent(vendor);
    }
    return TodoAiAvailability.ready(vendor);
  }

  /// 첫 사용 동의 — [vendor] 로 보내도 된다.
  Future<void> consent(ChatVendor vendor) => _prefs.setTodoAiVendor(vendor);

  /// 첫 사용 동의에서 '안 함' — 끈다(일정 설정에서 다시 켠다).
  Future<void> decline() => _prefs.setTodoAiEnabled(false);

  Future<TodoParseResult> parse(String text, {String? locale}) async {
    if (text.trim().isEmpty) return const TodoParseResult.failed();
    try {
      final drafts = await _parse(text, locale).timeout(timeout);
      if (drafts == null || drafts.isEmpty) {
        return const TodoParseResult.failed();
      }
      return TodoParseResult.items(drafts);
    } catch (_) {
      return const TodoParseResult.failed();
    }
  }

  Future<List<TodoDraft>?> _parse(String text, String? locale) async {
    if (await availability() is! TodoAiReady) return null;
    final apiKey = await _settings.apiKey();
    final vendor = _settings.connectedVendor;
    if (apiKey == null || vendor == null) return null;

    final models = _catalog.vendor == vendor ? _catalog.models : <ModelInfo>[];
    final modelId = draftModelOf(vendor, models);
    final request = ModelRequest(
      apiKey: apiKey,
      model: modelId,
      system: TodoParsePrompt.system(locale),
      messages: [ChatMessage.user(TodoParsePrompt.user(text, _clock.now()))],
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
    final out = done.message.parts.whereType<TextPart>().map((p) => p.text);
    return TodoParsePrompt.parse(out.join());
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
      purpose: ChatUsagePurpose.todoParse,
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

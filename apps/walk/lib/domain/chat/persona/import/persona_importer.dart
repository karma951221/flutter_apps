import 'dart:async';

import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../chat_connection.dart';
import '../../chat_model.dart';
import '../../chat_model_catalog.dart';
import '../../chat_model_rules.dart';
import '../../chat_settings.dart';
import '../../chat_usage_log.dart';
import '../../chat_vendor.dart';
import '../persona_learner.dart';
import '../persona_repository.dart';
import '../persona_settings.dart';
import '../persona_trait.dart';
import 'persona_import_prompt.dart';
import 'persona_source.dart';

part 'persona_importer.freezed.dart';

/// 성향 후보 뽑기의 결과.
@freezed
sealed class PersonaSuggestResult with _$PersonaSuggestResult {
  /// 뽑은 후보(지운 항목은 뺐다, 같은 글이 있으면 [PersonaCandidate.existingId]). 비어 있을 수 있다.
  const factory PersonaSuggestResult.candidates(
    List<PersonaCandidate> candidates,
  ) = PersonaSuggestCandidates;

  /// 키 · 전송 동의가 없다.
  const factory PersonaSuggestResult.notReady() = PersonaSuggestNotReady;

  /// 키가 거절됐다.
  const factory PersonaSuggestResult.invalidKey() = PersonaSuggestInvalidKey;

  /// 네트워크 · 한도 · 응답을 못 읽음.
  const factory PersonaSuggestResult.failed() = PersonaSuggestFailed;
}

/// 저장 결과 — 넣은 것 · 이미 있어 유효기간만 새로 한 것 · 자리가 없어 뺀 것.
typedef PersonaImportSaved = ({int added, int refreshed, int skipped});

/// "AI가 아는 나" 글에서 가져오기(설계 2026-12-19 import §5 · §6). 화면이 글을 받아 온 뒤 부른다.
@lazySingleton
class PersonaImporter {
  PersonaImporter(
    this._registry,
    this._settings,
    this._catalog,
    this._persona,
    this._personaSettings,
    this._learner,
    this._usage,
    this._ids,
    this._clock,
  );

  final ChatModelRegistry _registry;
  final ChatSettings _settings;
  final ChatModelCatalog _catalog;
  final PersonaRepository _persona;
  final PersonaSettings _personaSettings;
  final PersonaLearner _learner;
  final ChatUsageLog _usage;
  final IdGenerator _ids;
  final Clock _clock;

  /// 키가 있고 연결 벤더에 전송 동의를 했나.
  Future<bool> ready() async => await _keyAndVendor() != null;

  Future<(String, ChatVendor)?> _keyAndVendor() async {
    final vendor = _settings.connectedVendor;
    if (vendor == null || _settings.consentedVendor != vendor) return null;
    final key = await _settings.apiKey();
    if (key == null) return null;
    return (key, vendor);
  }

  /// [docs](이미 [clampSourceDocs] 를 거친 글)에서 후보를 뽑는다. 던지지 않는다.
  Future<PersonaSuggestResult> suggest(List<SourceDoc> docs) async {
    try {
      final ready = await _keyAndVendor();
      if (ready == null) return const PersonaSuggestResult.notReady();
      final (apiKey, vendor) = ready;
      final traits = await _persona.all();
      final forgotten = _personaSettings.forgotten;
      final models = _catalog.vendor == vendor
          ? _catalog.models
          : <ModelInfo>[];
      final modelId = draftModelOf(vendor, models);
      final request = ModelRequest(
        apiKey: apiKey,
        model: modelId,
        system: PersonaImportPrompt.system(single: docs.length == 1),
        messages: [
          ChatMessage.user(
            PersonaImportPrompt.user(
              docs: docs,
              traits: traits,
              forgotten: forgotten,
            ),
          ),
        ],
        tools: const [],
        maxOutputTokens: PersonaImportPrompt.maxOutputTokens,
        thinking: false,
      );
      ModelCompleted? done;
      try {
        await for (final event in _registry.of(vendor).stream(request)) {
          if (event is ModelCompleted) {
            done = event;
            _recordUsage(vendor, modelId, event);
          }
        }
      } on ChatModelException catch (e) {
        if (e.kind == ChatModelErrorKind.invalidKey) {
          unawaited(
            _safe(
              () =>
                  _settings.setKeyStatus(ChatKeyStatus.invalid, forKey: apiKey),
            ),
          );
          return const PersonaSuggestResult.invalidKey();
        }
        return const PersonaSuggestResult.failed();
      }
      if (done == null || done.stop == StopKind.refusal) {
        return const PersonaSuggestResult.failed();
      }
      final parsed = PersonaImportPrompt.parse(
        done.message.parts.whereType<TextPart>().map((p) => p.text).join(),
      );
      if (parsed == null) return const PersonaSuggestResult.failed();
      final gone = forgotten.toSet();
      final byKey = {for (final t in traits) personaTextKey(t.text): t.id};
      return PersonaSuggestResult.candidates([
        for (final c in parsed)
          if (!gone.contains(personaTextKey(c.text)))
            c.copyWith(existingId: byKey[personaTextKey(c.text)]),
      ]);
    } on Object catch (_) {
      return const PersonaSuggestResult.failed();
    }
  }

  /// 지금 넣을 수 있는 새 항목 수(30 − 지금 개수).
  Future<int> freeSlots() async {
    final count = (await _persona.all()).length;
    return count >= maxPersonaTraits ? 0 : maxPersonaTraits - count;
  }

  /// 고른 후보를 저장한다(설계 import §6). 같은 글이 있으면 강도 `max(지금, 2)` · 마지막 확인만 새로,
  /// 없으면 강도 2 로 넣되 빈 자리만큼만 — 기존 항목을 밀어내지 않는다. 지운 글은 넣지 않는다.
  Future<PersonaImportSaved> save(List<PersonaCandidate> chosen) =>
      _learner.serialized(() async {
        final now = _clock.now();
        final current = await _persona.all();
        final byKey = {for (final t in current) personaTextKey(t.text): t};
        final gone = _personaSettings.forgotten.toSet();
        var free = maxPersonaTraits - current.length;
        var added = 0, refreshed = 0, skipped = 0;
        final done = <String>{};
        for (final c in chosen) {
          final text = normalizePersonaText(c.text);
          final key = personaTextKey(text);
          if (text.isEmpty || gone.contains(key) || !done.add(key)) continue;
          if (byKey[key] case final existing?) {
            final effective = existing.effectiveStrength(now);
            await _persona.update(
              existing.copyWith(
                strength: effective < personaPromptThreshold
                    ? personaPromptThreshold
                    : effective,
                lastSeenAt: now,
              ),
            );
            refreshed++;
            continue;
          }
          if (free <= 0) {
            skipped++;
            continue;
          }
          await _persona.add(
            (category: c.category, text: text),
            now: now,
            strength: personaPromptThreshold,
          );
          free--;
          added++;
        }
        return (added: added, refreshed: refreshed, skipped: skipped);
      });

  void _recordUsage(ChatVendor vendor, String model, ModelCompleted event) {
    final usage = event.usage;
    if (usage == null) return;
    final record = ChatUsageRecord(
      at: _clock.now(),
      questionKey: _ids.newId(),
      vendor: vendor,
      model: model,
      fastMode: false,
      purpose: ChatUsagePurpose.personaImport,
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

  static Future<bool> _safe(FutureOr<void> Function() run) async {
    try {
      await run();
      return true;
    } catch (_) {
      return false;
    }
  }
}

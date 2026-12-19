import 'dart:async';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../chat_connection.dart';
import '../chat_history_settings.dart';
import '../chat_model.dart';
import '../chat_model_catalog.dart';
import '../chat_model_rules.dart';
import '../chat_settings.dart';
import '../chat_style_settings.dart';
import '../chat_usage_log.dart';
import '../chat_vendor.dart';
import '../repository/chat_history_repository.dart';
import '../repository/wiki_repository.dart';
import '../wiki/wiki_index.dart';
import 'persona_prompt.dart';
import 'persona_repository.dart';
import 'persona_settings.dart';
import 'persona_source_store.dart';
import 'persona_trait.dart';

/// [PersonaLearner.run] 한 번의 결과(테스트 · 계측용).
enum PersonaLearnOutcome {
  /// 조건이 맞지 않거나 배울 것이 없어 부르지 않았다.
  skipped,

  /// 불러서 반영했다(바뀐 것이 없어도).
  applied,

  /// 응답을 읽지 못했다 · 거절 — 같은 묶음이 [PersonaLearner.maxAttempts] 번이면 넘긴다.
  unparsable,

  /// 키 · 네트워크 등 — 표시 없이 다음 기회에.
  failed,
}

/// "AI가 아는 나" 배우기(설계 2026-12-19 §4). 대화를 떠날 때 [ChatMemorizer] 다음에 불린다.
///
/// 아직 배우지 않은 답 평가와, 돌아보지 않은 새 대화 턴을 **요청 한 번**에 초안 모델로 보내
/// 프로필 동작(add · reinforce · weaken · revise)을 받아 **확인 없이** 반영한다.
/// 자동 기억 스위치와 상관없이 자기 스위치([PersonaSettings.learn])만 본다. 벤더 · 전송 동의 · 키 ·
/// [canRun](잠김) 조건은 자동 기억과 같다. 임시 대화는 저장되지 않아 대상이 아니다. 던지지 않는다.
@lazySingleton
class PersonaLearner {
  PersonaLearner(
    this._registry,
    this._settings,
    this._catalog,
    this._history,
    this._historySettings,
    this._wiki,
    this._store,
    this._persona,
    this._personaSettings,
    this._usage,
    this._ids,
    this._clock, {
    ChatStyleSettings? style,
  }) : _style = style;

  final ChatModelRegistry _registry;
  final ChatSettings _settings;
  final ChatModelCatalog _catalog;
  final ChatHistoryRepository _history;
  final ChatHistorySettings _historySettings;
  final WikiRepository _wiki;
  final PersonaSourceStore _store;
  final PersonaRepository _persona;
  final PersonaSettings _personaSettings;
  final ChatUsageLog _usage;
  final IdGenerator _ids;
  final Clock _clock;
  final ChatStyleSettings? _style;

  /// 한 번에 보내는 평가 턴 수.
  static const feedbackBatch = 8;

  /// 한 번에 돌아보는 대화 수와 대화마다 보내는 최근 턴 수.
  static const conversationBatch = 3;
  static const turnsPerConversation = 10;

  /// 같은 묶음이 이만큼 못 읽히면 배운 것으로 넘긴다. 앱을 다시 켜면 센 것은 사라진다.
  static const maxAttempts = 3;

  static const maxOutputTokens = 800;

  Future<void>? _running;
  bool _again = false;
  Future<void>? _writing;

  /// 성향 저장소에 쓰는 일을 한 줄로 세운다 — 배우기 반영과 글에서 가져오기 저장이 겹치면
  /// 상한 · 중복 판정이 어긋나서다. [run] 이 던져도 다음 일은 돈다.
  Future<T> serialized<T>(Future<T> Function() run) async {
    final previous = _writing;
    final done = Completer<void>();
    _writing = done.future;
    try {
      if (previous != null) await previous;
      return await run();
    } finally {
      done.complete();
      if (identical(_writing, done.future)) _writing = null;
    }
  }

  final _failures = <String, int>{};

  /// 지금 돌고 있는 배우기(없으면 바로 끝나는 Future). 테스트가 기다린다.
  Future<void> get idle => _running ?? Future.value();

  /// 배울 것이 있으면 돈다. 돌고 있으면 끝난 뒤 한 번 더 돈다.
  Future<void> run({bool Function()? canRun}) {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    final future = _loop(canRun).whenComplete(() => _running = null);
    _running = future;
    return future;
  }

  /// 스위치. 켤 때는 지금까지의 대화 · 평가를 돌아본 것으로 둔다 — 꺼 둔 동안 것은 배우지 않는다.
  Future<void> setEnabled(bool value) async {
    if (value && !_personaSettings.learn) {
      try {
        await _store.markAllSeen();
      } on Object catch (_) {}
    }
    await _personaSettings.setLearn(value);
  }

  Future<void> _loop(bool Function()? canRun) async {
    do {
      _again = false;
      try {
        await once(canRun: canRun);
      } on Object catch (_) {
        // 조용히 넘어간다 — 다음 기회에 다시.
      }
    } while (_again);
  }

  /// 키 · 동의가 갖춰졌으면 (키, 벤더).
  Future<(String, ChatVendor)?> _ready(bool Function()? canRun) async {
    if (!_personaSettings.learn) return null;
    if (canRun != null && !canRun()) return null;
    final vendor = _settings.connectedVendor;
    if (vendor == null || _settings.consentedVendor != vendor) return null;
    final key = await _settings.apiKey();
    if (key == null) return null;
    return (key, vendor);
  }

  /// 한 묶음을 배운다. 테스트는 이것을 직접 부른다.
  Future<PersonaLearnOutcome> once({bool Function()? canRun}) async {
    final ready = await _ready(canRun);
    if (ready == null) return PersonaLearnOutcome.skipped;
    final (apiKey, vendor) = ready;

    final feedback = await _store.pendingFeedback(limit: feedbackBatch);
    final rated = {for (final f in feedback) '${f.conversationId}#${f.seq}'};
    final backlog = await _store.backlog(limit: conversationBatch);
    final conversations = <List<PersonaTurnText>>[];
    final seen = <(String, int)>[];
    for (final item in backlog) {
      final turns = await _history.turns(item.conversationId);
      final fresh = [
        for (final t in turns)
          if (t.seq > item.personaSeq) t,
      ];
      if (fresh.isEmpty) {
        await _store.markSeen(item.conversationId, item.lastSeq);
        continue;
      }
      seen.add((item.conversationId, fresh.last.seq));
      final recent = fresh.length > turnsPerConversation
          ? fresh.sublist(fresh.length - turnsPerConversation)
          : fresh;
      final texts = [
        for (final t in recent)
          if (!rated.contains('${t.conversationId}#${t.seq}') &&
              t.answer.trim().isNotEmpty)
            (question: t.question, answer: t.answer),
      ];
      if (texts.isNotEmpty) conversations.add(texts);
    }

    final now = _clock.now();
    final traits = await _prune(await _persona.all(), now);
    if (feedback.isEmpty && conversations.isEmpty) {
      for (final (id, seq) in seen) {
        await _store.markSeen(id, seq);
      }
      return PersonaLearnOutcome.skipped;
    }

    final notes = await _wiki.all();
    final index = buildWikiIndex(notes, _historySettings.wikiIndexSize);
    final models = _catalog.vendor == vendor ? _catalog.models : <ModelInfo>[];
    final modelId = draftModelOf(vendor, models);
    final request = ModelRequest(
      apiKey: apiKey,
      model: modelId,
      system: PersonaPrompt.system,
      messages: [
        ChatMessage.user(
          PersonaPrompt.user(
            traits: traits,
            now: now,
            forgotten: _personaSettings.forgotten,
            wikiIndex: index.lines,
            feedback: feedback,
            conversations: conversations,
            toneSet: (_style?.tone ?? ChatTone.standard) != ChatTone.standard,
          ),
        ),
      ],
      tools: const [],
      maxOutputTokens: maxOutputTokens,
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
            () => _settings.setKeyStatus(ChatKeyStatus.invalid, forKey: apiKey),
          ),
        );
      }
      return PersonaLearnOutcome.failed;
    }
    if (done == null) return PersonaLearnOutcome.failed;

    final signature = [
      for (final f in feedback)
        '${f.conversationId}#${f.seq}#${f.feedback.ratedAt}',
      for (final (id, seq) in seen) '$id@$seq',
    ].join('|');
    final ops = done.stop == StopKind.refusal
        ? null
        : PersonaPrompt.parse(
            done.message.parts.whereType<TextPart>().map((p) => p.text).join(),
          );
    if (ops == null) {
      final n = (_failures[signature] ?? 0) + 1;
      _failures[signature] = n;
      if (n >= maxAttempts) {
        _failures.remove(signature);
        await _markDone(feedback, seen);
      }
      return PersonaLearnOutcome.unparsable;
    }
    // 배우는 사이 잠겼으면 쓰지 않는다 — 다음 기회에 다시.
    if (canRun != null && !canRun()) return PersonaLearnOutcome.skipped;
    await serialized(() async {
      await apply(ops, await _persona.all(), _clock.now());
    });
    _failures.remove(signature);
    await _markDone(feedback, seen);
    return PersonaLearnOutcome.applied;
  }

  Future<void> _markDone(
    List<PendingFeedback> feedback,
    List<(String, int)> seen,
  ) async {
    await _store.markFeedbackLearned([
      for (final f in feedback)
        (
          conversationId: f.conversationId,
          seq: f.seq,
          rating: f.feedback.rating,
        ),
    ]);
    for (final (id, seq) in seen) {
      await _store.markSeen(id, seq);
    }
  }

  /// effective 강도가 0 이하인 항목을 지우고 남은 것을 돌려준다(지운 성향에는 넣지 않는다).
  Future<List<PersonaTrait>> _prune(
    List<PersonaTrait> traits,
    DateTime now,
  ) async {
    final kept = <PersonaTrait>[];
    for (final t in traits) {
      if (t.effectiveStrength(now) <= 0) {
        await _persona.delete(t.id);
      } else {
        kept.add(t);
      }
    }
    return kept;
  }

  /// 동작을 반영한다(설계 §4.4). 한 항목에는 한 번의 동작만.
  Future<void> apply(
    List<PersonaOp> ops,
    List<PersonaTrait> current,
    DateTime now,
  ) async {
    final byId = {for (final t in current) t.id: t};
    final forgotten = _personaSettings.forgotten.toSet();
    final touched = <int>{};

    Future<void> reinforce(PersonaTrait t) async {
      if (!touched.add(t.id)) return;
      final next = t.copyWith(
        strength: (t.effectiveStrength(now) + 1).clamp(
          minPersonaStrength,
          maxPersonaStrength,
        ),
        evidenceCount: t.evidenceCount + 1,
        lastSeenAt: now,
      );
      byId[t.id] = next;
      await _persona.update(next);
    }

    PersonaTrait? sameText(String text) {
      final key = personaTextKey(text);
      for (final t in byId.values) {
        if (personaTextKey(t.text) == key) return t;
      }
      return null;
    }

    for (final op in ops) {
      try {
        switch (op) {
          case PersonaAddOp(:final draft):
            final text = normalizePersonaText(draft.text);
            if (text.isEmpty || forgotten.contains(personaTextKey(text))) {
              continue;
            }
            if (sameText(text) case final existing?) {
              await reinforce(existing);
              continue;
            }
            while (byId.length >= maxPersonaTraits) {
              final victim = _weakest(byId.values, now);
              byId.remove(victim.id);
              await _persona.delete(victim.id);
            }
            final added = await _persona.add((
              category: draft.category,
              text: text,
            ), now: now);
            byId[added.id] = added;
            touched.add(added.id);
          case PersonaReinforceOp(:final id):
            if (byId[id] case final t?) await reinforce(t);
          case PersonaWeakenOp(:final id):
            final t = byId[id];
            if (t == null || !touched.add(id)) continue;
            final next = t.copyWith(strength: t.strength - 1);
            if (next.effectiveStrength(now) <= 0) {
              byId.remove(id);
              await _persona.delete(id);
            } else {
              byId[id] = next;
              await _persona.update(next);
            }
          case PersonaReviseOp(:final id, :final text):
            final t = byId[id];
            final clean = normalizePersonaText(text);
            if (t == null || clean.isEmpty || !touched.add(id)) continue;
            if (forgotten.contains(personaTextKey(clean))) continue;
            final next = t.copyWith(
              text: clean,
              strength: t
                  .effectiveStrength(now)
                  .clamp(minPersonaStrength, maxPersonaStrength),
              evidenceCount: t.evidenceCount + 1,
              lastSeenAt: now,
            );
            byId[id] = next;
            await _persona.update(next);
        }
      } on Object catch (_) {
        // 한 동작의 실패는 그 동작만 버린다.
      }
    }
  }

  /// 넘칠 때 버릴 항목 — effective 강도 낮은 것, 같으면 마지막 확인이 오래된 것.
  static PersonaTrait _weakest(Iterable<PersonaTrait> traits, DateTime now) =>
      traits.reduce((a, b) {
        final sa = a.effectiveStrength(now);
        final sb = b.effectiveStrength(now);
        if (sa != sb) return sa < sb ? a : b;
        return a.lastSeenAt.isBefore(b.lastSeenAt) ? a : b;
      });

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
      purpose: ChatUsagePurpose.personaLearn,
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

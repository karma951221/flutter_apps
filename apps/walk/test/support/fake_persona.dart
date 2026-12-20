import 'dart:async';

import 'package:walk/domain/chat/persona/answer_feedback.dart';
import 'package:walk/domain/chat/persona/answer_feedback_repository.dart';
import 'package:walk/domain/chat/persona/persona_repository.dart';
import 'package:walk/domain/chat/persona/persona_settings.dart';
import 'package:walk/domain/chat/persona/persona_source_store.dart';
import 'package:walk/domain/chat/persona/persona_trait.dart';

/// 메모리 위 [PersonaRepository]. 순서는 강도 높은 순 → 마지막 확인 최근 순.
class FakePersonaRepository implements PersonaRepository {
  FakePersonaRepository([List<PersonaTrait> traits = const []])
    : stored = [...traits];

  /// 테스트가 직접 넣어도 된다 — 새 id 는 그때의 최대 id 다음.
  final List<PersonaTrait> stored;
  int get _nextId => stored.fold(0, (m, t) => t.id > m ? t.id : m) + 1;
  final _changes = StreamController<void>.broadcast();

  List<PersonaTrait> _sorted() => [...stored]
    ..sort((a, b) {
      final s = b.strength.compareTo(a.strength);
      return s != 0 ? s : b.lastSeenAt.compareTo(a.lastSeenAt);
    });

  @override
  Stream<List<PersonaTrait>> watchAll() async* {
    yield _sorted();
    await for (final _ in _changes.stream) {
      yield _sorted();
    }
  }

  @override
  Future<List<PersonaTrait>> all() async => _sorted();

  @override
  Future<PersonaTrait> add(
    PersonaTraitDraft draft, {
    required DateTime now,
    int strength = minPersonaStrength,
  }) async {
    final t = PersonaTrait(
      id: _nextId,
      category: draft.category,
      text: draft.text,
      strength: strength,
      evidenceCount: 1,
      createdAt: now,
      lastSeenAt: now,
    );
    stored.add(t);
    _changes.add(null);
    return t;
  }

  @override
  Future<void> update(PersonaTrait trait) async {
    final i = stored.indexWhere((t) => t.id == trait.id);
    if (i < 0) return;
    stored[i] = trait.copyWith(createdAt: stored[i].createdAt);
    _changes.add(null);
  }

  @override
  Future<void> restore(PersonaTrait trait) async {
    stored
      ..removeWhere((t) => t.id == trait.id)
      ..add(trait);
    _changes.add(null);
  }

  @override
  Future<void> delete(int id) async {
    stored.removeWhere((t) => t.id == id);
    _changes.add(null);
  }

  @override
  Future<void> deleteAll() async {
    stored.clear();
    _changes.add(null);
  }

  PersonaTrait? byId(int id) {
    for (final t in stored) {
      if (t.id == id) return t;
    }
    return null;
  }
}

class FakePersonaSettings implements PersonaSettings {
  @override
  bool learn = true;

  @override
  List<String> forgotten = [];

  @override
  Future<void> setLearn(bool value) async => learn = value;

  @override
  bool importConsented = false;

  @override
  Future<void> setImportConsented() async => importConsented = true;

  @override
  Future<void> forget(String text) async {
    final key = personaTextKey(text);
    forgotten = [...forgotten.where((t) => t != key), key];
  }

  @override
  Future<void> unforget(String text) async {
    final key = personaTextKey(text);
    forgotten = [...forgotten.where((t) => t != key)];
  }
}

/// 메모리 위 [PersonaSourceStore]. 테스트가 [pending] · [backlogs] 를 직접 채운다.
class FakePersonaSourceStore implements PersonaSourceStore {
  List<PendingFeedback> pending = [];
  List<PersonaBacklog> backlogs = [];
  final learned = <LearnedFeedback>[];
  final seen = <(String, int)>[];
  int markAllCalls = 0;

  @override
  Future<List<PendingFeedback>> pendingFeedback({required int limit}) async =>
      pending.take(limit).toList();

  @override
  Future<void> markFeedbackLearned(List<LearnedFeedback> items) async {
    learned.addAll(items);
    final done = {for (final i in items) '${i.conversationId}#${i.seq}'};
    pending = [
      for (final p in pending)
        if (!done.contains('${p.conversationId}#${p.seq}')) p,
    ];
  }

  @override
  Future<List<PersonaBacklog>> backlog({required int limit}) async =>
      backlogs.take(limit).toList();

  @override
  Future<void> markSeen(String conversationId, int seq) async {
    seen.add((conversationId, seq));
    backlogs = [
      for (final b in backlogs)
        if (b.conversationId != conversationId)
          b
        else if (b.lastSeq > seq)
          (conversationId: conversationId, personaSeq: seq, lastSeq: b.lastSeq),
    ];
  }

  @override
  Future<void> markAllSeen() async {
    markAllCalls++;
    pending = [];
    backlogs = [];
  }
}

/// 메모리 위 [AnswerFeedbackRepository]. [fail] 이면 쓰기가 던진다.
class FakeAnswerFeedbackRepository implements AnswerFeedbackRepository {
  final byConversation = <String, Map<int, AnswerFeedback>>{};
  final writes = <(String, int, AnswerFeedback?, bool)>[];
  bool fail = false;

  @override
  Future<Map<int, AnswerFeedback>> forConversation(String id) async => {
    ...?byConversation[id],
  };

  @override
  Future<void> setFeedback(
    String conversationId,
    int seq,
    AnswerFeedback? feedback, {
    bool relearn = false,
  }) async {
    if (fail) throw StateError('write failed');
    writes.add((conversationId, seq, feedback, relearn));
    final map = byConversation.putIfAbsent(conversationId, () => {});
    if (feedback == null) {
      map.remove(seq);
    } else {
      map[seq] = feedback;
    }
  }
}

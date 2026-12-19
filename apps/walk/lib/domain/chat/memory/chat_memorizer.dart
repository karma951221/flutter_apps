import 'dart:async';

import 'package:injectable/injectable.dart';

import '../chat_settings.dart';
import '../repository/chat_history_repository.dart';
import '../repository/wiki_repository.dart';
import '../usecase/wiki_distiller.dart';
import 'chat_memory_settings.dart';
import 'chat_memory_store.dart';
import 'memory_notices.dart';
import 'memory_writer.dart';

/// 대화 자동 기억(2026-11-21). 저장된 대화에서 마지막 정리 뒤에 쌓인 턴을 [WikiDistiller.memorize]
/// 로 정리해 **확인 없이** 위키에 반영한다(새 메모 · 기존 메모 갱신).
///
/// 화면은 대화를 떠날 때(새 대화 · 다른 대화 열기 · 탭 이동 · 앱 백그라운드) [run] 을 부른다.
/// 한 번에 정리 안 된 대화([ChatMemoryStore.backlog]) 최근 [batch] 개를 돈다 — 실패 · 잠금 ·
/// 키 없음이면 표시를 남기지 않으니 다음 기회에 다시 돈다. 임시 대화는 저장되지 않아 대상이 아니다.
/// 위키에 쓴 수는 [MemoryNotices] 에 더한다(셸이 조용히 알린다, 2026-12-16). 던지지 않는다.
@lazySingleton
class ChatMemorizer {
  ChatMemorizer(
    this._distiller,
    this._store,
    this._history,
    this._wiki,
    this._settings,
    this._memory,
    this._notices,
  );

  final WikiDistiller _distiller;
  final ChatMemoryStore _store;
  final ChatHistoryRepository _history;
  final WikiRepository _wiki;
  final ChatSettings _settings;
  final ChatMemorySettings _memory;
  final MemoryNotices _notices;

  /// 한 번의 [run] 이 정리하는 대화 수.
  static const batch = 3;

  /// 앞 맥락으로 붙이는 이미 정리한 턴 수.
  static const earlierTurns = 2;

  /// 같은 (대화, 마지막 턴)이 이만큼 실패하면(응답을 못 읽음 등) 정리한 것으로 넘긴다 — 같은
  /// 요청에 비용을 끝없이 쓰지 않게. 앱을 다시 켜면 센 것은 사라진다.
  static const maxAttempts = 3;

  Future<void>? _running;
  bool _again = false;

  /// 다음 바퀴를 스위치와 상관없이 돌린다([run] 의 force).
  bool _forceAgain = false;
  final _failures = <String, int>{};

  /// 지금 돌고 있는 정리(없으면 바로 끝나는 Future). 테스트가 기다린다.
  Future<void> get idle => _running ?? Future.value();

  /// 정리할 대화가 있으면 돈다. 돌고 있으면 끝난 뒤 한 번 더 돈다. [canRun] 이 false 면
  /// (잠김 등) 시작하지 않고, 대화 사이마다 다시 본다.
  ///
  /// [force] 는 위키 화면의 [지금 정리] — 자동 기억 스위치가 꺼져 있어도 돈다(키 · 동의 · 잠금은 본다).
  Future<void> run({bool Function()? canRun, bool force = false}) {
    if (_running case final running?) {
      _again = true;
      _forceAgain = _forceAgain || force;
      return running;
    }
    final future = _loop(canRun, force).whenComplete(() => _running = null);
    _running = future;
    return future;
  }

  /// 자동 기억 스위치. 켤 때는 지금까지의 대화를 정리한 것으로 둔다 — 꺼 둔 동안의 대화는
  /// 돌아보지 않는다.
  Future<void> setEnabled(bool value) async {
    if (value && !_memory.autoMemory) {
      try {
        await _store.markAllMemorized();
      } on Object catch (_) {}
    }
    await _memory.setAutoMemory(value);
  }

  Future<void> _loop(bool Function()? canRun, bool force) async {
    var forced = force;
    do {
      _again = false;
      try {
        await _once(canRun, forced);
      } on Object catch (_) {
        // 조용히 넘어간다 — 다음 기회에 다시.
      }
      forced = _forceAgain;
      _forceAgain = false;
    } while (_again);
  }

  Future<bool> _ready(bool Function()? canRun, bool force) async {
    if (!force && !_memory.autoMemory) return false;
    if (canRun != null && !canRun()) return false;
    // 물어보기 전송 동의를 받은 벤더에만 — 같은 대화 글이 같은 벤더로 간다.
    return memoryConnectionReady(_settings);
  }

  Future<void> _once(bool Function()? canRun, bool force) async {
    if (!await _ready(canRun, force)) return;
    final backlog = await _store.backlog(limit: batch);
    for (final item in backlog) {
      if (!await _ready(canRun, force)) return;
      await _memorize(item, canRun);
    }
  }

  Future<void> _memorize(MemoryBacklog item, bool Function()? canRun) async {
    final turns = await _history.turns(item.conversationId);
    final fresh = [
      for (final t in turns)
        if (t.seq > item.memorizedSeq) t,
    ];
    if (fresh.isEmpty) {
      await _store.markMemorized(item.conversationId, item.lastSeq);
      return;
    }
    final lastSeq = fresh.last.seq;
    final before = [
      for (final t in turns)
        if (t.seq <= item.memorizedSeq) t,
    ];
    final earlier = before.length > earlierTurns
        ? before.sublist(before.length - earlierTurns)
        : before;
    final result = await _distiller.memorize(
      fresh: fresh,
      earlier: earlier,
      forgotten: _memory.forgottenTitles,
    );
    final key = '${item.conversationId}#$lastSeq';
    switch (result) {
      case WikiDistillCandidates(:final candidates):
        // 정리 사이 잠겼으면 쓰지 않는다 — 다음 기회에 다시.
        if (canRun != null && !canRun()) return;
        _notices.report(
          await writeMemoryCandidates(
            _wiki,
            candidates,
            forgotten: _memory.forgottenTitles,
            sourceConversationId: item.conversationId,
          ),
        );
        _failures.remove(key);
        await _store.markMemorized(item.conversationId, lastSeq);
      case WikiDistillUnparsable():
        final n = (_failures[key] ?? 0) + 1;
        _failures[key] = n;
        if (n >= maxAttempts) {
          _failures.remove(key);
          await _store.markMemorized(item.conversationId, lastSeq);
        }
      case WikiDistillFailed() || WikiDistillCancelled():
        // 키 · 네트워크 등 — 표시 없이 다음 기회에.
        break;
    }
  }
}

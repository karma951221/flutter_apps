import 'dart:async';

import 'package:characters/characters.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../chat_settings.dart';
import '../entity/wiki_note.dart';
import '../repository/wiki_repository.dart';
import '../usecase/wiki_distiller.dart';
import 'chat_memory_settings.dart';
import 'memory_notices.dart';
import 'memory_schedule.dart';
import 'memory_writer.dart';
import 'taste_signals.dart';

/// '내 취향' 프로필(2026-12-16). 일주일에 한 번, 위키 메모(제목 · 요약 · 본문, [maxMaterialChars] 안)와
/// 기기 안에서 센 기록 모음([TasteSignals])으로 고정 메모 **하나**([WikiNoteKind.tasteProfile])를
/// 만들거나 고쳐 쓴다. 메모는 위키 목록 · 색인 맨 앞에 고정되어 답할 때 늘 색인에 실린다.
///
/// 셸이 앱을 열 때 · 돌아올 때 · 잠금이 풀릴 때 [run] 을 부른다. 돌지 않는 때: '취향 프로필' 스위치
/// 꺼짐(사용자가 그 메모를 지우면 메모 화면이 끈다 — `WikiNoteCubit.delete`) · 연결 벤더 · 전송 동의 · 키 없음 · 잠김 ·
/// 마지막 시도에서 [interval] 이 안 지남. 키 · 네트워크 실패면 [retryAfterFailure] 뒤에 다시 본다.
/// 지운 제목(forgottenTitles)은 보지 않는다 — 이 메모를 끄는 길은 스위치다. 던지지 않는다.
@lazySingleton
class TasteProfiler {
  TasteProfiler(
    this._distiller,
    this._wiki,
    this._settings,
    this._memory,
    this._schedule,
    this._signals,
    this._notices,
    this._clock,
  );

  final WikiDistiller _distiller;
  final WikiRepository _wiki;
  final ChatSettings _settings;
  final ChatMemorySettings _memory;
  final MemorySchedule _schedule;
  final TasteSignals _signals;
  final MemoryNotices _notices;
  final Clock _clock;

  /// 프로필 메모 제목. 사용자가 고쳐도 다음 갱신은 그 제목을 둔다.
  static const title = '내 취향';

  /// 시도 사이 최소 간격 — 일주일에 한 번.
  static const interval = Duration(days: 7);

  /// 키 · 네트워크로 실패했을 때 다시 보는 간격.
  static const retryAfterFailure = Duration(days: 1);

  /// 자료로 싣는 위키 메모 글자 수의 합(제목 · 요약 · 본문). 최근 고친 메모부터.
  static const maxMaterialChars = 12000;

  Future<void>? _running;

  /// 지금 돌고 있는 갱신(없으면 바로 끝나는 Future). 테스트가 기다린다.
  Future<void> get idle => _running ?? Future.value();

  /// 돌 때가 되었으면 돈다. 돌고 있으면 그것을 돌려준다. [force] 는 일주일 규칙만 건너뛴다.
  Future<void> run({bool Function()? canRun, bool force = false}) {
    if (_running case final running?) return running;
    final future = _guarded(canRun, force).whenComplete(() => _running = null);
    _running = future;
    return future;
  }

  /// 스위치. 켜면 다음 기회(앱을 열거나 돌아올 때)에 바로 만든다.
  Future<void> setEnabled(bool value) async {
    if (value && !_memory.tasteProfile) {
      try {
        await _schedule.setTasteTriedAt(null);
      } on Object catch (_) {}
    }
    await _memory.setTasteProfile(value);
  }

  Future<void> _guarded(bool Function()? canRun, bool force) async {
    try {
      await _once(canRun, force);
    } on Object catch (_) {
      // 조용히 넘어간다 — 다음 기회에 다시.
    }
  }

  bool _allowed(bool Function()? canRun) => canRun == null || canRun();

  Future<void> _once(bool Function()? canRun, bool force) async {
    if (!_memory.tasteProfile || !_allowed(canRun)) return;
    final now = _clock.now();
    final tried = _schedule.tasteTriedAt;
    if (!force && tried != null && now.difference(tried) < interval) return;
    if (!await memoryConnectionReady(_settings)) return;

    final notes = await _wiki.all();
    final signals = await _signals.collect();
    if (!_allowed(canRun)) return;
    await _schedule.setTasteTriedAt(now);
    final existing = notes.where((n) => n.pinned).firstOrNull;
    final material = _material(notes, signals, existing);
    if (material == null) return;

    final result = await _distiller.profileTaste(
      material: material.text,
      noteIds: material.noteIds,
      entryIds: material.entryIds,
    );
    switch (result) {
      case WikiDistillCandidates(:final candidates):
        if (candidates.isEmpty || !_allowed(canRun)) return;
        // 그 사이 사용자가 꺼(지워) 두었으면 쓰지 않는다.
        if (!_memory.tasteProfile) return;
        _notices.report(await _write(candidates.first));
      case WikiDistillUnparsable():
        // 다음 주에 다시 — 같은 요청을 되풀이하지 않는다.
        break;
      case WikiDistillFailed() || WikiDistillCancelled():
        await _schedule.setTasteTriedAt(
          now.subtract(interval).add(retryAfterFailure),
        );
    }
  }

  /// 고정 메모를 고치거나(지금 있는 것 — 그새 생겼을 수 있어 다시 읽는다) 새로 만든다.
  Future<MemorizeOutcome> _write(WikiCandidate candidate) async {
    final (summary, body) = switch (candidate) {
      WikiCreateCandidate(:final summary, :final body) => (summary, body),
      WikiUpdateCandidate(:final summary, :final body) => (summary, body),
    };
    final pinned = (await _wiki.all()).where((n) => n.pinned).firstOrNull;
    if (pinned != null) {
      await _wiki.update(
        pinned.id,
        WikiNoteDraft(title: pinned.title, summary: summary, body: body),
      );
      return const MemorizeOutcome(updated: 1);
    }
    await _wiki.create(
      WikiNoteDraft(
        title: title,
        summary: summary,
        body: body,
        autoMemory: true,
        kind: WikiNoteKind.tasteProfile,
      ),
    );
    return const MemorizeOutcome(created: 1);
  }

  /// 프로필 요청의 자료. 위키(고정 메모 제외)와 기록 모음이 모두 비면 null.
  static ({String text, Set<int> noteIds, Set<String> entryIds})? _material(
    List<WikiNote> notes,
    List<String> signals,
    WikiNote? existing,
  ) {
    final blocks = <String>[];
    final noteIds = <int>{};
    final entryIds = <String>{};
    var used = 0;
    for (final note in notes) {
      if (note.pinned) continue;
      final block =
          '<note id="${note.id}" title="${note.title}">\n'
          '${note.summary}\n${note.body.trim()}\n</note>';
      final cost = block.characters.length;
      if (used + cost > maxMaterialChars) break;
      blocks.add(block);
      used += cost;
      noteIds.add(note.id);
      for (final link in wikiLinksIn(note.body)) {
        if (link case WikiDiaryLink(:final entryId)) entryIds.add(entryId);
      }
    }
    if (blocks.isEmpty && signals.isEmpty) return null;
    final current = existing == null
        ? ''
        : '<current_profile>\n${existing.body.trim()}\n</current_profile>\n\n'
              '지금 프로필을 자료에 맞게 고쳐 다시 써라(근거가 사라진 줄은 뺀다).\n\n';
    return (
      text:
          '$current'
          '<wiki>\n${blocks.join('\n\n')}\n</wiki>\n\n'
          '<records>\n${signals.join('\n')}\n</records>',
      noteIds: noteIds,
      entryIds: entryIds,
    );
  }
}

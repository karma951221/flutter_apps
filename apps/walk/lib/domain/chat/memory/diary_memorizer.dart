import 'dart:async';

import 'package:characters/characters.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../diary/entity/diary_entry.dart';
import '../../diary/repository/diary_repository.dart';
import '../chat_settings.dart';
import '../repository/wiki_repository.dart';
import '../usecase/wiki_distiller.dart';
import 'chat_memory_settings.dart';
import 'memory_notices.dart';
import 'memory_schedule.dart';
import 'memory_writer.dart';

/// 일기 자동 기억(2026-12-16). 하루 한 번, 마지막 정리 위치([MemorySchedule.diaryWatermark]) 뒤에
/// 쓰거나 고친 일기를 [WikiDistiller.memorizeDiary] 로 정리해 **확인 없이** 위키에 반영한다(새 메모
/// '자동' 표시 · 본문의 `[[일기:id]]` 가 출처 / 기존 메모 갱신).
///
/// 셸이 앱을 열 때 · 돌아올 때 · 일기 잠금이 풀릴 때 [run] 을 부른다. 돌지 않는 때:
/// 스위치 꺼짐 · 연결 벤더 · 전송 동의 · 키 없음 · 잠김([canRun] false — 잠긴 동안 일기를 보내지 않는다) ·
/// 마지막 시도에서 [interval] 이 안 지남.
///
/// - 처음(정리 위치 없음)에는 최근 [initialWindow] 만 본다 — 지난 일기 전부를 보내지 않게.
/// - 한 번에 [maxEntries] 편 · [maxChars] 자까지. 남은 것은 다음 날 이어서.
/// - 성공했을 때만 정리 위치를 넘긴다. 응답을 못 읽는 실패는 같은 묶음에서 [maxAttempts] 번이면
///   넘긴다(같은 요청에 비용을 끝없이 쓰지 않게). 키 · 네트워크 실패는 넘기지 않는다.
/// 위키에 쓴 수는 [MemoryNotices] 에 더한다. 던지지 않는다.
@lazySingleton
class DiaryMemorizer {
  DiaryMemorizer(
    this._distiller,
    this._diary,
    this._wiki,
    this._settings,
    this._memory,
    this._schedule,
    this._notices,
    this._clock,
  );

  final WikiDistiller _distiller;
  final DiaryRepository _diary;
  final WikiRepository _wiki;
  final ChatSettings _settings;
  final ChatMemorySettings _memory;
  final MemorySchedule _schedule;
  final MemoryNotices _notices;
  final Clock _clock;

  /// 시도 사이 최소 간격 — 하루 한 번.
  static const interval = Duration(hours: 24);

  /// 정리 위치가 없을 때(처음 · 정리 위치를 잃은 복원 뒤) 돌아보는 기간.
  static const initialWindow = Duration(days: 14);

  /// 한 번에 보내는 일기 수.
  static const maxEntries = 20;

  /// 한 번에 보내는 일기 본문 글자 수의 합. 한 편이 이보다 길면 그 편만 잘라 보낸다.
  static const maxChars = 8000;

  /// 같은 묶음이 응답을 못 읽어 이만큼 실패하면 정리한 것으로 넘긴다. 앱을 다시 켜면 센 것은 사라진다.
  static const maxAttempts = 3;

  Future<void>? _running;
  final _failures = <String, int>{};

  /// 지금 돌고 있는 정리(없으면 바로 끝나는 Future). 테스트가 기다린다.
  Future<void> get idle => _running ?? Future.value();

  /// 돌 때가 되었으면 돈다. 돌고 있으면 그것을 돌려준다. [force] 는 위키 화면의 [지금 정리] —
  /// 하루 한 번 규칙만 건너뛴다(스위치 · 키 · 동의 · 잠금은 본다).
  Future<void> run({bool Function()? canRun, bool force = false}) {
    if (_running case final running?) return running;
    final future = _guarded(canRun, force).whenComplete(() => _running = null);
    _running = future;
    return future;
  }

  /// 스위치. 다시 켤 때는 지금까지의 일기를 정리한 것으로 둔다 — 꺼 둔 동안의 일기는 보내지 않는다
  /// (끈 동안 쓴 일기를 사용자가 보내지 않으려 했을 수 있다). 처음부터 켜져 있던 사용자는 최근
  /// [initialWindow] 부터 본다.
  Future<void> setEnabled(bool value) async {
    if (value && !_memory.diaryMemory) {
      try {
        await _schedule.setDiaryWatermark(_clock.now());
      } on Object catch (_) {}
    }
    await _memory.setDiaryMemory(value);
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
    if (!_memory.diaryMemory || !_allowed(canRun)) return;
    final now = _clock.now();
    final tried = _schedule.diaryTriedAt;
    if (!force && tried != null && now.difference(tried) < interval) return;
    if (!await memoryConnectionReady(_settings)) return;

    final since = _schedule.diaryWatermark ?? now.subtract(initialWindow);
    final changed = await _diary.entriesChangedSince(since, limit: maxEntries);
    if (!_allowed(canRun)) return;
    // 요청을 보내든 안 보내든 오늘 몫은 한 것으로 — 실패해도 다음 시도는 내일.
    await _schedule.setDiaryTriedAt(now);
    if (changed.isEmpty) return;
    final batch = _fit(changed);
    // 정리 위치는 보낸 마지막 편의 updatedAt — 잘린 편도 보낸 것으로 친다.
    final watermark = batch.last.updatedAt;

    final result = await _distiller.memorizeDiary(
      entries: batch,
      forgotten: _memory.forgottenTitles,
    );
    final key = '${batch.first.id}#${watermark.microsecondsSinceEpoch}';
    switch (result) {
      case WikiDistillCandidates(:final candidates):
        // 정리 사이 잠겼으면 쓰지 않는다 — 다음 기회에 다시(오늘 시도는 한 것으로).
        if (!_allowed(canRun)) return;
        _notices.report(
          await writeMemoryCandidates(
            _wiki,
            candidates,
            forgotten: _memory.forgottenTitles,
          ),
        );
        _failures.remove(key);
        await _schedule.setDiaryWatermark(watermark);
      case WikiDistillUnparsable():
        final n = (_failures[key] ?? 0) + 1;
        _failures[key] = n;
        if (n >= maxAttempts) {
          _failures.remove(key);
          await _schedule.setDiaryWatermark(watermark);
        }
      case WikiDistillFailed() || WikiDistillCancelled():
        // 키 · 네트워크 등 — 정리 위치를 넘기지 않는다.
        break;
    }
  }

  /// 앞에서부터 본문 글자 합이 [maxChars] 안인 만큼. 첫 편이 넘치면 그 편만 잘라 담는다.
  static List<DiaryEntry> _fit(List<DiaryEntry> entries) {
    final out = <DiaryEntry>[];
    var used = 0;
    for (final entry in entries) {
      final length = entry.body.characters.length;
      if (out.isEmpty && length > maxChars) {
        return [
          entry.copyWith(body: entry.body.characters.take(maxChars).string),
        ];
      }
      if (used + length > maxChars) break;
      out.add(entry);
      used += length;
    }
    return out;
  }
}

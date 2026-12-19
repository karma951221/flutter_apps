import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../chat_settings.dart';
import 'chat_memorizer.dart';
import 'diary_memorizer.dart';
import 'memory_notices.dart';
import 'memory_writer.dart';
import 'taste_profiler.dart';

part 'auto_memory.freezed.dart';

/// [AutoMemory.memorizeNow] 의 결과.
@freezed
sealed class MemorizeNowResult with _$MemorizeNowResult {
  /// 키 · 전송 동의가 없어 정리하지 않았다.
  const factory MemorizeNowResult.unavailable() = MemorizeNowUnavailable;

  /// 정리했다. [outcome] 이 비면 새로 기억할 것이 없었다(또는 실패 — 조용히 넘어간다).
  const factory MemorizeNowResult.done(MemorizeOutcome outcome) =
      MemorizeNowDone;
}

/// 자동 기억 셋(대화 · 일기 · 취향 프로필)을 한곳에서 부른다(2026-12-16). 던지지 않는다.
///
/// - [onAppActive] — 셸이 앱을 열 때 · 돌아올 때 · 일기 잠금이 풀릴 때. 일기 자동 기억(하루 한 번)
///   다음 취향 프로필(일주일 한 번) — 새 일기 메모가 프로필 자료에 들도록 이 순서다.
/// - [memorizeNow] — 위키 화면의 [지금 정리]. 대화 자동 기억(스위치와 상관없이 최근 대화) · 일기 자동
///   기억(스위치가 켜졌을 때, 하루 한 번 규칙 없이)을 돌리고 모인 결과를 꺼낸다 — 셸이 같은 결과를
///   다시 알리지 않는다.
@lazySingleton
class AutoMemory {
  AutoMemory(
    this._chat,
    this._diary,
    this._taste,
    this._notices,
    this._settings,
  );

  final ChatMemorizer _chat;
  final DiaryMemorizer _diary;
  final TasteProfiler _taste;
  final MemoryNotices _notices;
  final ChatSettings _settings;

  Future<void>? _active;

  /// 돌고 있으면 그것을 돌려준다.
  Future<void> onAppActive({required bool Function() canRun}) {
    if (_active case final active?) return active;
    final future = _activeRun(canRun).whenComplete(() => _active = null);
    _active = future;
    return future;
  }

  Future<void> _activeRun(bool Function() canRun) async {
    try {
      await _diary.run(canRun: canRun);
      await _taste.run(canRun: canRun);
    } on Object catch (_) {
      // 둘 다 던지지 않지만, 던져도 다음 기회에 다시.
    }
  }

  Future<MemorizeNowResult> memorizeNow({
    required bool Function() canRun,
  }) async {
    if (!await memoryConnectionReady(_settings)) {
      return const MemorizeNowResult.unavailable();
    }
    try {
      await _chat.run(canRun: canRun, force: true);
      await _diary.run(canRun: canRun, force: true);
    } on Object catch (_) {
      // 던지지 않지만, 던져도 모인 결과는 알린다.
    }
    return MemorizeNowResult.done(_notices.take());
  }
}

import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'memory_notices.freezed.dart';

/// 자동 기억 한 번이 위키에 남긴 것 — 새로 만든 메모 수 · 고친 메모 수(2026-12-16).
@freezed
class MemorizeOutcome with _$MemorizeOutcome {
  @override
  final int created;
  @override
  final int updated;

  const MemorizeOutcome({this.created = 0, this.updated = 0});

  static const none = MemorizeOutcome();

  /// 만들거나 고친 메모 수의 합.
  int get total => created + updated;

  bool get isEmpty => total == 0;

  MemorizeOutcome operator +(MemorizeOutcome other) => MemorizeOutcome(
    created: created + other.created,
    updated: updated + other.updated,
  );
}

/// 자동 기억(대화 · 일기 · 취향 프로필)이 위키에 남긴 결과를 모아 두는 곳.
///
/// 기억은 화면과 상관없이 돈다 — 대화를 떠날 때, 앱을 열 때. 결과를 바로 띄우면 답하는 중이거나
/// 잠긴 때일 수 있어, 여기 더해 두고 [changes] 로 알리기만 한다. 셸이 알릴 수 있을 때
/// [take] 로 꺼내 한 번에 알린다(여러 결과를 하나로 묶는다). 위키 화면의 [지금 정리]도 끝나면
/// [take] 해 자기 결과로 알린다 — 같은 결과를 셸이 다시 알리지 않는다.
@lazySingleton
class MemoryNotices {
  final _changes = StreamController<void>.broadcast();
  var _pending = MemorizeOutcome.none;

  /// 아직 알리지 않은 결과가 더해질 때마다.
  Stream<void> get changes => _changes.stream;

  /// 아직 알리지 않은 결과의 합.
  MemorizeOutcome get pending => _pending;

  /// 빈 결과는 더하지 않는다.
  void report(MemorizeOutcome outcome) {
    if (outcome.isEmpty) return;
    _pending += outcome;
    if (!_changes.isClosed) _changes.add(null);
  }

  /// 모인 결과를 꺼내고 비운다. 없으면 [MemorizeOutcome.none].
  MemorizeOutcome take() {
    final out = _pending;
    _pending = MemorizeOutcome.none;
    return out;
  }

  @disposeMethod
  Future<void> dispose() => _changes.close();
}

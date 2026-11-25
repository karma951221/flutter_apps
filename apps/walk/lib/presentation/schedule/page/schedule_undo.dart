import 'dart:async';
import 'dart:developer';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../../domain/schedule/usecase/series_edit.dart';

/// 되돌리기 스낵바가 보이는 시간.
const _undoDuration = Duration(seconds: 5);

/// 되돌리기를 감싸는 것 — 연 화면이 되돌린 뒤의 회차로 돌아갈 때 쓴다. 감싼 것의 결과를 준다.
typedef UndoWrapper = Future<bool> Function(Future<bool> Function() undo);

/// 쓴 것을 알리고 5초 동안 되돌릴 수 있게 한다. [undo] 가 false 면 그사이 바뀌어 되돌리지 않은 것이다.
///
/// 스낵바는 연 화면이 닫힌 뒤에도 남는다 — [host] 는 앱과 함께 사는 내비게이터의 context.
void showScheduleUndo(
  BuildContext host, {
  required String message,
  required Future<bool> Function() undo,
}) {
  final l10n = AppLocalizations.of(host);
  AppSnackBar.show(
    host,
    message: message,
    type: AppSnackBarType.success,
    actionLabel: l10n.walkScheduleUndo,
    onAction: () => unawaited(_undo(host, undo)),
    duration: _undoDuration,
    persist: false,
  );
}

/// 반복 일정의 회차를 고치거나 지운 것([edit])의 [showScheduleUndo].
void showSeriesUndo(
  BuildContext host, {
  required String message,
  required ScheduleUseCase useCase,
  required AppliedSeriesEdit edit,
  UndoWrapper? wrap,
}) => showScheduleUndo(
  host,
  message: message,
  undo: () =>
      wrap == null ? useCase.undo(edit) : wrap(() => useCase.undo(edit)),
);

Future<void> _undo(BuildContext host, Future<bool> Function() undo) async {
  bool undone;
  try {
    undone = await undo();
  } on Object catch (e, s) {
    log('undo failed', name: 'schedule', error: e, stackTrace: s);
    if (!host.mounted) return;
    AppSnackBar.error(
      host,
      message: AppLocalizations.of(host).walkScheduleRestoreFailed,
    );
    return;
  }
  if (undone || !host.mounted) return;
  AppSnackBar.warning(
    host,
    message: AppLocalizations.of(host).walkScheduleUndoConflict,
  );
}

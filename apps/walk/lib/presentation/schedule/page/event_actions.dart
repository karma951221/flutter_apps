import 'dart:developer';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../../domain/schedule/usecase/series_edit.dart';
import '../../common/row_actions_sheet.dart';
import '../cubit/event_editor_state.dart';
import '../widget/edit_scope_dialog.dart';
import 'event_editor_page.dart';
import 'schedule_undo.dart';

/// 일정의 동작(고치기 · 복제 · 지우기). 목록 행의 길게 누르기와 상세가 함께 쓴다.

enum _EventAction { edit, duplicate, trash }

/// 행을 길게 눌렀을 때의 동작 시트.
Future<void> showEventActions(BuildContext context, Occurrence o) async {
  final l10n = AppLocalizations.of(context);
  final action = await showRowActions(
    context,
    title: o.content.title,
    actions: [
      RowAction(
        value: _EventAction.edit,
        label: l10n.walkScheduleEdit,
        icon: Icons.edit_outlined,
      ),
      RowAction(
        value: _EventAction.duplicate,
        label: l10n.walkScheduleDuplicate,
        icon: Icons.copy_outlined,
      ),
      RowAction(
        value: _EventAction.trash,
        label: l10n.walkScheduleDelete,
        icon: Icons.delete_outline,
        isDestructive: true,
      ),
    ],
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _EventAction.edit:
      await editEvent(context, o);
    case _EventAction.duplicate:
      await duplicateEvent(context, o);
    case _EventAction.trash:
      await deleteEvent(context, o);
  }
}

/// 저장했으면 그 회차 — "이후 모두"로 고치면 새 시리즈의 것이다.
/// 되돌리기는 [wrapUndo] 로 감싼다.
Future<SavedEvent?> editEvent(
  BuildContext context,
  Occurrence o, {
  UndoWrapper? wrapUndo,
}) => EventEditorPage.open(
  context,
  eventId: o.eventId,
  occurrenceDay: o.occurrenceDay,
  wrapUndo: wrapUndo,
);

/// 같은 내용으로 새 일정을 쓴다. 반복은 따라가지 않는다.
Future<void> duplicateEvent(BuildContext context, Occurrence o) =>
    EventEditorPage.open(context, initial: o.content);

/// 반복 일정이면 범위를 고르게 하고, 전부면 확인을 받아 휴지통으로 보낸다. 지웠으면 되돌리기 스낵바를
/// 띄우고 true. 취소 · 실패면 false(실패는 스낵바). 지우기가 도는 동안 또 부르면 아무것도 하지 않는다.
Future<bool> deleteEvent(BuildContext context, Occurrence o) async {
  final navigator = Navigator.of(context);
  if (_deleting[navigator] ?? false) return false;
  _deleting[navigator] = true;
  try {
    return await _delete(context, o);
  } finally {
    _deleting[navigator] = false;
  }
}

/// 지우기가 도는 내비게이터 — 연달아 눌러 대화상자가 둘 뜨지 않게.
final _deleting = Expando<bool>();

Future<bool> _delete(BuildContext context, Occurrence o) async {
  final l10n = AppLocalizations.of(context);
  // 스낵바는 연 화면(상세)이 닫힌 뒤에도 남는다 — 앱과 함께 사는 내비게이터의 context 로 띄운다.
  final host = Navigator.of(context).context;
  final useCase = getIt<ScheduleUseCase>();
  if (o.repeats) {
    final ScheduleEvent? series;
    try {
      series = await useCase.event(o.eventId);
    } on Object catch (e, s) {
      log('delete failed', name: 'schedule', error: e, stackTrace: s);
      if (host.mounted) {
        AppSnackBar.error(host, message: l10n.walkScheduleDeleteFailed);
      }
      return false;
    }
    if (!context.mounted) return false;
    if (series == null || series.deletedAt != null) {
      AppSnackBar.error(host, message: l10n.walkScheduleGone);
      return false;
    }
    final scopes = allowedScopes(
      series: series,
      occurrenceDay: o.occurrenceDay,
      isOverridden: o.overridden,
      changed: const {},
      ruleChanged: false,
    );
    if (scopes.length > 1) {
      final scope = await EditScopeDialog.show(
        context,
        title: l10n.walkScheduleScopeDeleteTitle,
        scopes: scopes,
      );
      if (scope == null || !context.mounted) return false;
      if (scope != EditScope.all) {
        return _deleteOccurrence(host, useCase, o, scope);
      }
    }
  }
  final confirmed = await AppConfirmDialog.show(
    context,
    title: l10n.walkScheduleDeleteTitle,
    content: o.repeats
        ? l10n.walkScheduleDeleteSeriesContent
        : l10n.walkScheduleDeleteContent,
    confirmLabel: l10n.walkScheduleDelete,
  );
  if (!confirmed || !host.mounted) return false;
  try {
    await useCase.trashEvent(o.eventId);
  } on Object catch (e, s) {
    log('trash failed', name: 'schedule', error: e, stackTrace: s);
    if (host.mounted) {
      AppSnackBar.error(host, message: l10n.walkScheduleTrashFailed);
    }
    return false;
  }
  if (host.mounted) {
    showScheduleUndo(
      host,
      message: l10n.walkScheduleTrashed,
      undo: () async {
        await useCase.restoreEvent(o.eventId);
        return true;
      },
    );
  }
  return true;
}

/// [o] 회차(부터)를 지운다. 보이는 회차가 남지 않으면 시리즈가 휴지통으로 간다.
Future<bool> _deleteOccurrence(
  BuildContext host,
  ScheduleUseCase useCase,
  Occurrence o,
  EditScope scope,
) async {
  final l10n = AppLocalizations.of(host);
  final AppliedSeriesEdit? edit;
  try {
    edit = await useCase.deleteOccurrence(o.eventId, o.occurrenceDay, scope);
  } on Object catch (e, s) {
    log('delete failed', name: 'schedule', error: e, stackTrace: s);
    if (host.mounted) {
      AppSnackBar.error(host, message: l10n.walkScheduleDeleteFailed);
    }
    return false;
  }
  if (edit == null) {
    if (host.mounted) {
      AppSnackBar.error(host, message: l10n.walkScheduleGone);
    }
    return false;
  }
  if (edit.applied.scopeUnavailable) {
    if (host.mounted) {
      AppSnackBar.warning(
        host,
        message: l10n.walkScheduleChangedMeanwhileDelete,
      );
    }
    return false;
  }
  if (host.mounted) {
    final trashed = edit.applied.upsertEvents.any((e) => e.deletedAt != null);
    showSeriesUndo(
      host,
      message: trashed ? l10n.walkScheduleTrashed : l10n.walkScheduleDeleted,
      useCase: useCase,
      edit: edit,
    );
  }
  return true;
}

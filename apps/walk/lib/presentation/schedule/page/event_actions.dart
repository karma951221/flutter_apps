import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../common/row_actions_sheet.dart';
import 'event_editor_page.dart';

/// 일정의 동작(고치기 · 복제 · 지우기). 목록 행의 길게 누르기와 상세가 함께 쓴다.

enum _EventAction { edit, duplicate, trash }

/// 되돌리기 스낵바가 보이는 시간.
const _undoDuration = Duration(seconds: 5);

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
      await trashEvent(context, o);
  }
}

Future<void> editEvent(BuildContext context, Occurrence o) =>
    EventEditorPage.open(
      context,
      eventId: o.eventId,
      occurrenceDay: o.occurrenceDay,
    );

/// 같은 내용으로 새 일정을 쓴다. 반복은 따라가지 않는다.
Future<void> duplicateEvent(BuildContext context, Occurrence o) =>
    EventEditorPage.open(context, initial: o.content);

/// 확인을 받고 휴지통으로 보낸다(반복 일정이면 시리즈 전체). 보냈으면 되돌리기 스낵바를 띄우고
/// true. 취소 · 실패면 false(실패는 오류 스낵바).
Future<bool> trashEvent(BuildContext context, Occurrence o) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await AppConfirmDialog.show(
    context,
    title: l10n.walkScheduleDeleteTitle,
    content: o.repeats
        ? l10n.walkScheduleDeleteSeriesContent
        : l10n.walkScheduleDeleteContent,
    confirmLabel: l10n.walkScheduleDelete,
  );
  if (!confirmed || !context.mounted) return false;
  // 스낵바는 연 화면(상세)이 닫힌 뒤에도 남는다 — 앱과 함께 사는 내비게이터의 context 로 띄운다.
  final host = Navigator.of(context).context;
  final useCase = getIt<ScheduleUseCase>();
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
    AppSnackBar.show(
      host,
      message: l10n.walkScheduleTrashed,
      type: AppSnackBarType.success,
      actionLabel: l10n.walkScheduleUndo,
      onAction: () => unawaited(_restore(host, useCase, o.eventId)),
      duration: _undoDuration,
      persist: false,
    );
  }
  return true;
}

Future<void> _restore(
  BuildContext host,
  ScheduleUseCase useCase,
  String eventId,
) async {
  try {
    await useCase.restoreEvent(eventId);
  } on Object catch (e, s) {
    log('restore failed', name: 'schedule', error: e, stackTrace: s);
    if (!host.mounted) return;
    AppSnackBar.error(
      host,
      message: AppLocalizations.of(host).walkScheduleRestoreFailed,
    );
  }
}

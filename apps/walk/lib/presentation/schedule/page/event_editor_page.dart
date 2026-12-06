import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/ai_fill/ai_filler.dart';
import '../../../domain/chat/tool/event_form_tools.dart';
import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../../domain/schedule/usecase/series_edit.dart';
import '../../ai_fill/ai_fill_bar.dart';
import '../../diary/format/diary_format.dart';
import '../cubit/event_editor_cubit.dart';
import '../cubit/event_editor_state.dart';
import '../format/schedule_format.dart';
import '../widget/edit_scope_dialog.dart';
import '../widget/event_editor_form.dart';
import 'schedule_undo.dart';

/// 일정 작성 · 고치기. 저장했으면 그 회차를 돌려주며 닫힌다.
class EventEditorPage extends StatelessWidget {
  const EventEditorPage({
    this.eventId,
    this.occurrenceDay,
    this.initial,
    this.wrapUndo,
    super.key,
  });

  /// 고칠 일정. null 이면 새 일정.
  final String? eventId;

  /// 반복 일정에서 연 회차의 원래 시작 날짜.
  final DateTime? occurrenceDay;

  /// 새 일정이 시작하는 내용(＋ · 복제).
  final EventContent? initial;

  /// 저장한 뒤의 되돌리기를 감싼다.
  final UndoWrapper? wrapUndo;

  static Future<SavedEvent?> open(
    BuildContext context, {
    String? eventId,
    DateTime? occurrenceDay,
    EventContent? initial,
    UndoWrapper? wrapUndo,
  }) => Navigator.of(context).push<SavedEvent>(
    MaterialPageRoute(
      builder: (_) => EventEditorPage(
        eventId: eventId,
        occurrenceDay: occurrenceDay,
        initial: initial,
        wrapUndo: wrapUndo,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<EventEditorCubit>();
      final id = eventId;
      unawaited(
        id == null
            ? cubit.startNew(initial)
            : cubit.startEdit(id, occurrenceDay),
      );
      return cubit;
    },
    child: _EditorView(
      eventId: eventId,
      occurrenceDay: occurrenceDay,
      wrapUndo: wrapUndo,
    ),
  );
}

class _EditorView extends StatefulWidget {
  const _EditorView({
    required this.eventId,
    required this.occurrenceDay,
    required this.wrapUndo,
  });

  final String? eventId;
  final DateTime? occurrenceDay;
  final UndoWrapper? wrapUndo;

  @override
  State<_EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<_EditorView> {
  EventEditorCubit get _cubit => context.read<EventEditorCubit>();

  /// 범위 · 확인을 묻는 중이거나 저장하는 중.
  bool _busy = false;

  Future<void> _save() async {
    if (_busy) return;
    _busy = true;
    try {
      await _askAndSave();
    } finally {
      _busy = false;
    }
  }

  /// 반복 일정이면 범위를 고르게 하고(하나뿐이면 묻지 않는다), 사라질 회차가 있거나 보이던 날짜와 다르게 바뀌면
  /// 확인받고 쓴다.
  Future<void> _askAndSave() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final untitled = l10n.walkScheduleUntitled;
    final scopes = _cubit.state.scopes(untitled: untitled);
    var scope = scopes.length == 1 ? scopes.single : null;
    final asked = scopes.length > 1;
    if (asked) {
      scope = await EditScopeDialog.show(
        context,
        title: l10n.walkScheduleScopeEditTitle,
        scopes: scopes,
      );
      if (scope == null || !mounted) return;
    }
    SaveConsequence? confirmed;
    while (true) {
      final outcome = await _cubit.save(
        untitled: untitled,
        scope: scope,
        confirmed: confirmed,
      );
      if (!mounted) return;
      switch (outcome) {
        case EventSaved(:final saved, :final undo):
          _leave(saved, undo, toAll: scope == EditScope.all && !asked);
        case EventSaveNeedsConfirm(:final consequence):
          if (!await _confirm(consequence) || !mounted) return;
          confirmed = consequence;
          continue;
        case EventSaveGone():
          AppSnackBar.error(context, message: l10n.walkScheduleGone);
        case EventSaveChanged():
          AppSnackBar.warning(
            context,
            message: l10n.walkScheduleChangedMeanwhile,
          );
        case EventSaveFailed():
          AppSnackBar.error(context, message: l10n.walkScheduleSaveFailed);
        case EventSaveBlocked():
          break;
      }
      return;
    }
  }

  void _leave(
    SavedEvent saved,
    AppliedSeriesEdit? undo, {
    required bool toAll,
  }) {
    final l10n = AppLocalizations.of(context);
    final host = Navigator.of(context).context;
    final state = _cubit.state;
    // 저장했는데 안 보이면 저장이 안 된 줄 안다.
    final hidden =
        (state.isNew || state.hasChanges) &&
        !state.categories.of(state.draft.categoryId).visible;
    Navigator.of(context).pop(saved);
    if (undo != null) {
      showSeriesUndo(
        host,
        message: [
          l10n.walkScheduleEdited,
          if (hidden) l10n.walkScheduleSavedHidden,
        ].join('\n'),
        useCase: getIt<ScheduleUseCase>(),
        edit: undo,
        wrap: widget.wrapUndo,
      );
    } else if (hidden) {
      AppSnackBar.info(
        host,
        message: [
          if (toAll) l10n.walkScheduleEditedAll,
          l10n.walkScheduleSavedHidden,
        ].join('\n'),
      );
    } else if (toAll) {
      AppSnackBar.success(host, message: l10n.walkScheduleEditedAll);
    }
  }

  Future<bool> _confirm(SaveConsequence consequence) {
    final l10n = AppLocalizations.of(context);
    final (:dropped, :outlook) = consequence;
    return AppConfirmDialog.show(
      context,
      title: l10n.walkScheduleDropTitle,
      content: [
        if (outlook != null) ..._outlookLines(l10n, outlook),
        if (dropped.overrides > 0 || dropped.cancelled > 0)
          l10n.walkScheduleDropContent(
            [
              if (dropped.overrides > 0)
                l10n.walkScheduleDropOverrides(dropped.overrides),
              if (dropped.cancelled > 0)
                l10n.walkScheduleDropCancelled(dropped.cancelled),
            ].join(' · '),
          ),
      ].join('\n'),
      scrollable: true,
      confirmLabel: l10n.commonSave,
    );
  }

  List<String> _outlookLines(AppLocalizations l10n, SeriesOutlook outlook) {
    final now = getIt<Clock>().now();
    final first = DiaryFormat.dateWithWeekday(l10n, outlook.firstDay, now);
    final viewed = DiaryFormat.date(l10n, outlook.viewedDay, now);
    return [
      switch (outlook.rule) {
        null => l10n.walkScheduleAllSingle(first),
        final rule => l10n.walkScheduleAllBecomes(
          first,
          ScheduleFormat.recurrence(
            l10n,
            rule,
            start: outlook.ruleStart,
            weekStart: _cubit.state.weekStart,
          ),
        ),
      },
      outlook.viewedStays
          ? l10n.walkScheduleViewedStays(viewed)
          : l10n.walkScheduleViewedGone(viewed),
    ];
  }

  /// 뒤로가기 · 닫기가 막혔다 — 바꾼 것을 버릴지 묻는다. 저장하는 중이면 끝날 때까지 머문다.
  Future<void> _confirmDiscard() async {
    if (_cubit.state.saving) return;
    final l10n = AppLocalizations.of(context);
    final discard = await AppConfirmDialog.show(
      context,
      title: l10n.walkScheduleDiscardTitle,
      content: l10n.walkScheduleDiscardContent,
      confirmLabel: l10n.walkScheduleDiscardConfirm,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<EventEditorCubit, EventEditorState>(
      builder: (context, state) => PopScope<SavedEvent>(
        canPop: !state.saving && !state.hasChanges,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_confirmDiscard());
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.walkScheduleClose,
              onPressed: () => unawaited(Navigator.of(context).maybePop()),
            ),
            title: Text(
              state.isNew
                  ? l10n.walkScheduleNewEvent
                  : l10n.walkScheduleEditEvent,
            ),
            actions: [
              if (state.status == EventEditorStatus.ready)
                AppButton.text(
                  key: const Key('event-save'),
                  label: l10n.commonSave,
                  compact: true,
                  onPressed: state.saving || !state.canSave
                      ? null
                      : () => unawaited(_save()),
                ),
            ],
          ),
          body: switch (state.status) {
            EventEditorStatus.loading => const AppLoading(delayed: true),
            EventEditorStatus.gone => _notice(
              AppPlaceholder(
                icon: Icons.event_busy_outlined,
                message: l10n.walkScheduleGone,
              ),
            ),
            EventEditorStatus.failed => _notice(
              AppPlaceholder(
                icon: Icons.error_outline,
                message: l10n.walkScheduleLoadFailed,
                actionLabel: l10n.commonRetry,
                onAction: () => unawaited(
                  _cubit.startEdit(widget.eventId!, widget.occurrenceDay),
                ),
              ),
            ),
            // 저장하는 동안 시트 · 화면이 위에 얹히면 닫을 때 그것이 대신 닫힌다.
            EventEditorStatus.ready => AbsorbPointer(
              absorbing: state.saving,
              child: Column(
                children: [
                  // 새 일정만 — 짧게 적으면 AI 가 채운다(저장은 사람이). 준비가 안 됐으면 그리지 않는다.
                  if (state.isNew && getIt.isRegistered<AiFiller>())
                    AiFillBar<EventFillDraft>(
                      form: getIt<EventFormTools>(),
                      hintText: l10n.walkScheduleAiFillHint,
                      onFilled: (draft) =>
                          unawaited(_cubit.startNew(draft.content)),
                      onFallback: (text) => unawaited(
                        _cubit.startNew(
                          state.draft.copyWith(
                            title: EventFormTools.clipTitle(text),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    // 다른 내용 위에서 다시 시작하면 글자 칸도 새로 채운다.
                    child: EventEditorForm(
                      key: ValueKey(state.opened),
                      state: state,
                    ),
                  ),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }

  Widget _notice(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/schedule_event.dart';
import '../cubit/event_editor_cubit.dart';
import '../cubit/event_editor_state.dart';
import '../widget/event_editor_form.dart';

/// 일정 작성 · 고치기. 저장했으면 true 를 돌려주며 닫힌다.
class EventEditorPage extends StatelessWidget {
  const EventEditorPage({
    this.eventId,
    this.occurrenceDay,
    this.initial,
    super.key,
  });

  /// 고칠 일정. null 이면 새 일정.
  final String? eventId;

  /// 반복 일정에서 연 회차의 원래 시작 날짜. 아직 시리즈 전체의 내용만 고친다.
  final DateTime? occurrenceDay;

  /// 새 일정이 시작하는 내용(＋ · 복제).
  final EventContent? initial;

  static Future<bool?> open(
    BuildContext context, {
    String? eventId,
    DateTime? occurrenceDay,
    EventContent? initial,
  }) => Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => EventEditorPage(
        eventId: eventId,
        occurrenceDay: occurrenceDay,
        initial: initial,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<EventEditorCubit>();
      final id = eventId;
      unawaited(id == null ? cubit.startNew(initial) : cubit.startEdit(id));
      return cubit;
    },
    child: _EditorView(eventId: eventId),
  );
}

class _EditorView extends StatefulWidget {
  const _EditorView({required this.eventId});

  final String? eventId;

  @override
  State<_EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<_EditorView> {
  EventEditorCubit get _cubit => context.read<EventEditorCubit>();

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final saved = await _cubit.save(untitled: l10n.walkScheduleUntitled);
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop(true);
      return;
    }
    switch (_cubit.state.failure) {
      case null:
        break;
      case NotFoundFailure():
        AppSnackBar.error(context, message: l10n.walkScheduleGone);
      default:
        AppSnackBar.error(context, message: l10n.walkScheduleSaveFailed);
    }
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
      builder: (context, state) => PopScope<bool>(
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
                  onPressed: state.saving || state.endBeforeStart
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
                onAction: () => unawaited(_cubit.startEdit(widget.eventId!)),
              ),
            ),
            // 저장하는 동안 시트 · 화면이 위에 얹히면 닫을 때 그것이 대신 닫힌다.
            EventEditorStatus.ready => AbsorbPointer(
              absorbing: state.saving,
              child: EventEditorForm(state: state),
            ),
          },
        ),
      ),
    );
  }

  Widget _notice(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

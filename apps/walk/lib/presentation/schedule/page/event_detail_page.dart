import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../cubit/event_detail_cubit.dart';
import '../cubit/event_detail_state.dart';
import '../format/schedule_format.dart';
import '../widget/category_dot.dart';
import 'event_actions.dart';

/// 일정 상세. 앱바에서 고치고, ⋮ 로 복제 · 지운다.
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({
    required this.eventId,
    required this.occurrenceDay,
    super.key,
  });

  final String eventId;

  /// 회차의 원래 시작 날짜.
  final DateTime occurrenceDay;

  static Future<void> open(
    BuildContext context, {
    required String eventId,
    required DateTime occurrenceDay,
  }) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) =>
          EventDetailPage(eventId: eventId, occurrenceDay: occurrenceDay),
    ),
  );

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<EventDetailCubit>();
      unawaited(cubit.start(eventId, occurrenceDay));
      return cubit;
    },
    child: const _DetailView(),
  );
}

enum _MenuAction { duplicate, trash }

class _DetailView extends StatefulWidget {
  const _DetailView();

  @override
  State<_DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<_DetailView> {
  /// 고치거나 지우는 동안은 보던 내용을 그대로 둔다 — 나뉘거나 옮겨진 회차를 찾기 전에, 또는 지우고
  /// 닫히는 사이에 '지워진 일정' 안내가 번쩍이지 않게.
  bool _frozen = false;
  EventDetailState _shown = const EventDetailState.loading();

  Future<void> _onMenu(Occurrence o, _MenuAction action) async {
    switch (action) {
      case _MenuAction.duplicate:
        await duplicateEvent(context, o);
      case _MenuAction.trash:
        if (_frozen) return;
        _frozen = true;
        final deleted = await deleteEvent(context, o);
        if (!mounted) return;
        if (deleted) {
          Navigator.of(context).pop();
        } else {
          setState(() => _frozen = false);
        }
    }
  }

  Future<void> _edit(Occurrence o) async {
    _frozen = true;
    final saved = await editEvent(
      context,
      o,
      wrapUndo: (undo) => _undoEdit(o, undo),
    );
    if (!mounted) return;
    if (saved != null) await context.read<EventDetailCubit>().follow(saved);
    if (mounted) setState(() => _frozen = false);
  }

  /// 고친 것을 되돌리고 보던 회차 [o] 로 돌아간다.
  Future<bool> _undoEdit(Occurrence o, Future<bool> Function() undo) async {
    if (!mounted) return undo();
    _frozen = true;
    try {
      final undone = await undo();
      if (undone && mounted) {
        await context.read<EventDetailCubit>().follow((
          eventId: o.eventId,
          day: o.occurrenceDay,
        ));
      }
      return undone;
    } finally {
      if (mounted) setState(() => _frozen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<EventDetailCubit, EventDetailState>(
      builder: (context, latest) {
        final state = _frozen ? _shown : _shown = latest;
        return Scaffold(
          appBar: AppBar(
            actions: [
              if (state case EventDetailLoaded(:final occurrence)) ...[
                AppButton.text(
                  label: l10n.walkScheduleEdit,
                  compact: true,
                  onPressed: () => unawaited(_edit(occurrence)),
                ),
                AppOverflowMenu(
                  items: [
                    AppOverflowMenuItem(
                      value: _MenuAction.duplicate,
                      label: l10n.walkScheduleDuplicate,
                      icon: Icons.copy_outlined,
                    ),
                    AppOverflowMenuItem(
                      value: _MenuAction.trash,
                      label: l10n.walkScheduleDelete,
                      icon: Icons.delete_outline,
                      isDestructive: true,
                    ),
                  ],
                  onSelected: (action) =>
                      unawaited(_onMenu(occurrence, action)),
                ),
              ],
            ],
          ),
          body: switch (state) {
            EventDetailLoading() => const AppLoading(delayed: true),
            EventDetailGone() => _notice(
              AppPlaceholder(
                icon: Icons.event_busy_outlined,
                message: l10n.walkScheduleGone,
              ),
            ),
            EventDetailFailed() => _notice(
              AppPlaceholder(
                icon: Icons.error_outline,
                message: l10n.walkScheduleLoadFailed,
                actionLabel: l10n.commonRetry,
                onAction: () =>
                    unawaited(context.read<EventDetailCubit>().load()),
              ),
            ),
            EventDetailLoaded() => _Detail(state),
          },
        );
      },
    );
  }

  Widget _notice(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

class _Detail extends StatelessWidget {
  const _Detail(this.state);

  final EventDetailLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final event = state.event;
    final content = state.occurrence.content;
    final rule = event.rule;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(
              content.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
        if (rule == null && event.rawRule != null)
          AppBanner(
            tone: AppBannerTone.warning,
            message: l10n.walkScheduleRuleUnreadable,
          ),
        _row(
          Icons.schedule,
          l10n.walkScheduleWhen,
          ScheduleFormat.whenLine(
            context,
            state.occurrence,
            getIt<Clock>().now(),
          ),
        ),
        if (rule != null)
          _row(
            Icons.repeat,
            l10n.walkScheduleRepeats,
            ScheduleFormat.recurrence(
              l10n,
              rule,
              start: event.content.start,
              weekStart: getIt<SchedulePreferences>().weekStart,
            ),
          ),
        if (content.reminders.isNotEmpty)
          _row(
            Icons.notifications_outlined,
            l10n.walkScheduleReminder,
            [
              for (final m in content.reminders)
                ScheduleFormat.reminder(l10n, m, allDay: content.allDay),
            ].join(', '),
          ),
        if (content.place.isNotEmpty)
          _row(Icons.place_outlined, l10n.walkSchedulePlace, content.place),
        if (content.note.isNotEmpty)
          _row(Icons.notes, l10n.walkScheduleNote, content.note),
        AppListTile(
          // 아이콘 자리에 맞춰 글자 줄을 맞춘다.
          leading: SizedBox(
            width: IconTheme.of(context).size,
            child: Center(child: CategoryDot(state.category)),
          ),
          title: Text(categoryLabel(l10n, state.category)),
        ),
      ],
    );
  }

  Widget _row(IconData icon, String label, String value) => AppListTile(
    leading: Icon(icon, semanticLabel: label),
    title: Text(value),
  );
}

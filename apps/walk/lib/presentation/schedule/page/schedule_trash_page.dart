import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../common/row_actions_sheet.dart';
import '../cubit/schedule_trash_cubit.dart';
import '../cubit/schedule_trash_state.dart';
import '../format/schedule_format.dart';
import '../widget/category_dot.dart';

enum _TrashAction { restore, purge }

/// 일정 휴지통 — 남은 날과 함께. 행을 누르거나 길게 누르면 되살리기 · 완전히 지우기.
class ScheduleTrashPage extends StatelessWidget {
  const ScheduleTrashPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const ScheduleTrashPage()));

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<ScheduleTrashCubit>();
      unawaited(cubit.load());
      return cubit;
    },
    child: const _TrashView(),
  );
}

class _TrashView extends StatefulWidget {
  const _TrashView();

  @override
  State<_TrashView> createState() => _TrashViewState();
}

class _TrashViewState extends State<_TrashView> {
  ScheduleTrashCubit get _cubit => context.read<ScheduleTrashCubit>();

  static bool _repeats(ScheduleEvent e) => e.rule != null || e.rawRule != null;

  void _report(bool done, {required String success, required String failure}) {
    if (!mounted) return;
    AppSnackBar.show(
      context,
      message: done ? success : failure,
      type: done ? AppSnackBarType.success : AppSnackBarType.error,
    );
  }

  Future<void> _restore(ScheduleEvent event) async {
    final l10n = AppLocalizations.of(context);
    _report(
      await _cubit.restore(event.id),
      success: l10n.walkScheduleTrashRestored,
      failure: l10n.walkScheduleTrashRestoreFailed,
    );
  }

  Future<void> _purge(ScheduleEvent event) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkScheduleTrashPurgeTitle,
      content: _repeats(event)
          ? l10n.walkScheduleTrashPurgeSeriesContent
          : l10n.walkScheduleTrashPurgeContent,
      confirmLabel: l10n.walkScheduleTrashPurge,
    );
    if (!confirmed || !mounted) return;
    _report(
      await _cubit.deletePermanently(event.id),
      success: l10n.walkScheduleTrashPurged,
      failure: l10n.walkScheduleTrashPurgeFailed,
    );
  }

  Future<void> _showActions(ScheduleEvent event) async {
    final l10n = AppLocalizations.of(context);
    final action = await showRowActions(
      context,
      title: event.content.title,
      actions: [
        RowAction(
          value: _TrashAction.restore,
          label: l10n.walkScheduleTrashRestore,
          icon: Icons.restore_from_trash_outlined,
        ),
        RowAction(
          value: _TrashAction.purge,
          label: l10n.walkScheduleTrashPurge,
          icon: Icons.delete_forever_outlined,
          isDestructive: true,
        ),
      ],
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _TrashAction.restore:
        await _restore(event);
      case _TrashAction.purge:
        await _purge(event);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.walkScheduleTrash)),
      body: BlocBuilder<ScheduleTrashCubit, ScheduleTrashState>(
        builder: (context, state) {
          if (state.failed) {
            return _notice(
              AppPlaceholder(
                icon: Icons.error_outline,
                message: l10n.walkScheduleLoadFailed,
                actionLabel: l10n.commonRetry,
                onAction: () => unawaited(_cubit.load()),
              ),
            );
          }
          if (state.loading) return const AppLoading(delayed: true);
          if (state.items.isEmpty) {
            return _notice(
              AppPlaceholder(
                icon: Icons.delete_outline,
                message: l10n.walkScheduleTrashEmpty,
              ),
            );
          }
          final now = getIt<Clock>().now();
          return ListView.builder(
            itemCount: state.items.length + 1,
            itemBuilder: (context, index) => index == state.items.length
                ? AppFootnote(l10n.walkScheduleTrashHint)
                : _row(l10n, state.items[index], state.categories, now),
          );
        },
      ),
    );
  }

  Widget _row(
    AppLocalizations l10n,
    ScheduleTrashItem item,
    Map<String, EventCategory> categories,
    DateTime now,
  ) {
    final event = item.event;
    final content = event.content;
    final repeats = _repeats(event);
    // 반복이면 시리즈의 첫 회차.
    final first = Occurrence(
      eventId: event.id,
      occurrenceDay: dayOf(content.start),
      content: content,
      repeats: repeats,
      overridden: false,
    );
    final left = item.daysLeft == 0
        ? l10n.walkScheduleTrashDueToday
        : l10n.walkScheduleTrashDaysLeft(item.daysLeft);
    // 띠는 아이콘보다 좁다 — 글자를 띠 옆으로 당긴다.
    return ListTileTheme.merge(
      minLeadingWidth: AppSpacing.xs,
      child: AppListTile(
        key: ValueKey(event.id),
        leading: CategoryDot(categories.of(content.categoryId)),
        title: Text(content.title),
        subtitle: Text(
          '${ScheduleFormat.whenLine(context, first, now)} · $left',
        ),
        trailing: repeats
            ? Icon(Icons.repeat, semanticLabel: l10n.walkScheduleRepeats)
            : null,
        onTap: () => unawaited(_showActions(event)),
        onLongPress: () => unawaited(_showActions(event)),
      ),
    );
  }

  Widget _notice(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/alarm/entity/alarm.dart';
import '../../../domain/alarm/entity/repeat_preset.dart';
import '../../../domain/alarm/usecase/alarm_use_case.dart';
import '../cubit/alarm_edit_result.dart';
import '../cubit/alarm_list_cubit.dart';
import '../cubit/alarm_list_state.dart';
import '../cubit/alarm_save_result.dart';
import '../format/alarm_format.dart';
import '../widget/alarm_kind_sheet.dart';
import '../widget/alarm_pause_banner.dart';
import '../widget/alarm_pause_sheet.dart';
import '../widget/alarm_permission_banner.dart';
import '../widget/alarm_menu_sheet.dart';
import '../widget/alarm_summary_card.dart';
import '../widget/alarm_tile.dart';
import '../widget/reorder_motion.dart';
import 'alarm_edit_page.dart';
import 'alarm_history_page.dart';

/// 알람 화면(도구 탭 › 알람). [AlarmListCubit] 은 셸이 제공한다.
///
/// 앱바는 도구 탭이 그린다 — 쉬기는 [AlarmPauseAction], 기록은 [openAlarmHistory].
///
/// 스낵바("N시간 M분 뒤에 울려요")는 이 탭의 `Scaffold` 에 띄운다 — 탭 `Scaffold` 가
/// 셸 `Scaffold` 안에 중첩돼 있어, 앱 전체 메신저로 띄우면 셸 쪽에 떠서 FAB 를 가린다.
class AlarmListPage extends StatefulWidget {
  const AlarmListPage({required this.onOpenSettings, super.key});

  /// 권한 경고를 눌렀을 때 — 알람 설정 화면으로.
  final VoidCallback onOpenSettings;

  @override
  State<AlarmListPage> createState() => _AlarmListPageState();
}

class _AlarmListPageState extends State<AlarmListPage> {
  final _clock = getIt<Clock>();

  /// 지금 떠 있는 스낵바가 되돌릴 알람들(지운 순). 닫히면 빈다.
  List<DeletedAlarm> _undoable = const [];

  /// 되돌리기 스낵바를 두는 시간 — 잘못 지운 것을 알아차리고 누를 만큼 기본(4초)보다 길게.
  static const _undoDuration = Duration(seconds: 6);

  /// 남은 시간을 매분 0초에 새로 센다 — 다음 분 0초까지 [_align], 그 뒤 1분마다 [_ticker].
  Timer? _align;
  Timer? _ticker;

  /// 다른 탭에 가려져 있으면(IndexedStack 이 `TickerMode` 를 끈다) false.
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    final now = _clock.now();
    final nextMinute = DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
    _align = Timer(nextMinute.difference(now), () {
      _tick();
      _ticker = Timer.periodic(const Duration(minutes: 1), (_) => _tick());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    // 가려진 동안 건너뛴 분을 탭이 다시 보이는 즉시 따라잡는다.
    if (visible) context.read<AlarmListCubit>().tick();
  }

  void _tick() {
    if (mounted && _visible) context.read<AlarmListCubit>().tick();
  }

  @override
  void dispose() {
    _align?.cancel();
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _open(BuildContext context, Alarm alarm) async {
    final result = await Navigator.of(
      context,
    ).push<AlarmEditResult>(MaterialPageRoute(builder: (_) => AlarmEditPage(initial: alarm)));
    if (result == null || !context.mounted) return;
    switch (result) {
      case AlarmEditSaved(:final result):
        _showSaved(context, result);
      case AlarmEditDeleted(:final deleted):
        _offerUndo(context, deleted);
    }
  }

  /// 종류 시트에서 고른 종류의 새 알람 편집을 연다. 반복은 평일로 시작한다.
  Future<void> _add(BuildContext context) async {
    final kind = await AlarmKindSheet.show(context);
    if (kind == null || !context.mounted) return;
    final draft = switch (kind) {
      AlarmKind.oneShot => Alarm.draft(),
      AlarmKind.repeating => Alarm.draft().copyWith(repeat: RepeatPreset.weekdays.days),
    };
    await _open(context, draft);
  }

  Future<void> _toggle(BuildContext context, Alarm alarm, bool enabled) async {
    final l10n = AppLocalizations.of(context);
    try {
      final result = await context.read<AlarmListCubit>().toggle(alarm, enabled: enabled);
      if (result != null && context.mounted) _showSaved(context, result);
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.show(context, message: l10n.walkAlarmSaveFailed, type: AppSnackBarType.error);
    }
  }

  /// 알람 행 길게 누르기 · "공휴일" 칩 — 알람 메뉴(복제 · 건너뛰기 · 삭제).
  Future<void> _menu(BuildContext context, Alarm alarm) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<AlarmListCubit>();
    final pause = switch (cubit.state) {
      AlarmListLoaded(:final pause) => pause,
      _ => null,
    };
    final action = await AlarmMenuSheet.show(
      context,
      alarm: alarm,
      now: _clock.now(),
      pause: pause,
    );
    if (action == null || !context.mounted) return;
    try {
      switch (action) {
        case AlarmMenuAction.duplicate:
          // 저장 전 알람으로 편집을 연다 — 저장해야 생긴다(같은 시각에 두 번 울리지 않게).
          await _open(context, alarm.duplicate(_clock.now()));
        case AlarmMenuAction.skip:
          await cubit.skipNext(alarm.id);
        case AlarmMenuAction.unskip:
          await cubit.unskip(alarm.id);
        case AlarmMenuAction.delete:
          // 묻지 않고 지운다 — 대신 스낵바에서 되돌린다.
          final deleted = await cubit.delete(alarm.id);
          if (deleted != null && context.mounted) _offerUndo(context, deleted);
      }
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.show(context, message: l10n.walkAlarmSaveFailed, type: AppSnackBarType.error);
    }
  }

  /// 알람 삭제됨 · [되돌리기]. 스낵바가 떠 있는 동안 또 지우면 개수를 더해 함께 되돌린다.
  void _offerUndo(BuildContext context, DeletedAlarm deleted) {
    final l10n = AppLocalizations.of(context);
    final undoable = [..._undoable, deleted];
    _showUndoable(
      context,
      undoable,
      message: l10n.walkAlarmDeleted(undoable.length),
      type: AppSnackBarType.success,
      actionLabel: l10n.walkAlarmUndo,
      persist: false,
    );
  }

  /// [undoable] 을 되돌리는 버튼이 달린 스낵바. 닫힐 때까지 [_undoable] 로 들고 있는다.
  void _showUndoable(
    BuildContext context,
    List<DeletedAlarm> undoable, {
    required String message,
    required AppSnackBarType type,
    required String actionLabel,
    required bool persist,
  }) {
    _undoable = undoable;
    AppSnackBar.show(
      context,
      message: message,
      type: type,
      actionLabel: actionLabel,
      onAction: () => _undo(context, undoable),
      duration: _undoDuration,
      persist: persist,
    ).closed.then((_) {
      // 그 사이 또 지워 새 스낵바로 이어졌으면 그쪽이 들고 있다.
      if (identical(_undoable, undoable)) _undoable = const [];
    });
  }

  Future<void> _undo(BuildContext context, List<DeletedAlarm> deleted) async {
    final l10n = AppLocalizations.of(context);
    if (identical(_undoable, deleted)) _undoable = const [];
    final outcome = await context.read<AlarmListCubit>().restore(deleted);
    if (!context.mounted) return;
    if (outcome.failed.isNotEmpty) {
      // 잃지 않게 저절로 닫지 않는다.
      _showUndoable(
        context,
        [...outcome.failed, ..._undoable],
        message: l10n.walkAlarmRestoreFailed,
        type: AppSnackBarType.error,
        actionLabel: l10n.commonRetry,
        persist: true,
      );
      return;
    }
    final (message, type) = outcome.unscheduled
        ? (l10n.walkAlarmRestoredUnscheduled, AppSnackBarType.error)
        : outcome.expired
        ? (l10n.walkAlarmRestoredExpired, AppSnackBarType.warning)
        : (l10n.walkAlarmRestored(outcome.restored), AppSnackBarType.success);
    // 되돌리는 사이 또 지웠으면 그 되돌리기 스낵바를 밀어내지 않는다.
    if (_undoable.isNotEmpty) return;
    AppSnackBar.show(context, message: message, type: type);
  }

  /// 저장 · 켜기 뒤 스낵바 — 남은 시간, 또는 쉬는 기간이라 울리지 않는다는 안내.
  void _showSaved(BuildContext context, AlarmSaveResult result) {
    final l10n = AppLocalizations.of(context);
    AppSnackBar.show(
      context,
      message: switch (result) {
        AlarmRingsIn(:final untilRing) => l10n.walkAlarmRingsIn(
          AlarmFormat.duration(l10n, untilRing),
        ),
        AlarmPausedOut() => l10n.walkAlarmSavedPausedOut,
      },
      type: result is AlarmPausedOut ? AppSnackBarType.warning : AppSnackBarType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ScaffoldMessenger(
      child: Builder(
        builder: (context) => Scaffold(
          floatingActionButton: FloatingActionButton(
            tooltip: l10n.walkAlarmAdd,
            onPressed: () => _add(context),
            child: const Icon(Icons.add),
          ),
          body: BlocBuilder<AlarmListCubit, AlarmListState>(
            builder: (context, state) => switch (state) {
              AlarmListLoading() => const AppLoading(),
              AlarmListFailure() => Center(
                child: AppPlaceholder(
                  icon: Icons.error_outline,
                  message: l10n.walkAlarmLoadFailed,
                  actionLabel: l10n.commonRetry,
                  onAction: context.read<AlarmListCubit>().load,
                ),
              ),
              AlarmListLoaded(
                :final alarms,
                :final nextAt,
                :final now,
                :final canRing,
                :final holidays,
                :final pausedOut,
                :final pause,
              ) =>
                ListView(
                  // FAB 가 마지막 행의 스위치를 가리지 않게.
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl * 2.5),
                  children: [
                    if (!canRing) AlarmPermissionBanner(onTap: widget.onOpenSettings),
                    if (pause != null)
                      AlarmPauseBanner(
                        pause: pause,
                        now: now,
                        onStop: () => _savePause(
                          context,
                          () => context.read<AlarmListCubit>().setPause(null),
                        ),
                      ),
                    // 알람이 하나도 없으면 카드 대신 아래 빈 상태만.
                    if (alarms.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.sm,
                        ),
                        child: AlarmSummaryCard(
                          alarms: alarms,
                          nextAt: nextAt,
                          now: now,
                          paused: pause != null,
                        ),
                      ),
                    if (alarms.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xl),
                        child: AppPlaceholder(
                          icon: Icons.alarm_add_outlined,
                          message: l10n.walkAlarmEmpty,
                          description: l10n.walkAlarmEmptyDescription,
                        ),
                      )
                    else
                      // 순서가 바뀌면 행이 제자리로 움직인다(ReorderMotion 은 Column 직계 자식).
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final alarm in alarms)
                            ReorderMotion(
                              key: ValueKey(alarm.id),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.md,
                                  AppSpacing.sm,
                                  AppSpacing.md,
                                  0,
                                ),
                                child: AlarmTile(
                                  alarm: alarm,
                                  untilRing: nextAt[alarm.id]?.difference(now),
                                  onTap: () => _open(context, alarm),
                                  onToggle: (enabled) => _toggle(context, alarm, enabled),
                                  onLongPress: () => _menu(context, alarm),
                                  holidayName: holidays[alarm.id],
                                  pausedOut: pausedOut.contains(alarm.id),
                                  onHolidayTap: () => _menu(context, alarm),
                                ),
                              ),
                            ),
                        ],
                      ),
                    // 행에 ⋮ 를 두지 않는다 — 길게 누르기 메뉴를 여기서 알린다.
                    if (alarms.isNotEmpty)
                      AppFootnote(
                        l10n.walkAlarmLongPressHint,
                        key: const Key('alarm-long-press-hint'),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
            },
          ),
        ),
      ),
    );
  }
}

/// 앱바 [알람 쉬기] — 기간을 고르면 모든 알람을 그 기간 쉰다. [AlarmListCubit] 아래에 둔다.
class AlarmPauseAction extends StatelessWidget {
  const AlarmPauseAction({super.key});

  Future<void> _pause(BuildContext context) async {
    final cubit = context.read<AlarmListCubit>();
    final pause = await AlarmPauseSheet.show(context, now: getIt<Clock>().now());
    if (pause == null || !context.mounted) return;
    await _savePause(context, () => cubit.setPause(pause));
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).walkAlarmPause,
    icon: const Icon(Icons.bedtime_outlined),
    onPressed: () => _pause(context),
  );
}

/// 알람 울림 기록 화면을 연다.
Future<void> openAlarmHistory(BuildContext context) =>
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const AlarmHistoryPage()));

/// 쉬기 저장 · 그만 쉬기. 실패하면 오류 스낵바.
Future<void> _savePause(BuildContext context, Future<void> Function() change) async {
  final l10n = AppLocalizations.of(context);
  try {
    await change();
  } on Object {
    if (!context.mounted) return;
    AppSnackBar.show(context, message: l10n.walkAlarmSaveFailed, type: AppSnackBarType.error);
  }
}

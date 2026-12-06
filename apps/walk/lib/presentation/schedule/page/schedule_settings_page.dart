import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../../diary/format/diary_format.dart';
import '../../diary/widget/time_row.dart';
import '../../settings/cubit/settings_permissions_cubit.dart';
import '../../settings/cubit/settings_permissions_state.dart';
import '../../settings/widget/settings_widgets.dart';
import '../format/schedule_format.dart';

/// 일정 설정 — 한 주의 시작, 새 일정의 기본 알림, 종일 일정 알림 시각, 알림 권한.
///
/// [SettingsPermissionsCubit] 은 셸이 제공한다(`openSettings`). 열릴 때 다시 읽는다.
/// 일정 화면은 다시 보일 때 설정을 새로 읽는다(`ScheduleCubit.shown`).
class ScheduleSettingsPage extends StatefulWidget {
  const ScheduleSettingsPage({super.key});

  @override
  State<ScheduleSettingsPage> createState() => _ScheduleSettingsPageState();
}

class _ScheduleSettingsPageState extends State<ScheduleSettingsPage> {
  final _prefs = getIt<SchedulePreferences>();
  final _useCase = getIt<ScheduleUseCase>();

  /// 고르기 시트에서 '없음'(닫은 것과 구별한다).
  static const _none = -1;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<SettingsPermissionsCubit>().check());
  }

  /// 설정을 쓰고 미리 알림을 다시 맞춘다. 맞추지 못해도 설정은 저장된 것이다.
  Future<void> _write(Future<void> Function() write) async {
    try {
      await write();
    } on Object catch (e, s) {
      log('settings failed', name: 'schedule', error: e, stackTrace: s);
      if (!mounted) return;
      AppSnackBar.error(
        context,
        message: AppLocalizations.of(context).walkScheduleSettingsSaveFailed,
      );
      return;
    }
    if (mounted) setState(() {});
    try {
      await _useCase.syncReminders();
    } on Object catch (e, s) {
      log('sync reminders failed', name: 'schedule', error: e, stackTrace: s);
    }
  }

  Future<void> _pickReminder({
    required String title,
    required int? current,
    required bool allDay,
    required Future<void> Function(int? minutes) save,
  }) async {
    final l10n = AppLocalizations.of(context);
    final minutes = {
      ...allDay ? kAllDayReminderPresets : kTimedReminderPresets,
      ?current,
    }.toList()..sort();
    final picked = await SettingsChoiceSheet.show<int>(
      context,
      title: title,
      current: current ?? _none,
      options: [
        (_none, l10n.walkScheduleReminderNone),
        for (final m in minutes)
          (m, ScheduleFormat.reminder(l10n, m, allDay: allDay)),
      ],
    );
    if (picked == null) return;
    await _write(() => save(picked == _none ? null : picked));
  }

  Future<void> _pickAllDayTime() async {
    final minute = _prefs.allDayReminderMinuteOfDay;
    final time = await EntryTimeSheet.show(
      context,
      initial: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    if (time == null) return;
    await _write(
      () => _prefs.setAllDayReminderMinuteOfDay(time.hour * 60 + time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timed = _prefs.defaultTimedReminder;
    final allDay = _prefs.defaultAllDayReminder;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.walkScheduleSettingsTitle)),
      body: ListView(
        children: [
          AppSectionHeader(l10n.walkScheduleWeekStart),
          for (final (weekday, name) in const [
            (DateTime.sunday, 'sunday'),
            (DateTime.monday, 'monday'),
          ])
            AppSelectTile(
              key: Key('settings-schedule-week-$name'),
              // 2024-01-01 이 월요일이라 1~7(월~일)을 그대로 쓴다.
              title: Text(
                DateFormat.EEEE(
                  l10n.localeName,
                ).format(DateTime(2024, 1, weekday)),
              ),
              selected: _prefs.weekStart == weekday,
              onTap: () =>
                  unawaited(_write(() => _prefs.setWeekStart(weekday))),
            ),
          AppFootnote(l10n.walkScheduleWeekStartHint),
          AppSectionHeader(l10n.walkScheduleDefaultReminders),
          AppListTile(
            key: const Key('settings-schedule-timed-reminder'),
            title: Text(l10n.walkScheduleTimedEvents),
            subtitle: Text(_reminderLabel(l10n, timed, allDay: false)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(
              _pickReminder(
                title: l10n.walkScheduleTimedEvents,
                current: timed,
                allDay: false,
                save: _prefs.setDefaultTimedReminder,
              ),
            ),
          ),
          AppListTile(
            key: const Key('settings-schedule-all-day-reminder'),
            title: Text(l10n.walkScheduleAllDayEvents),
            subtitle: Text(_reminderLabel(l10n, allDay, allDay: true)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(
              _pickReminder(
                title: l10n.walkScheduleAllDayEvents,
                current: allDay,
                allDay: true,
                save: _prefs.setDefaultAllDayReminder,
              ),
            ),
          ),
          AppFootnote(l10n.walkScheduleDefaultRemindersHint),
          AppListTile(
            key: const Key('settings-schedule-all-day-time'),
            title: Text(l10n.walkScheduleAllDayReminderTime),
            subtitle: Text(_timeLabel(_prefs.allDayReminderMinuteOfDay)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(_pickAllDayTime()),
          ),
          AppSectionHeader(l10n.walkScheduleViewTodo),
          AppSwitchTile(
            key: const Key('settings-schedule-todo-ai'),
            title: Text(l10n.walkScheduleSettingsTodoAi),
            subtitle: Text(l10n.walkScheduleSettingsTodoAiDetail),
            value: _prefs.todoAiEnabled,
            onChanged: (v) =>
                unawaited(_write(() => _prefs.setTodoAiEnabled(v))),
          ),
          AppSectionHeader(l10n.walkSettingsPermissions),
          const _PermissionTiles(),
        ],
      ),
    );
  }

  static String _reminderLabel(
    AppLocalizations l10n,
    int? minutes, {
    required bool allDay,
  }) => minutes == null
      ? l10n.walkScheduleReminderNone
      : ScheduleFormat.reminder(l10n, minutes, allDay: allDay);

  /// 자정부터 [minute] 분. 시각만 쓰므로 날짜는 아무 날이나.
  String _timeLabel(int minute) =>
      DiaryFormat.time(context, DateTime(2024, 1, 1, 0, minute));
}

/// 일정 알림이 쓰는 권한 행 — 알림 · 정확한 알람. 상태와 누르기는 알람 설정과 같다.
class _PermissionTiles extends StatelessWidget {
  const _PermissionTiles();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final permissions = context.read<SettingsPermissionsCubit>();
    return BlocBuilder<SettingsPermissionsCubit, SettingsPermissionsState>(
      builder: (context, state) => Column(
        children: [
          SettingsPermissionTile(
            key: const Key('settings-permission-notification'),
            title: l10n.walkSettingsNotification,
            description: l10n.walkScheduleNotificationDescription,
            status: settingsStatusLabel(l10n, state.notification),
            onTap: permissions.openNotification,
          ),
          SettingsPermissionTile(
            key: const Key('settings-permission-exact-alarm'),
            title: l10n.walkSettingsExactAlarm,
            description: l10n.walkScheduleExactAlarmDescription,
            status: settingsStatusLabel(l10n, state.exactAlarm),
            onTap: permissions.openExactAlarm,
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/schedule_event.dart';
import '../format/schedule_format.dart';

/// 일정 작성 화면의 알림 — 걸린 알림마다 한 행(✕ 로 뺀다)과 더하기 행. 최대 [kMaxReminders]개.
class RemindersField extends StatelessWidget {
  const RemindersField({
    required this.reminders,
    required this.allDay,
    required this.onAdd,
    required this.onRemove,
    super.key,
  });

  /// `EventContent.reminders` 와 같은 약속.
  final List<int> reminders;
  final bool allDay;
  final ValueChanged<int> onAdd;
  final ValueChanged<int> onRemove;

  List<int> get _presets => [
    for (final m in allDay ? kAllDayReminderPresets : kTimedReminderPresets)
      if (!reminders.contains(m)) m,
  ];

  bool get _full => reminders.length >= kMaxReminders;

  Future<void> _add(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final choice = await _ReminderSheet.show(
      context,
      presets: _presets,
      allDay: allDay,
    );
    if (choice == null || !context.mounted) return;
    final minutes = choice == _ReminderSheet.custom
        ? await _CustomReminderSheet.show(context, existing: reminders)
        : choice;
    if (minutes != null) onAdd(minutes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canAdd = !_full && (!allDay || _presets.isNotEmpty);
    return Column(
      children: [
        for (final m in reminders) _row(context, m),
        AppListTile(
          key: const Key('event-reminder-add'),
          leading: const Icon(Icons.add_alert_outlined),
          title: Text(l10n.walkScheduleReminderAdd),
          subtitle: _full
              ? Text(l10n.walkScheduleReminderMax(kMaxReminders))
              : null,
          enabled: canAdd,
          onTap: canAdd ? () => unawaited(_add(context)) : null,
        ),
      ],
    );
  }

  Widget _row(BuildContext context, int minutes) {
    final l10n = AppLocalizations.of(context);
    final label = ScheduleFormat.reminder(l10n, minutes, allDay: allDay);
    return AppListTile(
      leading: Icon(
        Icons.notifications_outlined,
        semanticLabel: l10n.walkScheduleReminder,
      ),
      title: Text(label),
      trailing: IconButton(
        icon: const Icon(Icons.close),
        tooltip: l10n.walkScheduleReminderRemove(label),
        onPressed: () => onRemove(minutes),
      ),
    );
  }
}

/// 알림 고르기 시트. 고른 분, 직접 입력이면 [custom].
class _ReminderSheet extends StatelessWidget {
  const _ReminderSheet({required this.presets, required this.allDay});

  final List<int> presets;
  final bool allDay;

  /// 직접 입력(고른 분과 구별한다).
  static const custom = -1;

  static Future<int?> show(
    BuildContext context, {
    required List<int> presets,
    required bool allDay,
  }) => showAppSheet<int>(
    context: context,
    builder: (_) => _ReminderSheet(presets: presets, allDay: allDay),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetScaffold(
      title: l10n.walkScheduleReminderAdd,
      children: [
        for (final m in presets)
          AppListTile(
            title: Text(ScheduleFormat.reminder(l10n, m, allDay: allDay)),
            onTap: () => Navigator.of(context).pop(m),
          ),
        // 종일 일정의 알림은 날 단위 — 고를 것이 정해져 있다.
        if (!allDay)
          AppListTile(
            title: Text(l10n.walkScheduleReminderCustom),
            onTap: () => Navigator.of(context).pop(custom),
          ),
      ],
    );
  }
}

/// 단위와 그 단위의 분.
enum _Unit {
  minute(1),
  hour(Duration.minutesPerHour),
  day(Duration.minutesPerDay);

  const _Unit(this.minutes);

  final int minutes;
}

/// 직접 입력 시트 — 숫자와 단위(분 · 시간 · 일). 정한 분.
class _CustomReminderSheet extends StatefulWidget {
  const _CustomReminderSheet({required this.existing});

  /// 이미 걸린 알림.
  final List<int> existing;

  static Future<int?> show(
    BuildContext context, {
    required List<int> existing,
  }) => showAppSheet<int>(
    context: context,
    builder: (_) => _CustomReminderSheet(existing: existing),
  );

  @override
  State<_CustomReminderSheet> createState() => _CustomReminderSheetState();
}

class _CustomReminderSheetState extends State<_CustomReminderSheet> {
  final _amount = TextEditingController();
  _Unit _unit = _Unit.minute;

  /// [kMaxReminderMinutes] 를 분으로 쓴 자릿수.
  static final _maxDigits = '$kMaxReminderMinutes'.length;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final minutes = (int.tryParse(_amount.text) ?? 0) * _unit.minutes;
    final error = minutes > kMaxReminderMinutes
        ? l10n.walkScheduleReminderTooFar(
            kMaxReminderMinutes ~/ Duration.minutesPerDay,
          )
        : minutes > 0 && widget.existing.contains(minutes)
        ? l10n.walkScheduleReminderDuplicate
        : null;
    return AppSheetScaffold(
      title: l10n.walkScheduleReminderCustom,
      bodyPadding: AppSheetScaffold.contentPadding,
      primaryAction: AppButton.primary(
        label: l10n.walkScheduleReminderAddConfirm,
        onPressed: minutes > 0 && error == null
            ? () => Navigator.of(context).pop(minutes)
            : null,
      ),
      children: [
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const Key('reminder-amount'),
          controller: _amount,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(_maxDigits),
          ],
          decoration: InputDecoration(
            labelText: l10n.walkScheduleReminderAmount,
            errorText: error,
            errorMaxLines: 3,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<_Unit>(
          showSelectedIcon: false,
          segments: [
            for (final unit in _Unit.values)
              ButtonSegment(
                value: unit,
                label: Text(switch (unit) {
                  _Unit.minute => l10n.walkScheduleReminderUnitMinute,
                  _Unit.hour => l10n.walkScheduleReminderUnitHour,
                  _Unit.day => l10n.walkScheduleReminderUnitDay,
                }),
              ),
          ],
          selected: {_unit},
          onSelectionChanged: (s) => setState(() => _unit = s.single),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/alarm/entity/alarm.dart';
import '../../../domain/alarm/entity/alarm_options.dart';
import '../../settings/widget/settings_widgets.dart';
import '../format/alarm_sound_format.dart';

/// 알람 편집 화면의 설정 행들. 행마다 지금 값을 보조 글로 보이고, 누르면 바텀시트에서 바꾼다 —
/// 알람음은 [onPickSound] 가 여는 끌기형 시트, 나머지는 보기 하나를 고르는 시트(고르면 닫힌다).
/// 실기기 QA(2026-12)에서 행마다 바꾸는 방법(새 화면 · 스위치 · 접히는 영역의 세그먼트)이 달라
/// 하나로 맞췄다.
///
/// 묶음은 둘 — "소리"(알람음 · 볼륨 · 점점 커지기 · 무음 모드)와 "울림 설정"(스누즈 간격 · 횟수 ·
/// 자동 멈춤 · 30분 전 알림). 선택지는 [AlarmOptions] 그대로다.
class AlarmSettingsSection extends StatelessWidget {
  const AlarmSettingsSection({
    required this.alarm,
    required this.onPickSound,
    required this.onVolumePercent,
    required this.onFadeSeconds,
    required this.onSilentWhenRingerMuted,
    required this.onSnoozeMinutes,
    required this.onSnoozeLimit,
    required this.onAutoStopMinutes,
    required this.onRemindBefore,
    this.enabled = true,
    super.key,
  });

  final Alarm alarm;
  final VoidCallback onPickSound;
  final ValueChanged<int> onVolumePercent;
  final ValueChanged<int> onFadeSeconds;
  final ValueChanged<bool> onSilentWhenRingerMuted;
  final ValueChanged<int> onSnoozeMinutes;
  final ValueChanged<int?> onSnoozeLimit;
  final ValueChanged<int?> onAutoStopMinutes;
  final ValueChanged<bool> onRemindBefore;

  /// 저장 · 삭제 중이면 false — 행을 누를 수 없다.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String onOff(bool on) => on ? l10n.walkAlarmSettingOn : l10n.walkAlarmSettingOff;
    String fade(int s) => s == 0 ? l10n.walkAlarmFadeOff : l10n.walkAlarmSeconds(s);
    String limit(int? n) => n == null ? l10n.walkAlarmSnoozeUnlimited : l10n.walkAlarmTimes(n);
    String autoStop(int? m) => m == null ? l10n.walkAlarmAutoStopNever : l10n.walkAlarmMinutes(m);
    const onOffOptions = [true, false];

    Widget row<T>({
      required Key key,
      required String title,
      required List<T> options,
      required T value,
      required String Function(T) labelOf,
      required ValueChanged<T> onChanged,
      String? description,
    }) => AppListTile(
      key: key,
      title: Text(title),
      subtitle: Text(labelOf(value)),
      enabled: enabled,
      onTap: enabled
          ? () => unawaited(
              _choose(
                context,
                title: title,
                description: description,
                options: options,
                value: value,
                labelOf: labelOf,
                onChanged: onChanged,
              ),
            )
          : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(l10n.walkAlarmSoundSettings),
        AppListTile(
          key: const Key('alarm-setting-sound'),
          title: Text(l10n.walkAlarmSound),
          subtitle: Text(AlarmSoundFormat.name(l10n, alarm.sound)),
          enabled: enabled,
          onTap: enabled ? onPickSound : null,
        ),
        row<int>(
          key: const Key('alarm-setting-volume'),
          title: l10n.walkAlarmVolume,
          options: AlarmOptions.volumePercents,
          value: alarm.volumePercent,
          labelOf: l10n.walkAlarmPercent,
          onChanged: onVolumePercent,
        ),
        row<int>(
          key: const Key('alarm-setting-fade'),
          title: l10n.walkAlarmFade,
          options: AlarmOptions.fadeSeconds,
          value: alarm.fadeSeconds,
          labelOf: fade,
          onChanged: onFadeSeconds,
        ),
        row<bool>(
          key: const Key('alarm-setting-silent-when-muted'),
          title: l10n.walkAlarmSilentWhenMuted,
          description: l10n.walkAlarmSilentWhenMutedHint,
          options: onOffOptions,
          value: alarm.silentWhenRingerMuted,
          labelOf: onOff,
          onChanged: onSilentWhenRingerMuted,
        ),
        AppSectionHeader(l10n.walkAlarmRingSettings),
        row<int>(
          key: const Key('alarm-setting-snooze-interval'),
          title: l10n.walkAlarmSnoozeInterval,
          options: AlarmOptions.snoozeMinutes,
          value: alarm.snoozeMinutes,
          labelOf: l10n.walkAlarmMinutes,
          onChanged: onSnoozeMinutes,
        ),
        row<int?>(
          key: const Key('alarm-setting-snooze-limit'),
          title: l10n.walkAlarmSnoozeLimit,
          options: AlarmOptions.snoozeLimits,
          value: alarm.snoozeLimit,
          labelOf: limit,
          onChanged: onSnoozeLimit,
        ),
        row<int?>(
          key: const Key('alarm-setting-auto-stop'),
          title: l10n.walkAlarmAutoStop,
          options: AlarmOptions.autoStopMinutes,
          value: alarm.autoStopMinutes,
          labelOf: autoStop,
          onChanged: onAutoStopMinutes,
        ),
        row<bool>(
          key: const Key('alarm-setting-remind-before'),
          title: l10n.walkAlarmRemindBefore,
          description: l10n.walkAlarmRemindBeforeHint,
          options: onOffOptions,
          value: alarm.remindBefore,
          labelOf: onOff,
          onChanged: onRemindBefore,
        ),
      ],
    );
  }

  /// 보기 하나를 고르는 시트를 연다. 보기는 index 로 주고받는다 — 무제한 · 안 함이 null 이라
  /// 값 그대로면 "그냥 닫음"(null)과 구별되지 않는다. 같은 값을 고르면 부르지 않는다.
  static Future<void> _choose<T>(
    BuildContext context, {
    required String title,
    required String? description,
    required List<T> options,
    required T value,
    required String Function(T) labelOf,
    required ValueChanged<T> onChanged,
  }) async {
    // 제목을 입력하던 중이면 포커스를 푼다 — 시트가 닫힐 때 키보드가 다시 올라오지 않게.
    FocusManager.instance.primaryFocus?.unfocus();
    final index = await SettingsChoiceSheet.show<int>(
      context,
      title: title,
      description: description,
      current: options.indexOf(value),
      options: [for (final (i, option) in options.indexed) (i, labelOf(option))],
    );
    if (index == null || options[index] == value) return;
    onChanged(options[index]);
  }
}

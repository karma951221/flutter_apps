import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/ai_fill/ai_filler.dart';
import '../../../domain/alarm/ai_fill/alarm_form_tools.dart';
import '../../../domain/alarm/entity/alarm.dart';
import '../../../domain/alarm/entity/alarm_sound.dart';
import '../../../domain/alarm/holiday/holiday_calendar_access.dart';
import '../../../domain/alarm/permission/alarm_permissions.dart';
import '../../../domain/alarm/usecase/alarm_use_case.dart';
import '../../ai_fill/ai_fill_bar.dart';
import '../cubit/alarm_edit_cubit.dart';
import '../cubit/alarm_edit_state.dart';
import '../cubit/alarm_edit_result.dart';
import '../format/alarm_sound_format.dart';
import '../widget/one_shot_section.dart';
import '../widget/repeat_section.dart';
import '../widget/ring_settings_section.dart';
import 'alarm_sound_page.dart';

/// 새 알람 · 알람 편집. 종류는 [initial] 로 정한다 — 한 번 알람이면 "얼마 뒤" 영역,
/// 반복 알람이면 시각 휠 · 요일 영역이고, 아래쪽(제목 · 알람음 · 무음 체크 · 접힌 울림 설정)은 같다.
/// 저장은 앱바 글자 버튼, 복제 · 삭제는 앱바 ⋮(고칠 때만) — 스크롤하지 않고 닿는다.
/// 새 알람이면 맨 위 "AI로 채우기" 줄로 짧게 적어 채울 수 있다 — 채운 값이 다른 종류면 그 종류로 바꿔 다시
/// 시작한다(편집 중 종류가 바뀌는 유일한 길).
/// 저장하면 울릴 때까지 남은 시간을, 삭제하면 되돌릴 값을 [AlarmEditResult] 로 돌려주며 닫힌다
/// (목록이 스낵바를 띄운다). 그냥 닫으면 결과는 null.
class AlarmEditPage extends StatefulWidget {
  const AlarmEditPage({required this.initial, super.key});

  final Alarm initial;

  @override
  State<AlarmEditPage> createState() => _AlarmEditPageState();
}

class _AlarmEditPageState extends State<AlarmEditPage> {
  /// 화면이 시작한 값. 처음엔 [AlarmEditPage.initial], AI로 채우면 채운 값.
  late Alarm _initial = widget.initial;
  late AlarmEditCubit _cubit = _cubitFor(_initial);
  late final _label = TextEditingController(text: widget.initial.label);
  final _clock = getIt<Clock>();

  /// 종류는 시작 값으로 정하고 바꾸지 않는다 — 반복 알람의 요일을 다 꺼도 이 화면이다. AI로 채워 다시
  /// 시작할 때만 바뀐다([_applyFill]).
  late bool _oneShot = _initial.isOneShot;

  /// AI로 채워 다시 시작한 횟수 — 시각 휠 · 한 번 영역을 새 값으로 다시 그리게 키로 쓴다.
  int _fills = 0;

  /// 남은 시간 · 울릴 시각 · 저장 가능 여부의 기준 시각. 매분 0초와, 고정 모드에서 남은 시간이
  /// 1분 밑으로 내려가는 순간에 새로 읽는다. 울릴 시각을 바꾸거나 저장할 때도 새로 읽는다.
  late DateTime _now = _clock.now();
  Timer? _refresh;

  static const _labelMaxLength = AlarmFormTools.labelMax;

  @override
  void initState() {
    super.initState();
    _scheduleRefresh();
  }

  /// 다음 분 0초, 고정 모드면 저장이 잠기는 순간 중 먼저 오는 때에 [_refreshNow] 를 건다.
  AlarmEditCubit _cubitFor(Alarm initial) => AlarmEditCubit(
    getIt<AlarmUseCase>(),
    getIt<AlarmPermissions>(),
    _clock,
    initial,
    holidayCalendar: getIt<HolidayCalendarAccess>(),
  );

  /// AI로 채운 [draft] 로 다시 시작한다 — 지금 고른 알람음 · 울림 설정은 두고 시각 · 반복 · 라벨만
  /// 바꾼다. 종류가 다르면 그 종류가 된다.
  void _applyFill(AlarmFillDraft draft) {
    final next = draft.applyTo(_cubit.state.alarm, _clock.now());
    final old = _cubit;
    setState(() {
      _initial = next;
      _oneShot = next.isOneShot;
      _cubit = _cubitFor(next);
      _fills++;
    });
    _label.text = next.label;
    unawaited(old.close());
    _refreshNow();
  }

  /// 채우지 못했으면 적은 글을 제목 칸에 넣어 직접 입력으로 잇는다.
  void _applyFallback(String text) {
    final label = AlarmFormTools.clipLabel(text);
    _label.text = label;
    _cubit.setLabel(label);
  }

  void _scheduleRefresh() {
    _refresh?.cancel();
    final now = _now;
    var next = DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
    final fixedAt = _oneShot ? _cubit.state.draft.fixedAt : null;
    if (fixedAt != null) {
      // canSave 는 1분 "이상"이라 정확히 1분 남은 순간은 아직 저장할 수 있다 — 그 바로 뒤.
      final lock = fixedAt
          .subtract(const Duration(minutes: 1))
          .add(const Duration(milliseconds: 1));
      if (lock.isAfter(now) && lock.isBefore(next)) next = lock;
    }
    _refresh = Timer(next.difference(now), () {
      if (mounted) _refreshNow();
    });
  }

  void _refreshNow() {
    setState(() => _now = _clock.now());
    _scheduleRefresh();
  }

  /// 울릴 시각이 바뀌면 기준 시각도 새로 읽는다 — 고른 시각이 1분 안이면 바로 잠긴다.
  void _editDraft(VoidCallback edit) {
    edit();
    _refreshNow();
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _cubit.close();
    _label.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    // 버튼은 마지막 기준 시각으로 켜졌다. 지금 시각으로 다시 보고, 1분 미만이면 저장하지 않고
    // 잠금 · 안내로 돌린다(cubit 은 같은 판단에서 던진다).
    _refreshNow();
    if (!_cubit.canSave(_now)) return;
    try {
      final result = await _cubit.save();
      if (!mounted) return;
      Navigator.of(context).pop(result == null ? null : AlarmEditResult.saved(result));
    } on Object {
      if (!mounted) return;
      AppSnackBar.show(context, message: l10n.walkAlarmSaveFailed, type: AppSnackBarType.error);
    }
  }

  Future<void> _pickSound() async {
    // 제목을 입력하던 중이면 포커스를 푼다 — 그대로 두면 선택 화면에서 돌아올 때 라우트가
    // 제목 칸에 포커스를 되돌려 키보드가 다시 올라온다. 범위(scope) 노드가 아니라 포커스를 쥔
    // 노드를 풀어야 이 화면 범위의 포커스 기록도 비워진다.
    FocusManager.instance.primaryFocus?.unfocus();
    final sound = await Navigator.of(context).push<AlarmSound>(
      MaterialPageRoute(builder: (_) => AlarmSoundPage(initial: _cubit.state.alarm.sound)),
    );
    if (sound != null) _cubit.setSound(sound);
  }

  /// 묻지 않고 지운 뒤 닫는다 — 되돌리기는 돌아간 목록의 스낵바가 맡는다(이 화면의 cubit 은 닫힌다).
  /// 실패하면 닫지 않는다.
  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    try {
      final deleted = await _cubit.delete();
      if (!mounted) return;
      Navigator.of(context).pop(deleted == null ? null : AlarmEditResult.deleted(deleted));
    } on Object {
      if (!mounted) return;
      AppSnackBar.show(context, message: l10n.walkAlarmSaveFailed, type: AppSnackBarType.error);
    }
  }

  /// 앱바 메뉴 [복제] — 저장된 설정의 저장 전 알람으로 편집 화면을 위에 연다. 복제본을 저장하면
  /// 그 결과(남은 시간 · 쉬는 중)로 이 화면도 닫혀 목록이 스낵바를 띄운다. 그냥 닫으면 이 화면으로 돌아온다.
  Future<void> _duplicate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await Navigator.of(context).push<AlarmEditResult>(
      MaterialPageRoute(
        builder: (_) => AlarmEditPage(initial: widget.initial.duplicate(_clock.now())),
      ),
    );
    if (result != null && mounted) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AlarmEditCubit, AlarmEditState>(
      bloc: _cubit,
      builder: (context, state) {
        final canSave = _cubit.canSave(_now);
        return Scaffold(
          appBar: AppBar(
            title: Text(
              !state.isNew
                  ? l10n.walkAlarmEdit
                  : _oneShot
                  ? l10n.walkAlarmNewOneShot
                  : l10n.walkAlarmNewRepeat,
            ),
            // 저장은 앱바에 — 폼이 길어(울림 설정 등) 맨 아래 버튼은 스크롤해야 닿았다(실기기 QA).
            actions: [
              AppButton.text(
                key: const Key('alarm-save'),
                compact: true,
                label: l10n.commonSave,
                onPressed: canSave && !state.busy ? _save : null,
              ),
              if (!state.isNew)
                AppOverflowMenu<_EditMenuAction>(
                  enabled: !state.busy,
                  items: [
                    AppOverflowMenuItem(
                      value: _EditMenuAction.duplicate,
                      label: l10n.walkAlarmDuplicate,
                      icon: Icons.content_copy_outlined,
                    ),
                    AppOverflowMenuItem(
                      value: _EditMenuAction.delete,
                      label: l10n.commonDelete,
                      icon: Icons.delete_outline,
                      isDestructive: true,
                    ),
                  ],
                  onSelected: (action) => switch (action) {
                    _EditMenuAction.duplicate => _duplicate(),
                    _EditMenuAction.delete => _delete(),
                  },
                ),
            ],
            // 저장 · 삭제하는 동안 — 앱바 아래 가는 진행 막대.
            bottom: state.busy
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(AppSpacing.xs),
                    child: LinearProgressIndicator(key: Key('alarm-busy')),
                  )
                : null,
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // 새 알람만 — 짧게 적으면 AI 가 채운다(저장은 사람이). 준비가 안 됐으면 그리지 않는다.
                if (state.isNew && getIt.isRegistered<AiFiller>())
                  AiFillBar<AlarmFillDraft>(
                    form: getIt<AlarmFormTools>(),
                    hintText: l10n.walkAlarmAiFillHint,
                    onFilled: _applyFill,
                    onFallback: _applyFallback,
                  ),
                if (_oneShot)
                  OneShotSection(
                    key: ValueKey(('one-shot', _fills)),
                    draft: state.draft,
                    now: _now,
                    enabled: !state.busy,
                    onAdd: (step) => _editDraft(() => _cubit.addOffset(step)),
                    onReset: () => _editDraft(_cubit.resetOffset),
                    onFixAt: (hour, minute) => _editDraft(() => _cubit.fixOneShotAt(hour, minute)),
                  )
                else
                  RepeatSection(
                    key: ValueKey(('repeat', _fills)),
                    initialHour: _initial.hour,
                    initialMinute: _initial.minute,
                    repeat: state.alarm.repeat,
                    onTimeChanged: _cubit.setTime,
                    onToggleDay: _cubit.toggleDay,
                    onPreset: _cubit.applyPreset,
                    // 앱바 [저장]이 꺼진 까닭 — 요약 줄 자리에.
                    emptyHint: l10n.walkAlarmNeedDays,
                  ),
                // 앱바 [저장]이 꺼진 까닭 — 고칠 자리 바로 아래에.
                if (_oneShot && !canSave)
                  AppFootnote(
                    l10n.walkAlarmNeedTime,
                    key: const Key('alarm-cannot-save'),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _label,
                  maxLength: _labelMaxLength,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l10n.walkAlarmTitle,
                    hintText: l10n.walkAlarmTitleHint,
                  ),
                  onChanged: _cubit.setLabel,
                ),
                AppListTile(
                  title: Text(l10n.walkAlarmSound),
                  subtitle: Text(AlarmSoundFormat.name(l10n, state.alarm.sound)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: state.busy ? null : _pickSound,
                ),
                AppSwitchTile(
                  switchKey: const Key('alarm-silent-when-muted'),
                  title: Text(l10n.walkAlarmSilentWhenMuted),
                  subtitle: Text(l10n.walkAlarmSilentWhenMutedHint),
                  value: state.alarm.silentWhenRingerMuted,
                  onChanged: state.busy ? null : _cubit.setSilentWhenRingerMuted,
                ),
                RingSettingsSection(
                  alarm: state.alarm,
                  enabled: !state.busy,
                  onVolumePercent: _cubit.setVolumePercent,
                  onFadeSeconds: _cubit.setFadeSeconds,
                  onSnoozeMinutes: _cubit.setSnoozeMinutes,
                  onSnoozeLimit: _cubit.setSnoozeLimit,
                  onAutoStopMinutes: _cubit.setAutoStopMinutes,
                  onRemindBefore: _cubit.setRemindBefore,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 편집 화면 앱바 메뉴 항목.
enum _EditMenuAction { duplicate, delete }

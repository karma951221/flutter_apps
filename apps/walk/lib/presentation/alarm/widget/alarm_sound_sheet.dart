import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/alarm/entity/alarm_sound.dart';
import '../../../domain/alarm/sound/alarm_sound_source.dart';
import '../cubit/alarm_sound_cubit.dart';
import '../cubit/alarm_sound_state.dart';
import '../format/alarm_sound_format.dart';

/// 알람음 선택 시트를 연다. "선택" 하면 고른 [AlarmSound] 를, 그냥 닫으면 null 을 돌려준다.
Future<AlarmSound?> showAlarmSoundSheet(
  BuildContext context,
  AlarmSound initial,
) => showAppSheet<AlarmSound>(
  context: context,
  builder: (_) => AlarmSoundSheet(initial: initial),
);

/// 알람음 선택(끌기형 바텀시트 — 편집 화면의 다른 설정 행과 같은 모양). 시스템 기본 · 앱 소리 ·
/// 기기 알람음 · 내 파일 구역에서 고르고 미리 듣는다. "선택" 하면 고른 [AlarmSound] 를 결과로
/// 돌려주며 닫힌다. 그냥 닫으면(끌어 내리기 · 바깥 · 뒤로) 결과는 null.
///
/// 복사 · 파일 실패는 시트 위에 안내 띠로 보인다 — 스낵바는 시트에 가려진다.
class AlarmSoundSheet extends StatefulWidget {
  const AlarmSoundSheet({required this.initial, super.key});

  final AlarmSound initial;

  @override
  State<AlarmSoundSheet> createState() => _AlarmSoundSheetState();
}

class _AlarmSoundSheetState extends State<AlarmSoundSheet> {
  late final _cubit = AlarmSoundCubit(getIt<AlarmSoundSource>(), widget.initial)
    ..load();

  /// 홈 · 화면 잠금으로 앱이 가려지면 미리 듣기를 멈춘다. 화면은 그대로 두므로 dispose 로는 못 잡는다.
  late final AppLifecycleListener _lifecycle;

  /// 마지막 실패 안내. 다른 소리를 고르거나 다시 시도하면 지운다.
  String? _error;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _cubit.pausePreview);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _error = null);
    try {
      final sound = await _cubit.confirm();
      if (mounted) Navigator.of(context).pop(sound);
    } on Object {
      if (!mounted) return;
      setState(() => _error = l10n.walkAlarmSoundImportFailed);
    }
  }

  /// 기기의 오디오 파일을 고른다. 취소는 조용히, 실패(너무 큼 · 재생 불가)만 안내한다.
  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _error = null);
    final result = await _cubit.pickFile(
      fallbackTitle: l10n.walkAlarmSoundFileDefaultTitle,
    );
    if (result != PickFileResult.failed || !mounted) return;
    setState(() => _error = l10n.walkAlarmSoundFileFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AlarmSoundCubit, AlarmSoundState>(
      bloc: _cubit,
      builder: (context, state) {
        Widget row(String title, AlarmSoundChoice choice) => AppSelectTile(
          title: Text(title),
          selected: state.selected == choice,
          onTap: state.importing
              ? null
              : () {
                  setState(() => _error = null);
                  _cubit.select(choice);
                },
        );
        final error = _error;
        return AppSheetScaffold.draggable(
          title: l10n.walkAlarmSound,
          initialSize: 0.75,
          primaryAction: AppButton.primary(
            label: l10n.walkAlarmSoundSelect,
            isLoading: state.importing,
            onPressed: _confirm,
          ),
          children: [
            if (error != null)
              AppBanner(
                key: const Key('alarm-sound-error'),
                tone: AppBannerTone.error,
                message: error,
              ),
            AppSectionHeader(l10n.walkAlarmSoundDefaultSection),
            row(l10n.walkAlarmSoundSystem, const AlarmSoundChoice.system()),
            AppSectionHeader(l10n.walkAlarmSoundBundledSection),
            for (final asset in BundledAlarmSounds.all)
              row(
                AlarmSoundFormat.bundled(l10n, asset),
                AlarmSoundChoice.bundled(asset),
              ),
            AppSectionHeader(l10n.walkAlarmSoundDeviceSection),
            ...switch (state.ringtones) {
              DeviceRingtonesLoading() => const [
                SizedBox(height: AppSpacing.xl * 3, child: AppLoading()),
              ],
              DeviceRingtonesLoaded(:final items) when items.isNotEmpty => [
                for (final ringtone in items)
                  row(ringtone.title, AlarmSoundChoice.device(ringtone)),
              ],
              DeviceRingtonesLoaded() || DeviceRingtonesFailure() => [
                AppPlaceholder(
                  icon: Icons.music_off_outlined,
                  message: l10n.walkAlarmSoundDeviceUnavailable,
                ),
              ],
            },
            AppSectionHeader(l10n.walkAlarmSoundFileSection),
            if (state.myFile case final FileAlarmSound myFile)
              row(myFile.title, AlarmSoundChoice.file(myFile)),
            AppListTile(
              leading: const Icon(Icons.audio_file_outlined),
              title: Text(l10n.walkAlarmSoundPickFile),
              onTap: state.importing ? null : _pickFile,
            ),
          ],
        );
      },
    );
  }
}

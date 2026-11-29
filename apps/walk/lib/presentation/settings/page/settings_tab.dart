import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/location/entity/record_interval.dart';
import '../../../domain/location/recorder/recorder_status.dart';
import '../../../domain/settings/entity/app_settings.dart';
import '../../chat/widget/chat_vendor_icon.dart';
import '../../map/cubit/map_record_cubit.dart';
import '../../map/cubit/map_record_state.dart';
import '../../map/widget/enable_location_record.dart';
import '../../map/widget/record_interval_sheet.dart';
import '../../profile/cubit/profile_cubit.dart';
import '../../profile/page/profile_page.dart';
import '../../profile/widget/profile_avatar.dart';
import '../../transit/open_transit_key_settings.dart';
import '../cubit/connection_status_cubit.dart';
import '../cubit/diary_settings_cubit.dart';
import '../cubit/theme_cubit.dart';
import '../open_settings.dart';
import '../widget/lock_settings_section.dart';

/// 하단 넷째 탭 — 앱 전역 설정. 잠금 밖이다(잠겨 있어도 열린다).
///
/// 프로필 머리 → 화면(테마) → 잠금 → 데이터(백업) → API 키 · 연결 → 위치 → 기능별 설정 → 앱 정보.
/// 기능 설정의 원본은 각 탭 ⋮ 의 "○○ 설정"이고 여기는 바로가기다. 잠금 아래 화면(물어보기 · 지도 ·
/// 일기 설정)은 [openSettings] 가 잠금 화면을 거쳐 연다.
///
/// [active] 가 켜질 때와 위에 연 화면이 닫힐 때 잠금 · 프로필 · 연결 · 위치 기록 상태를 다시 읽는다.
class SettingsTab extends StatefulWidget {
  const SettingsTab({required this.active, super.key});

  /// 이 탭이 보이는지.
  final bool active;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  @override
  void initState() {
    super.initState();
    if (widget.active) _refresh();
  }

  @override
  void didUpdateWidget(SettingsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _refresh();
  }

  void _refresh() {
    context.read<ProfileCubit>().load();
    unawaited(context.read<DiarySettingsCubit>().load());
    unawaited(context.read<ConnectionStatusCubit>().load());
    unawaited(context.read<MapRecordCubit>().load());
  }

  Future<void> _open(SettingsTarget target) async {
    await openSettings(context, target);
    if (mounted) _refresh();
  }

  Future<void> _openProfile() async {
    await ProfilePage.open(context);
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget shortcut(
      SettingsTarget target,
      IconData icon,
      String title, {
      Widget? subtitle,
    }) => AppListTile(
      key: Key('settings-open-${target.name}'),
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(_open(target)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.walkShellTabSettings)),
      body: ListView(
        children: [
          _ProfileHeader(onTap: () => unawaited(_openProfile())),
          AppSectionHeader(l10n.walkAppSettingsDisplay),
          const _ThemeSettingsChoices(),
          AppSectionHeader(l10n.walkAppSettingsLock),
          const LockSettingsSection(),
          AppSectionHeader(l10n.walkSettingsData),
          shortcut(
            SettingsTarget.backup,
            Icons.backup_outlined,
            l10n.walkBackupSettingsTitle,
          ),
          AppSectionHeader(l10n.walkSettingsConnections),
          shortcut(
            SettingsTarget.chat,
            Icons.key_outlined,
            l10n.walkSettingsAiConnection,
            subtitle: const _AiConnectionLabel(),
          ),
          AppListTile(
            key: const Key('settings-open-transit'),
            leading: const Icon(Icons.directions_transit_outlined),
            title: Text(l10n.walkTransitSettingsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(openTransitKeySettings(context)),
          ),
          AppSectionHeader(l10n.walkSettingsLocation),
          const _LocationRecordSwitch(),
          shortcut(
            SettingsTarget.map,
            Icons.map_outlined,
            l10n.walkMapSettingsTitle,
          ),
          AppSectionHeader(l10n.walkAppSettingsFeatures),
          shortcut(
            SettingsTarget.diary,
            Icons.book_outlined,
            l10n.walkDiarySettingsTitle,
          ),
          shortcut(
            SettingsTarget.alarm,
            Icons.alarm_outlined,
            l10n.walkAlarmSettingsTitle,
          ),
          shortcut(
            SettingsTarget.schedule,
            Icons.calendar_month_outlined,
            l10n.walkScheduleSettingsTitle,
          ),
          shortcut(
            SettingsTarget.walk,
            Icons.directions_walk_outlined,
            l10n.walkWalkSettingsTitle,
          ),
          AppSectionHeader(l10n.walkSettingsAbout),
          AppListTile(
            key: const Key('settings-licenses'),
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.walkSettingsLicenses),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'Life Log'),
          ),
        ],
      ),
    );
  }
}

/// 프로필 머리 — 아바타 · 이름 · 한 줄 소개. 누르면 편집.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        final named = profile.name.trim().isNotEmpty;
        return AppListTile(
          key: const Key('settings-profile'),
          leading: ProfileAvatar(
            name: profile.name,
            photoPath: state.photoPath,
          ),
          title: Text(named ? profile.name : l10n.walkProfileCreate),
          subtitle: Text(
            named
                ? (profile.bio.isEmpty ? l10n.walkProfileTitle : profile.bio)
                : l10n.walkProfileCreateHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        );
      },
    );
  }
}

/// AI 연결 행 부제 — 연결된 벤더 이름 또는 "연결 안 됨". 읽기 전이면 비운다.
class _AiConnectionLabel extends StatelessWidget {
  const _AiConnectionLabel();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = context.watch<ConnectionStatusCubit>().state;
    if (!status.loaded) return const SizedBox.shrink();
    final ai = status.ai;
    return Text(
      ai == null ? l10n.walkSettingsAiNotConnected : chatVendorName(l10n, ai),
    );
  }
}

/// 위치 기록 스위치 — 지도 탭 · 지도 설정과 같은 셸의 [MapRecordCubit] 을 본다(한 원본).
///
/// 켜기는 지도와 같은 [enableLocationRecord](이유 설명 · 권한 · 스낵바), 끄기는 지도 설정처럼 확인
/// 없이 멈춘다. 권한을 잃어 멈춘(blocked) 상태는 켠 채 "멈춤"으로 보이고, 누르면 끄지 않고 다시
/// 켜는 흐름으로 간다(끄기는 지도 설정에서). 읽기 전 · 바꾸는 중에는 비활성. 잠금 밖이다 — 켜고
/// 끄기는 기록 내용을 보이지 않는다.
class _LocationRecordSwitch extends StatelessWidget {
  const _LocationRecordSwitch();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<MapRecordCubit>();
    return BlocBuilder<MapRecordCubit, MapRecordState>(
      buildWhen: (a, b) =>
          a.status != b.status || a.loaded != b.loaded || a.busy != b.busy,
      builder: (context, state) {
        final enabled = state.loaded && !state.busy;
        return AppSwitchTile(
          key: const Key('settings-location-record'),
          switchKey: const Key('settings-location-record-switch'),
          leading: const Icon(Icons.my_location_outlined),
          title: Text(l10n.walkMapSettingsRecord),
          subtitle: const _LocationRecordLabel(),
          value: state.status is! RecorderOff,
          onChanged: enabled
              ? (on) => unawaited(_toggle(context, cubit, on))
              : null,
        );
      },
    );
  }

  Future<void> _toggle(
    BuildContext context,
    MapRecordCubit cubit,
    bool on,
  ) async {
    if (!on && cubit.state.status is RecorderRunning) {
      return disableLocationRecord(context, cubit);
    }
    await enableLocationRecord(context, cubit);
  }
}

/// 위치 기록 행 부제 — 꺼짐 · 켜짐 · 켜짐 · 자세히 기록 · 멈춤. 읽기 전이면 비운다.
class _LocationRecordLabel extends StatelessWidget {
  const _LocationRecordLabel();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<MapRecordCubit, MapRecordState>(
      buildWhen: (a, b) => a.status != b.status || a.loaded != b.loaded,
      builder: (context, state) {
        if (!state.loaded) return const SizedBox.shrink();
        return Text(switch (state.status) {
          RecorderOff() => l10n.walkSettingsLocationOff,
          RecorderBlocked() => l10n.walkSettingsLocationBlocked,
          final RecorderRunning status => switch (recordIntervalOf(status)!) {
            RecordIntervalNormal() => l10n.walkSettingsLocationOn,
            final interval => l10n.walkSettingsLocationInterval(
              recordIntervalLabel(l10n, interval),
            ),
          },
        });
      },
    );
  }
}

/// 테마 고르기 — 시스템 · 라이트 · 다크.
class _ThemeSettingsChoices extends StatelessWidget {
  const _ThemeSettingsChoices();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ThemeCubit, AppThemeMode>(
      builder: (context, mode) => Column(
        children: [
          for (final (value, label) in [
            (AppThemeMode.system, l10n.walkSettingsThemeSystem),
            (AppThemeMode.light, l10n.walkSettingsThemeLight),
            (AppThemeMode.dark, l10n.walkSettingsThemeDark),
          ])
            AppSelectTile(
              key: Key('settings-theme-${value.name}'),
              title: Text(label),
              selected: value == mode,
              onTap: () => context.read<ThemeCubit>().select(value),
            ),
        ],
      ),
    );
  }
}

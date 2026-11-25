import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../settings/open_settings.dart';

/// [FeatureMenu] 위쪽의 화면별 항목 하나(예: 알람 기록 · 휴지통).
class FeatureMenuEntry {
  const FeatureMenuEntry({
    required this.label,
    required this.onTap,
    this.icon,
    this.key,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  /// 메뉴 행에 붙는다 — 테스트가 라벨 없이 찾게 한다.
  final Key? key;

  /// 되돌릴 수 없는 항목 — error 색.
  final bool isDestructive;
}

/// 탭 앱바 오른쪽 끝의 ⋮ — 화면별 항목, 그 아래 "○○ 설정".
///
/// 설정 화면은 [openSettings] 로 연다. 그래서 셸의 설정 cubit 다섯 아래에 있어야 한다.
/// 설정 탭에 없는 기능 전용 설정(길찾기 키)은 [customSettings] 가 같은 자리(맨 아래)에 놓는다.
/// 설정할 것이 없는 기능(날씨)은 [settings] · [customSettings] 를 모두 비운다.
/// 앱 전역 설정은 하단 설정 탭이라 여기 없다. 잠긴 동안(일기 · 지도 · 물어보기)에는
/// [showFeatureSettings] 를 꺼 항목을 모두 숨기고, 항목이 없으면 ⋮ 자체를 그리지 않는다.
class FeatureMenu extends StatelessWidget {
  const FeatureMenu({
    this.settings,
    this.customSettings,
    this.entries = const [],
    this.showFeatureSettings = true,
    super.key,
  }) : assert(
         settings == null || customSettings == null,
         'settings 와 customSettings 중 하나만',
       );

  /// "○○ 설정"이 여는 곳. null 이면 설정 탭 항목이 없다.
  final SettingsTarget? settings;

  /// 설정 탭에 없는 "○○ 설정" — 맨 아래 자리에 [settings] 대신 놓인다(예: 길찾기 키 설정).
  final FeatureMenuEntry? customSettings;

  /// 위쪽 화면별 항목.
  final List<FeatureMenuEntry> entries;

  /// false 면 아무 항목도 없어 ⋮ 를 그리지 않는다(잠긴 동안). [entries] 도 숨긴다.
  final bool showFeatureSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = this.settings;
    final custom = customSettings;
    AppOverflowMenuItem<VoidCallback> item(FeatureMenuEntry entry) =>
        AppOverflowMenuItem(
          key: entry.key,
          value: entry.onTap,
          label: entry.label,
          icon: entry.icon,
          isDestructive: entry.isDestructive,
        );
    final items = <AppOverflowMenuItem<VoidCallback>>[
      if (showFeatureSettings) ...[
        for (final entry in entries) item(entry),
        if (custom != null) item(custom),
        if (settings != null)
          AppOverflowMenuItem(
            key: Key('menu-settings-${settings.name}'),
            value: () => openSettings(context, settings),
            label: _settingsLabel(l10n, settings),
          ),
      ],
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return AppOverflowMenu<VoidCallback>(
      items: items,
      onSelected: (action) => action(),
    );
  }

  static String _settingsLabel(AppLocalizations l10n, SettingsTarget target) =>
      switch (target) {
        SettingsTarget.diary => l10n.walkDiarySettingsTitle,
        SettingsTarget.chat => l10n.walkChatSettingsTitle,
        SettingsTarget.alarm => l10n.walkAlarmSettingsTitle,
        SettingsTarget.schedule => l10n.walkScheduleSettingsTitle,
        SettingsTarget.walk => l10n.walkWalkSettingsTitle,
        SettingsTarget.map => l10n.walkMapSettingsTitle,
        SettingsTarget.backup => l10n.walkBackupSettingsTitle,
      };
}

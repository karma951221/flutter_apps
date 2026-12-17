import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../cubit/diary_settings_cubit.dart';
import '../cubit/diary_settings_state.dart';

/// 일기 설정 › 위치 — 위치 자동 기록(스펙 2026-12-17, 기본 켬).
class DiaryLocationSection extends StatelessWidget {
  const DiaryLocationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<DiarySettingsCubit, DiarySettingsState>(
      buildWhen: (a, b) => a.autoLocation != b.autoLocation,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(l10n.walkDiaryLocationSettingsSection),
          AppSwitchTile(
            key: const Key('settings-diary-auto-location'),
            leading: const Icon(Icons.place_outlined),
            title: Text(l10n.walkDiaryAutoLocation),
            subtitle: Text(l10n.walkDiaryAutoLocationDescription),
            value: state.autoLocation,
            onChanged: context.read<DiarySettingsCubit>().setAutoLocation,
          ),
        ],
      ),
    );
  }
}

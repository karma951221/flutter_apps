import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';
import 'package:permission/permission.dart';

import '../../settings/cubit/settings_permissions_cubit.dart';
import '../../settings/cubit/settings_permissions_state.dart';
import '../cubit/schedule_state.dart';

/// 일정 화면 맨 위의 띠 — 알림 권한이 막혔을 때와 알림을 걸지 못했을 때. 없으면 아무것도 그리지 않는다.
///
/// 권한은 셸의 [SettingsPermissionsCubit] 이 복귀 · 화면 복귀 때 다시 읽는다.
class ScheduleReminderBanners extends StatelessWidget {
  const ScheduleReminderBanners({required this.state, super.key});

  final ScheduleState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SettingsPermissionsCubit, SettingsPermissionsState>(
      builder: (context, permissions) {
        final notification = permissions.notification;
        // 아직 확인 중이거나 알림 붙은 일정이 없으면(묻기 전이다) 알리지 않는다.
        final blocked =
            state.hasReminders &&
            notification != null &&
            notification != PermissionStatus.granted;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (blocked)
              AppBanner(
                tone: AppBannerTone.warning,
                message: l10n.walkScheduleNotificationBlocked,
                actionLabel: l10n.walkOpenSettings,
                onAction: () => unawaited(
                  context
                      .read<SettingsPermissionsCubit>()
                      .openNotificationSettings(),
                ),
              ),
            if (state.remindersFailed)
              AppBanner(
                tone: AppBannerTone.warning,
                message: l10n.walkScheduleRemindersFailed,
              ),
          ],
        );
      },
    );
  }
}

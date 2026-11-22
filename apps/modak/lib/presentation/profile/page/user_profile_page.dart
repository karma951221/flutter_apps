import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/safety/entity/report_target.dart';
import '../../common/failure_message.dart';
import '../../safety/widget/block_confirm.dart';
import '../../safety/widget/report_sheet.dart';
import '../../theme/modak_theme.dart';
import '../cubit/user_profile_cubit.dart';
import '../cubit/user_profile_state.dart';

/// 사람 프로필(/users/:id) — 닉네임 · 소개 · 동네 · 관심사 · 신고 · 차단. 내 프로필이면 동작이 없다.
class UserProfilePage extends StatelessWidget {
  const UserProfilePage({
    required this.userId,
    required this.onBlocked,
    super.key,
  });

  final String userId;

  /// 차단 뒤 이 화면을 닫는다.
  final VoidCallback onBlocked;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<UserProfileCubit>()..load(userId),
    child: _UserProfileView(userId: userId, onBlocked: onBlocked),
  );
}

enum _ProfileAction { report, block }

class _UserProfileView extends StatelessWidget {
  const _UserProfileView({required this.userId, required this.onBlocked});

  final String userId;
  final VoidCallback onBlocked;

  Future<void> _onAction(
    BuildContext context,
    UserProfileLoaded state,
    _ProfileAction action,
  ) async {
    switch (action) {
      case _ProfileAction.report:
        await showReportSheet(context, ReportTarget.user(userId));
      case _ProfileAction.block:
        final cubit = context.read<UserProfileCubit>();
        final confirmed = await confirmBlock(context, state.profile.nickname);
        if (!confirmed || !context.mounted) return;
        final failure = await cubit.block();
        if (!context.mounted) return;
        if (showActionResult(context, failure, success: blockedMessage)) {
          onBlocked();
        }
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<UserProfileCubit, UserProfileState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(switch (state) {
              UserProfileLoaded(:final profile) => profile.nickname,
              _ => '사람',
            }),
            actions: [
              if (state case final UserProfileLoaded loaded when !loaded.isMe)
                AppOverflowMenu<_ProfileAction>(
                  key: const Key('user-menu'),
                  enabled: !loaded.isBlocking,
                  items: const [
                    AppOverflowMenuItem(
                      value: _ProfileAction.report,
                      label: '신고',
                      icon: Icons.flag_outlined,
                    ),
                    AppOverflowMenuItem(
                      value: _ProfileAction.block,
                      label: blockLabel,
                      icon: Icons.block_outlined,
                      isDestructive: true,
                    ),
                  ],
                  onSelected: (action) => _onAction(context, loaded, action),
                ),
            ],
          ),
          body: switch (state) {
            UserProfileLoading() => const AppLoading(delayed: true),
            UserProfileFailed(:final failure) => Center(
              child: AppPlaceholder(
                icon: Icons.cloud_off_outlined,
                message: failureMessage(context, failure),
                actionLabel: '다시 시도',
                onAction: () => context.read<UserProfileCubit>().load(userId),
              ),
            ),
            UserProfileLoaded() => _body(context, state),
          },
        ),
      );

  Widget _body(BuildContext context, UserProfileLoaded state) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final profile = state.profile;
    final region = profile.region;
    final bio = profile.bio;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Center(
          child: AppAvatar(
            nickname: profile.nickname,
            imageUrl: profile.avatarUrl,
            radius: ModakSize.avatarProfile,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          profile.nickname,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        if (region != null && region.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(region, textAlign: TextAlign.center, style: muted),
        ],
        if (bio != null && bio.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(bio, style: theme.textTheme.bodyLarge),
        ],
        if (state.interestLabels.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          const AppSectionHeader('관심사'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final label in state.interestLabels)
                Chip(label: Text(label)),
            ],
          ),
        ],
      ],
    );
  }
}

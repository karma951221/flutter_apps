import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/profile/entity/modak_profile.dart';
import '../../session/cubit/session_cubit.dart';
import '../../session/cubit/session_state.dart';
import '../../theme/modak_theme.dart';

/// 나 탭(/me) — 내 프로필 요약 · 프로필 고치기 · 차단한 사람 · 로그아웃.
///
/// 프로필은 앱 전역 [SessionCubit] 에서 읽는다(고치고 나면 라우터가 세션을 다시 읽는다).
class MePage extends StatelessWidget {
  const MePage({
    required this.onEditProfile,
    required this.onOpenBlocked,
    required this.onSignOut,
    super.key,
  });

  final VoidCallback onEditProfile;
  final VoidCallback onOpenBlocked;

  /// 확인 다이얼로그를 지난 뒤에만 부른다.
  final VoidCallback onSignOut;

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: '로그아웃할까요?',
      content: '다시 로그인하면 내 모닥이 그대로 있어요.',
      confirmLabel: '로그아웃',
      isDestructive: false,
    );
    if (confirmed) onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final profile = switch (context.watch<SessionCubit>().state) {
      SessionReady(:final profile) => profile,
      SessionNeedsOnboarding(:final profile) => profile,
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('나')),
      body: profile == null
          ? const AppLoading(delayed: true)
          : ListView(
              children: [
                _ProfileSummary(profile: profile),
                const Divider(),
                AppListTile(
                  key: const Key('me-edit-profile'),
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('프로필 고치기'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onEditProfile,
                ),
                AppListTile(
                  key: const Key('me-blocked'),
                  leading: const Icon(Icons.block_outlined),
                  title: const Text('차단한 사람'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onOpenBlocked,
                ),
                AppListTile(
                  key: const Key('me-sign-out'),
                  leading: const Icon(Icons.logout),
                  title: const Text('로그아웃'),
                  onTap: () => _confirmSignOut(context),
                ),
              ],
            ),
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.profile});

  final ModakProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final region = profile.region;
    final bio = profile.bio;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(
            nickname: profile.nickname,
            imageUrl: profile.avatarUrl,
            radius: ModakSize.avatarProfile,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.nickname, style: theme.textTheme.titleMedium),
                if (region != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(region, style: muted),
                ],
                if (bio != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(bio, style: theme.textTheme.bodyMedium),
                ],
                if (profile.interests.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text('관심사 ${profile.interests.length}개', style: muted),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

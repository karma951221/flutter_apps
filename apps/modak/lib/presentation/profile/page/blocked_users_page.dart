import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/failure_message.dart';
import '../../theme/modak_theme.dart';
import '../cubit/blocked_users_cubit.dart';
import '../cubit/blocked_users_state.dart';

/// 차단한 사람(/me/blocked). 줄마다 "차단 풀기"(확인 다이얼로그).
class BlockedUsersPage extends StatelessWidget {
  const BlockedUsersPage({super.key});

  static const unknownNickname = '알 수 없는 사람';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<BlockedUsersCubit>()..load(),
    child: const _BlockedUsersView(),
  );
}

class _BlockedUsersView extends StatelessWidget {
  const _BlockedUsersView();

  Future<void> _unblock(BuildContext context, BlockedUser user) async {
    final cubit = context.read<BlockedUsersCubit>();
    final name = user.nickname ?? BlockedUsersPage.unknownNickname;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: '차단을 풀까요?',
      content: '$name님의 메시지와 모닥 활동이 다시 보여요.',
      confirmLabel: '차단 풀기',
      isDestructive: false,
    );
    if (!confirmed || !context.mounted) return;
    final failure = await cubit.unblock(user.userId);
    if (!context.mounted) return;
    if (failure != null) {
      showFailureSnackBar(context, failure);
    } else {
      AppSnackBar.success(context, message: '차단을 풀었어요');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('차단한 사람')),
    body: BlocBuilder<BlockedUsersCubit, BlockedUsersState>(
      builder: (context, state) => switch (state) {
        BlockedUsersLoading() => const AppLoading(delayed: true),
        BlockedUsersFailed(:final failure) => AppPlaceholder(
          icon: Icons.cloud_off_outlined,
          message: failureMessage(context, failure),
          actionLabel: '다시 시도',
          onAction: context.read<BlockedUsersCubit>().load,
        ),
        BlockedUsersLoaded(users: []) => const AppPlaceholder(
          icon: Icons.block_outlined,
          message: '차단한 사람이 없어요',
        ),
        BlockedUsersLoaded(:final users, :final busyUserId) => ListView(
          children: [
            for (final user in users)
              AppListTile(
                key: Key('blocked-${user.userId}'),
                leading: AppAvatar(
                  nickname: user.nickname ?? '',
                  imageUrl: user.avatarUrl,
                  radius: ModakSize.avatarList,
                ),
                title: Text(user.nickname ?? BlockedUsersPage.unknownNickname),
                trailing: AppButton.secondary(
                  key: Key('unblock-${user.userId}'),
                  label: '차단 풀기',
                  compact: true,
                  isLoading: busyUserId == user.userId,
                  onPressed: busyUserId == null
                      ? () => _unblock(context, user)
                      : null,
                ),
              ),
          ],
        ),
      },
    ),
  );
}

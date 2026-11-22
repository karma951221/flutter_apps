import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/group/entity/group_member.dart';
import '../../../domain/group/entity/group_role.dart';
import '../../../domain/safety/entity/report_target.dart';
import '../../common/failure_message.dart';
import '../../safety/widget/report_sheet.dart';
import '../../theme/modak_theme.dart';
import '../cubit/group_members_cubit.dart';
import '../cubit/group_members_state.dart';

/// 멤버 목록(/groups/:id/members) — 모닥지기는 내보내기, 누구나 신고 · 차단.
class GroupMembersPage extends StatelessWidget {
  const GroupMembersPage({
    required this.groupId,
    required this.onOpenUser,
    super.key,
  });

  static const ownerLabel = '모닥지기';

  final String groupId;

  /// 사람 프로필로.
  final ValueChanged<String> onOpenUser;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<GroupMembersCubit>()..load(groupId),
    child: _GroupMembersView(groupId: groupId, onOpenUser: onOpenUser),
  );
}

enum _MemberAction { kick, report, block }

class _GroupMembersView extends StatelessWidget {
  const _GroupMembersView({required this.groupId, required this.onOpenUser});

  final String groupId;
  final ValueChanged<String> onOpenUser;

  Future<void> _onAction(
    BuildContext context,
    GroupMember member,
    _MemberAction action,
  ) async {
    final cubit = context.read<GroupMembersCubit>();
    switch (action) {
      case _MemberAction.report:
        await showReportSheet(context, ReportTarget.user(member.userId));
      case _MemberAction.kick:
        final confirmed = await AppConfirmDialog.show(
          context,
          title: '${member.nickname}님을 내보낼까요?',
          content: '내보낸 사람은 이 모닥에 다시 곁에 앉을 수 없어요.',
          confirmLabel: '내보내기',
        );
        if (!confirmed || !context.mounted) return;
        final failure = await cubit.kick(member.userId);
        if (context.mounted) _report(context, failure, '내보냈어요');
      case _MemberAction.block:
        final confirmed = await AppConfirmDialog.show(
          context,
          title: '${member.nickname}님을 차단할까요?',
          content: '서로의 메시지와 모닥 활동이 보이지 않아요. 나 탭에서 풀 수 있어요.',
          confirmLabel: '차단',
        );
        if (!confirmed || !context.mounted) return;
        final failure = await cubit.block(member.userId);
        if (context.mounted) _report(context, failure, '차단했어요');
    }
  }

  void _report(BuildContext context, Failure? failure, String done) {
    if (failure != null) {
      showFailureSnackBar(context, failure);
    } else {
      AppSnackBar.success(context, message: done);
    }
  }

  List<AppOverflowMenuItem<_MemberAction>> _items(
    GroupMembersLoaded state,
    GroupMember member,
  ) => [
    if (state.isOwner)
      const AppOverflowMenuItem(
        value: _MemberAction.kick,
        label: '내보내기',
        icon: Icons.person_remove_outlined,
        isDestructive: true,
      ),
    const AppOverflowMenuItem(
      value: _MemberAction.report,
      label: '신고',
      icon: Icons.flag_outlined,
    ),
    if (!member.blockedByMe)
      const AppOverflowMenuItem(
        value: _MemberAction.block,
        label: '차단',
        icon: Icons.block_outlined,
        isDestructive: true,
      ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('곁에 앉은 사람')),
    body: BlocBuilder<GroupMembersCubit, GroupMembersState>(
      builder: (context, state) => switch (state) {
        GroupMembersLoading() => const AppLoading(delayed: true),
        GroupMembersFailed(:final failure) => AppPlaceholder(
          icon: Icons.cloud_off_outlined,
          message: failureMessage(context, failure),
          actionLabel: '다시 시도',
          onAction: () => context.read<GroupMembersCubit>().load(groupId),
        ),
        GroupMembersLoaded(members: []) => const AppPlaceholder(
          icon: Icons.people_outline,
          message: '곁에 앉은 사람을 볼 수 없어요',
          description: '모닥에 곁에 앉으면 함께하는 사람이 보여요.',
        ),
        GroupMembersLoaded(:final members) => ListView(
          children: [
            for (final member in members) _row(context, state, member),
          ],
        ),
      },
    ),
  );

  Widget _row(
    BuildContext context,
    GroupMembersLoaded state,
    GroupMember member,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isMe = member.userId == state.myUserId;
    final isOwner = member.role == GroupRole.owner;
    final subtitle = [
      if (isOwner) GroupMembersPage.ownerLabel,
      if (isMe) '나',
      if (member.blockedByMe) '차단함',
    ];
    final tile = AppListTile(
      key: Key('member-${member.userId}'),
      leading: AppAvatar(
        nickname: member.nickname,
        imageUrl: member.avatarUrl,
        radius: ModakSize.avatarList,
      ),
      title: Text(member.nickname),
      subtitle: subtitle.isEmpty
          ? null
          : Text(
              subtitle.join(' · '),
              style: isOwner
                  ? theme.textTheme.labelMedium?.copyWith(color: scheme.primary)
                  : null,
            ),
      trailing: isMe
          ? null
          : AppOverflowMenu<_MemberAction>(
              key: Key('member-menu-${member.userId}'),
              enabled: state.busyUserId == null,
              items: _items(state, member),
              onSelected: (action) => _onAction(context, member, action),
            ),
      onTap: () => onOpenUser(member.userId),
    );
    // 차단한 사람은 흐리게(기획서 §7).
    return member.blockedByMe
        ? Opacity(opacity: ModakOpacity.muted, child: tile)
        : tile;
  }
}

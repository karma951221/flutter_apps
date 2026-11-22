import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/safety/entity/report_target.dart';
import '../../common/failure_message.dart';
import '../../common/widget/bottom_action.dart';
import '../../common/widget/group_tile.dart';
import '../../common/widget/refresh_on_signal.dart';
import '../../common/widget/event_tile.dart';
import '../../safety/widget/report_sheet.dart';
import '../../theme/modak_theme.dart';
import '../cubit/group_detail_cubit.dart';
import '../cubit/group_detail_state.dart';

/// 모닥 상세(/groups/:id) — 소개 · 인원 · 모닥지기 · 다가오는 불 · 곁에 앉기/채팅 열기.
/// 로그인 없이 읽을 수 있다(곁에 앉기를 누르면 [onSignIn]).
///
/// - 비멤버: 주 버튼 "곁에 앉기"(정원이면 잠긴 "자리가 다 찼어요")
/// - 멤버: "이야기하러 가기" · 다가오는 불 · 불 지피기 · 더보기(자리 뜨기 · 신고)
/// - 모닥지기: 더보기에 고치기 · 모닥 끄기(자리 뜨기 없음)
/// - 꺼진 모닥: 안내 띠, 읽기만
class GroupDetailPage extends StatelessWidget {
  const GroupDetailPage({
    required this.groupId,
    required this.onOpenChat,
    required this.onEdit,
    required this.onOpenMembers,
    required this.onCreateEvent,
    required this.onOpenEvent,
    required this.onOpenUser,
    required this.onSignIn,
    required this.onLeft,
    this.refreshOn,
    super.key,
  });

  static const joinLabel = '곁에 앉기';
  static const fullLabel = '자리가 다 찼어요';
  static const chatLabel = '이야기하러 가기';
  static const closedMessage = '모닥이 꺼졌어요. 지난 이야기는 볼 수 있지만 새로 쓸 수는 없어요.';

  final String groupId;

  /// 채팅(멤버).
  final VoidCallback onOpenChat;

  /// 모닥 고치기(모닥지기).
  final VoidCallback onEdit;

  /// 멤버 목록.
  final VoidCallback onOpenMembers;

  /// 불 지피기.
  final VoidCallback onCreateEvent;

  /// 불 상세로.
  final ValueChanged<String> onOpenEvent;

  /// 사람 프로필로. 지금 화면에는 사람 줄이 없어 쓰지 않는다(멤버 목록에서 연다).
  final ValueChanged<String> onOpenUser;

  /// 로그인 안 한 사람이 곁에 앉기를 눌렀을 때.
  final VoidCallback onSignIn;

  /// 자리 뜨기 뒤 이 화면을 닫는다.
  final VoidCallback onLeft;

  /// 이 화면이 다시 보일 때 울린다(고치기 · 멤버 · 불 · 로그인을 닫고 돌아옴). 본문을 조용히
  /// 다시 읽는다 — 손님이 로그인하고 돌아오면 곁에 앉기가 바로 된다.
  final Listenable? refreshOn;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<GroupDetailCubit>()..load(groupId),
    child: RefreshOnSignal(
      signal: refreshOn,
      onSignal: (context) {
        final cubit = context.read<GroupDetailCubit>();
        if (cubit.state is GroupDetailLoaded) cubit.refresh();
      },
      child: _GroupDetailView(page: this),
    ),
  );
}

enum _MenuAction { edit, close, leave, report }

class _GroupDetailView extends StatelessWidget {
  const _GroupDetailView({required this.page});

  final GroupDetailPage page;

  Future<void> _join(BuildContext context, GroupDetailLoaded state) async {
    if (state.isGuest) {
      page.onSignIn();
      return;
    }
    final failure = await context.read<GroupDetailCubit>().join();
    if (context.mounted) showActionResult(context, failure, success: '곁에 앉았어요');
  }

  Future<void> _onMenu(
    BuildContext context,
    GroupDetailLoaded state,
    _MenuAction action,
  ) async {
    final cubit = context.read<GroupDetailCubit>();
    switch (action) {
      case _MenuAction.edit:
        page.onEdit();
      case _MenuAction.report:
        await showReportSheet(context, ReportTarget.group(state.group.id));
      case _MenuAction.leave:
        final confirmed = await AppConfirmDialog.show(
          context,
          title: '자리를 뜰까요?',
          content: '모닥 이야기와 다가오는 불 참여에서 빠져요. 다시 곁에 앉을 수 있어요.',
          confirmLabel: '자리 뜨기',
        );
        if (!confirmed || !context.mounted) return;
        final failure = await cubit.leave();
        if (!context.mounted) return;
        if (showActionResult(context, failure, success: '자리를 떴어요')) {
          page.onLeft();
        }
      case _MenuAction.close:
        final confirmed = await AppConfirmDialog.show(
          context,
          title: '모닥을 끌까요?',
          content: '찾기에서 사라지고, 누구도 새로 이야기하거나 불을 지필 수 없어요. 되돌릴 수 없어요.',
          confirmLabel: '모닥 끄기',
        );
        if (!confirmed || !context.mounted) return;
        final failure = await cubit.closeGroup();
        if (context.mounted) {
          showActionResult(context, failure, success: '모닥을 껐어요');
        }
    }
  }

  List<AppOverflowMenuItem<_MenuAction>> _menuItems(GroupDetailLoaded state) {
    final group = state.group;
    if (state.isGuest) return const [];
    if (group.isOwner) {
      if (group.isClosed) return const [];
      return const [
        AppOverflowMenuItem(
          key: Key('group-menu-edit'),
          value: _MenuAction.edit,
          label: '고치기',
          icon: Icons.edit_outlined,
        ),
        AppOverflowMenuItem(
          key: Key('group-menu-close'),
          value: _MenuAction.close,
          label: '모닥 끄기',
          icon: Icons.local_fire_department_outlined,
          isDestructive: true,
        ),
      ];
    }
    return [
      if (group.isMember)
        const AppOverflowMenuItem(
          key: Key('group-menu-leave'),
          value: _MenuAction.leave,
          label: '자리 뜨기',
          icon: Icons.logout,
          isDestructive: true,
        ),
      const AppOverflowMenuItem(
        key: Key('group-menu-report'),
        value: _MenuAction.report,
        label: '신고',
        icon: Icons.flag_outlined,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GroupDetailCubit, GroupDetailState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(switch (state) {
              GroupDetailLoaded(:final group) => group.name,
              _ => '모닥',
            }),
            actions: [
              if (state case final GroupDetailLoaded loaded)
                AppOverflowMenu<_MenuAction>(
                  key: const Key('group-menu'),
                  enabled: loaded.busy == null,
                  items: _menuItems(loaded),
                  onSelected: (action) => _onMenu(context, loaded, action),
                ),
            ],
          ),
          body: SafeArea(
            child: switch (state) {
              GroupDetailLoading() => const AppLoading(delayed: true),
              GroupDetailFailed(:final failure) => Center(
                child: AppPlaceholder(
                  icon: Icons.cloud_off_outlined,
                  message: failureMessage(context, failure),
                  actionLabel: '다시 시도',
                  onAction: () =>
                      context.read<GroupDetailCubit>().load(page.groupId),
                ),
              ),
              GroupDetailLoaded() => Column(
                children: [
                  Expanded(child: _body(context, state)),
                  ?_primaryAction(context, state),
                ],
              ),
            },
          ),
        ),
      );

  Widget _body(BuildContext context, GroupDetailLoaded state) {
    final group = state.group;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final description = group.description;
    final owner = group.ownerNickname;
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (group.isClosed)
            const AppBanner(
              key: Key('group-closed-banner'),
              tone: AppBannerTone.warning,
              message: GroupDetailPage.closedMessage,
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                GroupThumb(group: group, size: ModakSize.avatarProfile * 2),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(group.name, style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${group.interestLabel} · ${group.region}',
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (description != null)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.md,
              ),
              child: Text(description, style: theme.textTheme.bodyLarge),
            ),
          AppListTile(
            key: const Key('group-owner'),
            leading: const Icon(Icons.local_fire_department_outlined),
            title: const Text('모닥지기'),
            trailing: Text(owner ?? '자리를 비웠어요', style: muted),
          ),
          AppListTile(
            key: const Key('group-members'),
            leading: const Icon(Icons.people_outline),
            title: const Text('곁에 앉은 사람'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${group.memberCount}/${group.memberLimit}명',
                  style: muted,
                ),
                if (group.isMember) const Icon(Icons.chevron_right),
              ],
            ),
            // 멤버 목록은 멤버만 읽을 수 있다.
            onTap: group.isMember ? page.onOpenMembers : null,
          ),
          if (group.isMember) ...[
            AppSectionHeader(
              '다가오는 불',
              trailing: group.isClosed
                  ? null
                  : AppButton.text(
                      key: const Key('group-create-event'),
                      label: '불 지피기',
                      compact: true,
                      onPressed: page.onCreateEvent,
                    ),
            ),
            if (state.events.isEmpty)
              const AppFootnote('아직 지핀 불이 없어요')
            else
              for (final event in state.events)
                EventTile(
                  key: Key('group-event-${event.id}'),
                  event: event,
                  onTap: () => page.onOpenEvent(event.id),
                ),
          ],
        ],
      ),
    );
  }

  /// 아래 주 버튼. 꺼진 모닥을 멤버가 아닌 사람이 보는 일은 없지만, 그때는 버튼이 없다.
  Widget? _primaryAction(BuildContext context, GroupDetailLoaded state) {
    final group = state.group;
    if (group.isMember) {
      return BottomAction(
        child: AppButton.primary(
          key: const Key('group-open-chat'),
          label: GroupDetailPage.chatLabel,
          onPressed: page.onOpenChat,
        ),
      );
    }
    if (group.isClosed) return null;
    return BottomAction(
      child: AppButton.primary(
        key: const Key('group-join'),
        label: group.isFull
            ? GroupDetailPage.fullLabel
            : GroupDetailPage.joinLabel,
        isLoading: state.busy == GroupDetailAction.join,
        onPressed: group.isFull || state.busy != null
            ? null
            : () => _join(context, state),
      ),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final failure = await context.read<GroupDetailCubit>().refresh();
    if (failure != null && context.mounted) {
      showFailureSnackBar(context, failure);
    }
  }
}

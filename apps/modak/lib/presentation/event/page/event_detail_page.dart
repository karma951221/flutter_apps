import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/safety/entity/report_target.dart';
import '../../common/date_label.dart';
import '../../common/failure_message.dart';
import '../../common/widget/bottom_action.dart';
import '../../safety/widget/report_sheet.dart';
import '../../theme/modak_theme.dart';
import '../cubit/event_detail_cubit.dart';
import '../cubit/event_detail_state.dart';

/// 불 상세(/events/:id) — 때 · 곳 · 연 사람 · 정원 · 참여자, 참여/취소 주 버튼(시작했으면 없음),
/// 연 사람 · 모닥지기는 불 끄기, 누구나 신고. 꺼진 불은 "불이 꺼졌어요" 띠.
class EventDetailPage extends StatelessWidget {
  const EventDetailPage({
    required this.eventId,
    required this.onOpenUser,
    required this.onCancelled,
    super.key,
  });

  final String eventId;

  /// 사람 프로필로.
  final ValueChanged<String> onOpenUser;

  /// 불 끄기 뒤 이 화면을 닫는다.
  final VoidCallback onCancelled;

  static const canceledMessage = '불이 꺼졌어요';
  static const startedMessage = '이미 시작한 불이에요';
  static const unknownNickname = '알 수 없는 사람';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<EventDetailCubit>(param1: eventId)..load(),
    child: _EventDetailView(onOpenUser: onOpenUser, onCancelled: onCancelled),
  );
}

enum _Menu { report, cancel }

class _EventDetailView extends StatelessWidget {
  const _EventDetailView({required this.onOpenUser, required this.onCancelled});

  final ValueChanged<String> onOpenUser;
  final VoidCallback onCancelled;

  Future<void> _run(
    BuildContext context,
    Future<Failure?> Function() action, {
    String? success,
  }) async {
    final failure = await action();
    if (!context.mounted) return;
    if (failure != null) {
      showFailureSnackBar(context, failure);
    } else if (success != null) {
      AppSnackBar.success(context, message: success);
    }
  }

  Future<void> _onMenu(BuildContext context, _Menu menu, String eventId) async {
    switch (menu) {
      case _Menu.report:
        await showReportSheet(context, ReportTarget.event(eventId));
      case _Menu.cancel:
        final cubit = context.read<EventDetailCubit>();
        final confirmed = await AppConfirmDialog.show(
          context,
          title: '불을 끌까요?',
          content: '참여한 사람들에게 꺼진 불로 보이고, 다시 켤 수 없어요.',
          confirmLabel: '불 끄기',
        );
        if (!confirmed || !context.mounted) return;
        final failure = await cubit.cancel();
        if (!context.mounted) return;
        if (failure != null) {
          showFailureSnackBar(context, failure);
        } else {
          AppSnackBar.success(context, message: '불을 껐어요');
          onCancelled();
        }
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<EventDetailCubit, EventDetailState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text('불'),
            actions: [
              if (state case EventDetailLoaded(:final event, :final canCancel))
                AppOverflowMenu<_Menu>(
                  key: const Key('event-menu'),
                  enabled: !state.busy,
                  items: [
                    const AppOverflowMenuItem(
                      key: Key('event-menu-report'),
                      value: _Menu.report,
                      label: '신고하기',
                      icon: Icons.flag_outlined,
                    ),
                    if (canCancel)
                      const AppOverflowMenuItem(
                        key: Key('event-menu-cancel'),
                        value: _Menu.cancel,
                        label: '불 끄기',
                        icon: Icons.local_fire_department_outlined,
                        isDestructive: true,
                      ),
                  ],
                  onSelected: (menu) => _onMenu(context, menu, event.id),
                ),
            ],
          ),
          body: SafeArea(
            child: switch (state) {
              EventDetailLoading() => const AppLoading(delayed: true),
              EventDetailFailed(:final failure) => AppPlaceholder(
                icon: Icons.cloud_off_outlined,
                message: failureMessage(context, failure),
                actionLabel: '다시 시도',
                onAction: context.read<EventDetailCubit>().load,
              ),
              EventDetailLoaded() => _body(context, state),
            },
          ),
        ),
      );

  Widget _body(BuildContext context, EventDetailLoaded state) {
    final theme = Theme.of(context);
    final event = state.event;
    final hostId = event.hostId;
    final cubit = context.read<EventDetailCubit>();
    final count = event.capacity == null
        ? '${event.attendeeCount}명 · 정원 없음'
        : '${event.attendeeCount}/${event.capacity}명';
    final description = event.description;

    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              if (event.isCanceled)
                const AppBanner(
                  key: Key('event-canceled-banner'),
                  tone: AppBannerTone.warning,
                  icon: Icons.local_fire_department_outlined,
                  message: EventDetailPage.canceledMessage,
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Text(event.title, style: theme.textTheme.headlineSmall),
              ),
              if (description != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(description, style: theme.textTheme.bodyMedium),
                ),
              AppListTile(
                leading: const Icon(Icons.schedule_outlined),
                title: Text(DateLabel.dateTime(event.startsAt)),
                subtitle: state.hasStarted
                    ? const Text(EventDetailPage.startedMessage)
                    : null,
              ),
              AppListTile(
                leading: const Icon(Icons.place_outlined),
                title: Text(event.place),
              ),
              AppListTile(
                key: const Key('event-host'),
                leading: const Icon(Icons.person_outline),
                title: Text(
                  event.hostNickname ?? EventDetailPage.unknownNickname,
                ),
                subtitle: const Text('불을 지핀 사람'),
                onTap: hostId == null ? null : () => onOpenUser(hostId),
              ),
              AppListTile(
                leading: const Icon(Icons.groups_outlined),
                title: Text(count),
              ),
              AppSectionHeader('참여자 ${state.attendees.length}'),
              if (state.attendees.isEmpty)
                const AppFootnote('아직 참여한 사람이 없어요')
              else
                for (final attendee in state.attendees)
                  AppListTile(
                    key: Key('attendee-${attendee.userId}'),
                    leading: AppAvatar(
                      nickname: attendee.nickname,
                      imageUrl: attendee.avatarUrl,
                      radius: ModakSize.avatarList,
                    ),
                    title: Text(
                      attendee.nickname.isEmpty
                          ? EventDetailPage.unknownNickname
                          : attendee.nickname,
                    ),
                    trailing: attendee.userId == hostId
                        ? Text(
                            '지핀 사람',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          )
                        : null,
                    onTap: () => onOpenUser(attendee.userId),
                  ),
            ],
          ),
        ),
        switch (state.primaryAction) {
          EventPrimaryAction.none => const SizedBox.shrink(),
          EventPrimaryAction.attend => BottomAction(
            child: AppButton.primary(
              key: const Key('event-attend'),
              label: '참여하기',
              isLoading: state.busy,
              onPressed: state.busy
                  ? null
                  : () => _run(context, cubit.attend, success: '참여했어요'),
            ),
          ),
          EventPrimaryAction.leave => BottomAction(
            child: AppButton.secondary(
              key: const Key('event-leave'),
              label: '참여 취소',
              isLoading: state.busy,
              onPressed: state.busy ? null : () => _run(context, cubit.leave),
            ),
          ),
          EventPrimaryAction.full => const BottomAction(
            child: AppButton.primary(
              key: Key('event-full'),
              label: '자리가 다 찼어요',
              onPressed: null,
            ),
          ),
        },
      ],
    );
  }
}

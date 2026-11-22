import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/failure_message.dart';
import '../../common/widget/group_tile.dart';
import '../../common/widget/refresh_on_signal.dart';
import '../../common/widget/event_tile.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

/// 내 모닥 탭(/home) — 다가오는 내 불 + 내가 앉은 모닥. 당겨서 새로 고친다.
class HomePage extends StatelessWidget {
  const HomePage({
    required this.onOpenGroup,
    required this.onOpenEvent,
    required this.onOpenExplore,
    required this.onCreateGroup,
    this.refreshOn,
    this.reloadOn,
    super.key,
  });

  static const emptyMessage = '아직 곁에 앉은 모닥이 없어요';

  /// 모닥 상세로.
  final ValueChanged<String> onOpenGroup;

  /// 불 상세로.
  final ValueChanged<String> onOpenEvent;

  /// 빈 상태 "찾기".
  final VoidCallback onOpenExplore;

  /// 빈 상태 "만들기".
  final VoidCallback onCreateGroup;

  /// 이 탭이 다시 보일 때 울린다(탭을 다시 고름 · 위 화면을 닫고 돌아옴). 곁에 앉기 · 만들기 ·
  /// 자리 뜨기처럼 다른 화면에서 바뀐 내 모닥을 조용히 다시 읽는다.
  final Listenable? refreshOn;

  /// 로그인한 사람이 바뀔 때 울린다. 살아 있는 탭에 지난 사람의 목록이 남지 않게 처음부터 읽는다.
  final Listenable? reloadOn;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<HomeCubit>()..load(),
    child: RefreshOnSignal(
      signal: reloadOn,
      onSignal: (context) => context.read<HomeCubit>().load(),
      child: RefreshOnSignal(
        signal: refreshOn,
        onSignal: (context) {
          final cubit = context.read<HomeCubit>();
          if (cubit.state is! HomeLoading) cubit.refresh();
        },
        child: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: const Text('내 모닥'),
              actions: [
                IconButton(
                  key: const Key('home-create-group'),
                  tooltip: '모닥 만들기',
                  icon: const Icon(Icons.add),
                  onPressed: onCreateGroup,
                ),
              ],
            ),
            body: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) => switch (state) {
                HomeLoading() => const AppLoading(delayed: true),
                HomeFailed(:final failure) => Center(
                  child: AppPlaceholder(
                    icon: Icons.cloud_off_outlined,
                    message: failureMessage(context, failure),
                    actionLabel: '다시 시도',
                    onAction: context.read<HomeCubit>().load,
                  ),
                ),
                HomeLoaded(groups: []) => _Empty(
                  onOpenExplore: onOpenExplore,
                  onCreateGroup: onCreateGroup,
                ),
                HomeLoaded(:final groups, :final events) => RefreshIndicator(
                  onRefresh: () => _refresh(context),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      if (events.isNotEmpty) ...[
                        const AppSectionHeader('다가오는 불'),
                        for (final item in events)
                          EventTile(
                            key: Key('home-event-${item.event.id}'),
                            event: item.event,
                            groupName: item.groupName,
                            onTap: () => onOpenEvent(item.event.id),
                          ),
                      ],
                      if (events.isNotEmpty) const AppSectionHeader('내 모닥'),
                      for (final group in groups)
                        GroupTile(
                          key: Key('home-group-${group.id}'),
                          group: group,
                          onTap: () => onOpenGroup(group.id),
                        ),
                    ],
                  ),
                ),
              },
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _refresh(BuildContext context) async {
    final failure = await context.read<HomeCubit>().refresh();
    if (failure != null && context.mounted) {
      showFailureSnackBar(context, failure);
    }
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onOpenExplore, required this.onCreateGroup});

  final VoidCallback onOpenExplore;
  final VoidCallback onCreateGroup;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: context.read<HomeCubit>().refresh,
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppPlaceholder(
                icon: Icons.local_fire_department_outlined,
                message: HomePage.emptyMessage,
                description: '관심사가 같은 동네 사람들의 모닥을 찾아보거나, 직접 불을 붙여 보세요.',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton.primary(
                      key: const Key('home-empty-explore'),
                      label: '모닥 찾기',
                      onPressed: onOpenExplore,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton.secondary(
                      key: const Key('home-empty-create'),
                      label: '모닥 만들기',
                      onPressed: onCreateGroup,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

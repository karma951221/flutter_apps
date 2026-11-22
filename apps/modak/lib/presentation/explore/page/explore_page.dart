import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/failure_message.dart';
import '../../common/widget/group_tile.dart';
import '../../common/widget/interest_chips.dart';
import '../../common/widget/refresh_on_signal.dart';
import '../cubit/explore_cubit.dart';
import '../cubit/explore_state.dart';

/// 찾기 탭(/explore) — 관심사(하나) · 이름 · 동네로 모닥 찾기. 로그인 없이 연다.
/// 이름 · 동네는 키보드의 검색을 누르면 찾는다. 20개씩 끝까지 내리면 더 읽는다.
class ExplorePage extends StatelessWidget {
  const ExplorePage({
    required this.onOpenGroup,
    required this.onCreateGroup,
    this.refreshOn,
    super.key,
  });

  static const emptyMessage = '조건에 맞는 모닥이 없어요';

  /// 모닥 상세로.
  final ValueChanged<String> onOpenGroup;

  /// 모닥 만들기(로그인 안 했으면 게이트가 로그인으로 돌린다).
  final VoidCallback onCreateGroup;

  /// 이 화면이 다시 보일 때 울린다(모닥 상세에서 돌아옴 · 탭 다시 고름). 목록을 둔 채 다시 읽는다.
  final Listenable? refreshOn;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ExploreCubit>()..start(),
    child: RefreshOnSignal(
      signal: refreshOn,
      onSignal: (context) => context.read<ExploreCubit>().refresh(),
      child: _ExploreView(
        onOpenGroup: onOpenGroup,
        onCreateGroup: onCreateGroup,
      ),
    ),
  );
}

class _ExploreView extends StatefulWidget {
  const _ExploreView({required this.onOpenGroup, required this.onCreateGroup});

  final ValueChanged<String> onOpenGroup;
  final VoidCallback onCreateGroup;

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  final _keyword = TextEditingController();
  final _region = TextEditingController();

  @override
  void dispose() {
    _keyword.dispose();
    _region.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ExploreCubit>().submitText(
      keyword: _keyword.text,
      region: _region.text,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('찾기'),
      actions: [
        IconButton(
          key: const Key('explore-create-group'),
          tooltip: '모닥 만들기',
          icon: const Icon(Icons.add),
          onPressed: widget.onCreateGroup,
        ),
      ],
    ),
    body: BlocBuilder<ExploreCubit, ExploreState>(
      builder: (context, state) {
        final cubit = context.read<ExploreCubit>();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      key: const Key('explore-keyword'),
                      controller: _keyword,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        hintText: '모닥 이름',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      key: const Key('explore-region'),
                      controller: _region,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        hintText: '동네',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (state.interests.isNotEmpty)
              InterestChips(
                interests: state.interests,
                selected: {?state.query.interestSlug},
                horizontal: true,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                onToggle: cubit.selectInterest,
              ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(child: _results(context, state)),
          ],
        );
      },
    ),
  );

  Widget _results(BuildContext context, ExploreState state) {
    final cubit = context.read<ExploreCubit>();
    switch (state.status) {
      case ExploreStatus.loading:
        return const AppLoading(delayed: true);
      case ExploreStatus.failed:
        return AppPlaceholder(
          icon: Icons.cloud_off_outlined,
          message: failureMessage(
            context,
            state.failure ?? const Failure.unknown(),
          ),
          actionLabel: '다시 시도',
          onAction: cubit.retry,
        );
      case ExploreStatus.loaded when state.groups.isEmpty:
        return AppPlaceholder(
          icon: Icons.search_off_outlined,
          message: ExplorePage.emptyMessage,
          description: '조건을 바꾸거나, 찾는 모닥을 직접 만들어 보세요.',
          actionLabel: '모닥 만들기',
          actionKey: const Key('explore-empty-create'),
          onAction: widget.onCreateGroup,
        );
      case ExploreStatus.loaded:
        break;
    }
    return RefreshIndicator(
      onRefresh: cubit.retry,
      child: AppLoadMoreListener(
        onLoadMore: cubit.loadMore,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            for (final group in state.groups)
              GroupTile(
                key: Key('explore-group-${group.id}'),
                group: group,
                onTap: () => widget.onOpenGroup(group.id),
              ),
            if (state.loadMoreFailure != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: AppButton.text(
                    key: const Key('explore-load-more-retry'),
                    label: '더 불러오기',
                    onPressed: cubit.retryLoadMore,
                  ),
                ),
              )
            else
              AppListFooter(
                isLoadingMore: state.isLoadingMore,
                canLoadMore: state.nextCursor != null,
              ),
          ],
        ),
      ),
    );
  }
}

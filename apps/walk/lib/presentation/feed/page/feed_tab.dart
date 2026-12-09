import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/feed/feed_failure.dart';
import '../../../domain/feed/feed_post.dart';
import '../../../domain/feed/feed_repository.dart';
import '../cubit/feed_cubit.dart';
import '../cubit/feed_message.dart';
import '../cubit/feed_state.dart';
import '../widget/feed_card.dart';
import '../widget/feed_image.dart';
import '../widget/open_original.dart';
import 'bookmarks_page.dart';

enum _MenuAction { bookmarks }

/// 하단 '피드' 탭. 웃긴 글을 한 장씩 세로로 넘긴다.
///
/// 셸이 탭을 살려 두므로(IndexedStack) [active] 로 보임을 받는다 — 처음 보일 때 읽고, 숨은 동안은
/// 본 글 타이머를 멈춘다([FeedCubit.setVisible]).
class FeedTab extends StatefulWidget {
  const FeedTab({
    required this.active,
    this.openLink = openFeedLinkExternally,
    this.imageBuilder = buildFeedImage,
    super.key,
  });

  /// 이 탭이 보이고 위에 다른 화면이 얹혀 있지 않다.
  final bool active;
  final FeedLinkOpener openLink;
  final FeedImageBuilder imageBuilder;

  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  late final FeedCubit _cubit = FeedCubit(getIt<FeedRepository>());
  StreamSubscription<FeedMessage>? _messages;

  /// 다시 읽으면 PageView 가 새로 붙으며 첫 장부터 본다(`keepPage: false`).
  final _pages = PageController(keepPage: false);

  /// 카드 안 스크롤이 끝에 닿은 뒤 더 끈 거리. 넘으면 다음 · 이전 장으로 넘긴다.
  double _overscroll = 0;
  bool _turned = false;
  static const _turnDistance = AppSpacing.xl * 2;

  @override
  void initState() {
    super.initState();
    _messages = _cubit.messages.listen(_onMessage);
    _cubit.setVisible(widget.active);
  }

  @override
  void didUpdateWidget(FeedTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) _cubit.setVisible(widget.active);
  }

  @override
  void dispose() {
    unawaited(_messages?.cancel());
    _pages.dispose();
    unawaited(_cubit.close());
    super.dispose();
  }

  void _onMessage(FeedMessage message) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    AppSnackBar.error(
      context,
      message: switch (message) {
        FeedMessage.likeFailed => l10n.walkFunFeedLikeFailed,
        FeedMessage.bookmarkFailed => l10n.walkFunFeedBookmarkFailed,
      },
    );
  }

  Future<void> _openBookmarks() =>
      BookmarksPage.open(context, openLink: widget.openLink);

  /// 카드 안 스크롤이 위 · 아래 끝에서 더 끌리면 장을 넘긴다 — 긴 카드도 끝까지 읽고 넘길 수 있다.
  bool _onCardScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    switch (n) {
      case ScrollStartNotification():
        _overscroll = 0;
        _turned = false;
      case OverscrollNotification(:final overscroll, :final dragDetails)
          when dragDetails != null && !_turned:
        _overscroll += overscroll;
        if (_overscroll.abs() >= _turnDistance) {
          _turned = true;
          final duration = AppMotion.enabled(context)
              ? AppMotion.medium
              : Duration.zero;
          if (_overscroll > 0) {
            unawaited(
              _pages.nextPage(duration: duration, curve: AppMotion.standard),
            );
          } else {
            unawaited(
              _pages.previousPage(
                duration: duration,
                curve: AppMotion.standard,
              ),
            );
          }
        }
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.walkShellTabFeed),
          actions: [
            AppOverflowMenu<_MenuAction>(
              items: [
                AppOverflowMenuItem(
                  key: const Key('feed-menu-bookmarks'),
                  value: _MenuAction.bookmarks,
                  label: l10n.walkFunFeedBookmarks,
                  icon: Icons.bookmarks_outlined,
                ),
              ],
              onSelected: (action) => switch (action) {
                _MenuAction.bookmarks => unawaited(_openBookmarks()),
              },
            ),
          ],
        ),
        // 새로 읽으면(다시 시도 · 끝 카드의 다시 불러오기) 첫 장부터. 읽기가 한 프레임 안에 끝나면
        // PageView 가 내려가지 않아 위치가 남으므로 직접 되돌린다.
        body: BlocListener<FeedCubit, FeedState>(
          listenWhen: (previous, current) =>
              previous.loading && !current.loading,
          listener: (context, state) {
            if (_pages.hasClients) _pages.jumpToPage(0);
          },
          child: BlocBuilder<FeedCubit, FeedState>(
            builder: (context, state) => switch (state) {
              // 숨은 탭에서는 돌지 않게 — IndexedStack 은 가린 탭의 애니메이션도 돌린다.
              FeedState(loading: true) =>
                widget.active ? const AppLoading() : const SizedBox.shrink(),
              FeedState(failure: FeedNotConfigured()) => _notice(
                AppPlaceholder(
                  icon: Icons.settings_outlined,
                  message: l10n.walkFunFeedNotConfigured,
                  description: l10n.walkFunFeedNotConfiguredHint,
                ),
              ),
              FeedState(failure: FeedUnreachable()) => _notice(
                AppPlaceholder(
                  icon: Icons.cloud_off_outlined,
                  message: l10n.walkFunFeedUnreachable,
                  description: l10n.walkFunFeedUnreachableHint,
                  actionLabel: l10n.commonRetry,
                  actionKey: const Key('feed-retry'),
                  onAction: _retry,
                ),
              ),
              FeedState(failure: FeedServerError(:final status)) => _notice(
                AppPlaceholder(
                  icon: Icons.error_outline,
                  message: l10n.walkFunFeedServerError(status),
                  actionLabel: l10n.commonRetry,
                  actionKey: const Key('feed-retry'),
                  onAction: _retry,
                ),
              ),
              FeedState(queue: []) => _notice(
                AppPlaceholder(
                  icon: Icons.sentiment_satisfied_outlined,
                  message: l10n.walkFunFeedEmpty,
                  description: l10n.walkFunFeedEmptyHint,
                  actionLabel: l10n.commonRetry,
                  actionKey: const Key('feed-retry'),
                  onAction: _retry,
                ),
              ),
              _ => _pager(state),
            },
          ),
        ),
      ),
    );
  }

  void _retry() => unawaited(_cubit.load());

  Widget _notice(Widget child) =>
      Center(child: SingleChildScrollView(child: child));

  Widget _pager(FeedState state) => NotificationListener<ScrollNotification>(
    onNotification: (n) => n.depth > 0 && _onCardScroll(n),
    child: PageView.builder(
      controller: _pages,
      scrollDirection: Axis.vertical,
      // 마지막 글 다음에 끝 카드 한 장. 그 사이 이어 붙인 글이 오면 그 자리를 글이 차지한다.
      itemCount: state.queue.length + 1,
      onPageChanged: _cubit.onPageChanged,
      itemBuilder: (context, index) {
        if (index == state.queue.length) return _endCard();
        final post = state.queue[index];
        final reaction = state.reactions[post.key];
        final liked = reaction?.liked ?? false;
        return FeedCard(
          key: ValueKey(post.key),
          post: post,
          liked: liked,
          bookmarked: reaction?.bookmarked ?? false,
          imageBuilder: widget.imageBuilder,
          onLike: () => unawaited(_cubit.toggleLike(post)),
          onDoubleTap: () => _likeOnce(post),
          onBookmark: () => unawaited(_cubit.toggleBookmark(post)),
          onOpenOriginal: () =>
              unawaited(openOriginal(context, post.url, widget.openLink)),
        );
      },
    ),
  );

  /// 새 글을 다 봤다는 끝 카드. 다시 불러오면 처음부터 새로 고른다.
  Widget _endCard() {
    final l10n = AppLocalizations.of(context);
    return _notice(
      AppPlaceholder(
        key: const Key('feed-end'),
        icon: Icons.done_all,
        message: l10n.walkFunFeedEnd,
        description: l10n.walkFunFeedEndHint,
        actionLabel: l10n.walkFunFeedReload,
        actionKey: const Key('feed-reload'),
        onAction: _retry,
      ),
    );
  }

  /// 두 번 톡은 켜기만 한다 — 이미 좋아요면 그대로.
  void _likeOnce(FeedPost post) {
    final liked = _cubit.state.reactions[post.key]?.liked ?? false;
    if (!liked) unawaited(_cubit.toggleLike(post));
  }
}

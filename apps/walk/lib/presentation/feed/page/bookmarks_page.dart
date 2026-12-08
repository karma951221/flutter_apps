import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/feed/feed_post.dart';
import '../../../domain/feed/feed_repository.dart';
import '../../common/row_actions_sheet.dart';
import '../cubit/bookmarks_cubit.dart';
import '../cubit/bookmarks_state.dart';
import '../cubit/feed_message.dart';
import '../widget/open_original.dart';

enum _RowAction { remove }

/// 북마크한 글 목록. 행을 누르면 원문, 길게 누르면 북마크 해제.
class BookmarksPage extends StatelessWidget {
  const BookmarksPage({this.openLink = openFeedLinkExternally, super.key});

  final FeedLinkOpener openLink;

  static Future<void> open(
    BuildContext context, {
    FeedLinkOpener openLink = openFeedLinkExternally,
  }) => Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => BookmarksPage(openLink: openLink)),
  );

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = BookmarksCubit(getIt<FeedRepository>());
      unawaited(cubit.load());
      return cubit;
    },
    child: _BookmarksView(openLink: openLink),
  );
}

class _BookmarksView extends StatefulWidget {
  const _BookmarksView({required this.openLink});

  final FeedLinkOpener openLink;

  @override
  State<_BookmarksView> createState() => _BookmarksViewState();
}

class _BookmarksViewState extends State<_BookmarksView> {
  StreamSubscription<FeedMessage>? _messages;

  BookmarksCubit get _cubit => context.read<BookmarksCubit>();

  @override
  void initState() {
    super.initState();
    _messages = _cubit.messages.listen((_) {
      if (!mounted) return;
      AppSnackBar.error(
        context,
        message: AppLocalizations.of(context).walkFunFeedBookmarkFailed,
      );
    });
  }

  @override
  void dispose() {
    unawaited(_messages?.cancel());
    super.dispose();
  }

  Future<void> _showActions(FeedPost post) async {
    final l10n = AppLocalizations.of(context);
    final action = await showRowActions(
      context,
      title: post.title,
      actions: [
        RowAction(
          key: const Key('bookmark-remove'),
          value: _RowAction.remove,
          label: l10n.walkFunFeedBookmarkRemove,
          icon: Icons.bookmark_remove_outlined,
          isDestructive: true,
        ),
      ],
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _RowAction.remove:
        await _cubit.remove(post);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.walkFunFeedBookmarks)),
      body: BlocBuilder<BookmarksCubit, BookmarksState>(
        builder: (context, state) => switch (state) {
          BookmarksState(loading: true) => const AppLoading(delayed: true),
          BookmarksState(failure: _?) => _notice(
            AppPlaceholder(
              icon: Icons.error_outline,
              message: l10n.walkFunFeedBookmarksLoadFailed,
              actionLabel: l10n.commonRetry,
              onAction: () => unawaited(_cubit.load()),
            ),
          ),
          BookmarksState(items: []) => _notice(
            AppPlaceholder(
              icon: Icons.bookmark_border,
              message: l10n.walkFunFeedBookmarksEmpty,
            ),
          ),
          BookmarksState(:final items) => ListView(
            children: [
              for (final post in items)
                AppListTile(
                  key: ValueKey(post.key),
                  title: Text(
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    [
                      if (post.board.isNotEmpty) post.board,
                      if (post.types.isNotEmpty) post.types.first,
                    ].join(' · '),
                  ),
                  onTap: () => unawaited(
                    openOriginal(context, post.url, widget.openLink),
                  ),
                  onLongPress: () => unawaited(_showActions(post)),
                ),
              AppFootnote(l10n.walkFunFeedBookmarksFootnote),
            ],
          ),
        },
      ),
    );
  }

  Widget _notice(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

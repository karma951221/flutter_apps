import 'package:injectable/injectable.dart';

import '../../ai_action/ai_action.dart';
import '../../chat/chat_model.dart';
import '../feed_post.dart';
import '../feed_repository.dart';

/// 피드 AI 모드 도구 — 북마크 · 좋아요한 글 읽기, 북마크 켜고 끄기(스펙 2026-12-18 §4).
@lazySingleton
class FeedActions extends AiActionGroup {
  FeedActions(this._feed);

  final FeedRepository _feed;

  @override
  String get rule =>
      '피드: 북마크 · 좋아요한 글을 물으면 feed_list, 북마크하거나 빼라고 하면 feed_list 로 post_id 를 '
      '찾고 feed_bookmark.';

  @override
  late final List<AiAction> actions = [_FeedList(this), _FeedBookmark(this)];

  static const listName = 'feed_list';
  static const bookmarkName = 'feed_bookmark';

  static const maxItems = 40;

  static Map<String, Object?> _echo(FeedPost p) => {
    'post_id': p.key,
    'title': p.title,
    'board': p.board,
    if (p.postedAt != null)
      'posted_at': p.postedAt!.toIso8601String().substring(0, 10),
  };

  /// 지금 피드 · 북마크 · 좋아요에서 [key] 인 글.
  Future<FeedPost?> _find(String key) async {
    for (final source in [
      () async => (await _feed.load()).posts,
      _feed.bookmarks,
      _feed.likedPosts,
    ]) {
      for (final p in await source()) {
        if (p.key == key) return p;
      }
    }
    return null;
  }
}

class _FeedList extends AiAction {
  const _FeedList(this._g);

  final FeedActions _g;

  @override
  String get name => FeedActions.listName;

  @override
  bool get readOnly => true;

  @override
  ToolSpec get spec => const ToolSpec(
    name: FeedActions.listName,
    description:
        '피드 글을 읽는다 — which: bookmarked(북마크) · liked(좋아요) · latest(지금 피드 위쪽). 결과의 post_id '
        '로 북마크를 바꾼다.',
    parameters: {
      'type': 'object',
      'properties': {
        'which': {
          'type': 'string',
          'enum': ['bookmarked', 'liked', 'latest'],
        },
      },
      'required': ['which'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final List<FeedPost> posts;
    switch (input['which']) {
      case 'bookmarked':
        posts = await _g._feed.bookmarks();
      case 'liked':
        posts = await _g._feed.likedPosts();
      case 'latest':
        posts = (await _g._feed.load(limit: FeedActions.maxItems)).posts;
      default:
        return const AiActionOutcome.rejected('invalid_which');
    }
    return AiActionOutcome.done({
      'posts': [
        for (final p in posts.take(FeedActions.maxItems)) FeedActions._echo(p),
      ],
      if (posts.length > FeedActions.maxItems) 'truncated': true,
    });
  }
}

class _FeedBookmark extends AiAction {
  const _FeedBookmark(this._g);

  final FeedActions _g;

  @override
  String get name => FeedActions.bookmarkName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: FeedActions.bookmarkName,
    description: '피드 글 하나의 북마크를 켜거나 끈다. 바로 저장한다.',
    parameters: {
      'type': 'object',
      'properties': {
        'post_id': {'type': 'string', 'description': 'feed_list 가 준 post_id'},
        'bookmarked': {'type': 'boolean', 'description': '북마크(참) · 빼기(거짓)'},
      },
      'required': ['post_id', 'bookmarked'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final key = input['post_id'];
    final on = input['bookmarked'];
    if (key is! String || on is! bool) {
      return const AiActionOutcome.rejected('invalid_value');
    }
    final post = await _g._find(key);
    if (post == null) return const AiActionOutcome.rejected('not_found');
    await _g._feed.setBookmarked(post, on);
    return AiActionOutcome.done(
      {...FeedActions._echo(post), 'bookmarked': on},
      receipt: AiActionReceipt(
        area: AiActionArea.feed,
        verb: on ? AiActionVerb.turnedOn : AiActionVerb.turnedOff,
        title: post.title,
        undo: () async {
          await _g._feed.setBookmarked(post, !on);
          return true;
        },
      ),
    );
  }
}

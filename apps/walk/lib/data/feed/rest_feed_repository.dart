import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import '../../domain/feed/feed_failure.dart';
import '../../domain/feed/feed_post.dart';
import '../../domain/feed/feed_reaction.dart';
import '../../domain/feed/feed_repository.dart';
import 'feed_config.dart';

/// Supabase PostgREST 를 `http` 로 직접 부르는 피드 저장소(`supabase_flutter` 없이).
@LazySingleton(as: FeedRepository)
class RestFeedRepository implements FeedRepository {
  RestFeedRepository(this._client, this._config);

  final http.Client _client;
  final FeedConfig _config;

  static const _timeout = Duration(seconds: 10);
  static const _postColumns =
      'source_id,post_no,title,board,url,posted_at,upvotes,comment_count,'
      'body_text,image_urls,best_comments,funny,types,tags,reason';

  @override
  Future<FeedSnapshot> load({int limit = 200}) async {
    final results = await Future.wait([
      _get('lifelog_feed_posts', {
        'status': 'eq.judged',
        'order': 'judged_at.desc',
        'limit': '$limit',
        'select': _postColumns,
      }),
      _get('lifelog_feed_reactions', {'select': '*'}),
    ]);
    final posts = <FeedPost>[];
    for (final r in results[0]) {
      if (r is! Map<String, dynamic>) continue;
      final post = FeedPost.fromRow(r);
      if (post != null) posts.add(post);
    }
    final reactions = <String, FeedReaction>{};
    for (final r in results[1]) {
      if (r is Map<String, dynamic>) {
        final reaction = FeedReaction.fromRow(r);
        reactions[reaction.key] = reaction;
      }
    }
    return FeedSnapshot(posts: posts, reactions: reactions);
  }

  @override
  Future<void> setLiked(FeedPost post, bool liked) =>
      _upsert(post, {'liked': liked});

  @override
  Future<void> setBookmarked(FeedPost post, bool bookmarked) =>
      _upsert(post, {'bookmarked': bookmarked});

  @override
  Future<void> markSeen(FeedPost post) =>
      _upsert(post, {'seen_at': DateTime.now().toUtc().toIso8601String()});

  @override
  Future<List<FeedPost>> bookmarks() async => _embeddedPosts(
    await _get('lifelog_feed_reactions', {
      'bookmarked': 'is.true',
      'select': '*,lifelog_feed_posts(*)',
      'order': 'updated_at.desc',
    }),
  );

  @override
  Future<List<FeedPost>> likedPosts() async => _embeddedPosts(
    await _get('lifelog_feed_reactions', {
      'liked': 'is.true',
      'select': '*,lifelog_feed_posts(*)',
    }),
  );

  /// 반응 행에 끼워 온 글만 모은다(글이 없는 행은 건너뛴다).
  List<FeedPost> _embeddedPosts(List<dynamic> rows) {
    final posts = <FeedPost>[];
    for (final r in rows) {
      if (r is! Map<String, dynamic>) continue;
      final embedded = r['lifelog_feed_posts'];
      if (embedded is! Map<String, dynamic>) continue;
      final post = FeedPost.fromRow(embedded);
      if (post != null) posts.add(post);
    }
    return posts;
  }

  Map<String, String> get _headers => {
    'apikey': _config.anonKey!,
    'Authorization': 'Bearer ${_config.anonKey}',
  };

  Uri _uri(String table, Map<String, String> query) {
    final base = _config.baseUrl!;
    return base.replace(
      path: '${base.path.replaceAll(RegExp(r'/+$'), '')}/rest/v1/$table',
      queryParameters: query.isEmpty ? null : query,
    );
  }

  Future<List<dynamic>> _get(String table, Map<String, String> query) async {
    final res = await _send(
      () => _client.get(_uri(table, query), headers: _headers),
    );
    try {
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      return body is List ? body : const [];
    } on FormatException {
      throw const FeedFailure.unreachable();
    }
  }

  /// 바꾸는 열만 보낸다 — merge-duplicates 라 나머지 열은 그대로다.
  Future<void> _upsert(FeedPost post, Map<String, Object?> changes) async {
    final body = jsonEncode({
      'source_id': post.sourceId,
      'post_no': int.tryParse(post.postNo) ?? post.postNo,
      ...changes,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
    await _send(
      () => _client.post(
        _uri('lifelog_feed_reactions', const {}),
        headers: {
          ..._headers,
          'Content-Type': 'application/json',
          'Prefer': 'resolution=merge-duplicates',
        },
        body: body,
      ),
    );
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    if (!_config.isConfigured) throw const FeedFailure.notConfigured();
    final http.Response res;
    try {
      res = await request().timeout(_timeout);
    } on Exception {
      // SocketException · ClientException · TimeoutException.
      throw const FeedFailure.unreachable();
    } on ArgumentError {
      throw const FeedFailure.unreachable();
    }
    if (res.statusCode >= 400) throw FeedFailure.server(res.statusCode);
    return res;
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:walk/data/feed/feed_config.dart';
import 'package:walk/data/feed/rest_feed_repository.dart';
import 'package:walk/domain/feed/feed_failure.dart';
import 'package:walk/domain/feed/feed_post.dart';

const _config = FeedConfig(baseUrl: null, anonKey: 'anon-key');

FeedConfig get _ok => FeedConfig.parse(
  url: 'http://127.0.0.1:54321',
  anonKey: _config.anonKey ?? 'anon-key',
);

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> _row({
  Object? postNo = 100,
  Object? funny = 0.8,
  String title = '제목',
}) => {
  'source_id': 'dc_best',
  'post_no': postNo,
  'title': title,
  'board': '잡갤',
  'url': 'https://m.dcinside.com/board/dcbest/100',
  'posted_at': '2026-12-08T17:06:04+00:00',
  'upvotes': 3,
  'comment_count': 6,
  'body_text': null,
  'image_urls': ['https://a/1.jpg'],
  'best_comments': [
    {'text': 'ㅋㅋ', 'replies': 3},
  ],
  'funny': funny,
  'types': ['드립'],
  'tags': null,
  'reason': null,
  'unknown_field': 'x',
};

FeedPost _post() => FeedPost.fromRow(_row())!;

void main() {
  group('load', () {
    test('요청 모양과 헤더', () async {
      final seen = <http.Request>[];
      final repo = RestFeedRepository(
        MockClient((req) async {
          seen.add(req);
          return _json([]);
        }),
        _ok,
      );
      await repo.load();
      expect(seen, hasLength(2));
      final posts = seen.firstWhere(
        (r) => r.url.path.endsWith('lifelog_feed_posts'),
      );
      expect(posts.method, 'GET');
      expect(posts.url.path, '/rest/v1/lifelog_feed_posts');
      expect(posts.url.queryParameters['status'], 'eq.judged');
      expect(posts.url.queryParameters['order'], 'judged_at.desc');
      expect(posts.url.queryParameters['limit'], '200');
      expect(posts.url.queryParameters['select'], contains('best_comments'));
      final reactions = seen.firstWhere(
        (r) => r.url.path.endsWith('lifelog_feed_reactions'),
      );
      expect(reactions.url.queryParameters['select'], '*');
      for (final r in seen) {
        expect(r.headers['apikey'], 'anon-key');
        expect(r.headers['Authorization'], 'Bearer anon-key');
      }
    });

    test('글을 읽고 null · 알 수 없는 필드를 견디며 funny 없는 행은 건너뛴다', () async {
      final repo = RestFeedRepository(
        MockClient((req) async {
          if (req.url.path.endsWith('lifelog_feed_posts')) {
            return _json([
              _row(),
              _row(postNo: 101, funny: null),
              _row(postNo: 102, title: '둘째'),
            ]);
          }
          return _json([
            {
              'source_id': 'dc_best',
              'post_no': 100,
              'liked': true,
              'bookmarked': false,
              'seen_at': '2026-12-09T01:00:00+00:00',
              'updated_at': '2026-12-09T01:00:00+00:00',
            },
          ]);
        }),
        _ok,
      );
      final snap = await repo.load();
      expect(snap.posts.map((p) => p.postNo), ['100', '102']);
      final p = snap.posts.first;
      expect(p.key, 'dc_best:100');
      expect(p.bodyText, '');
      expect(p.tags, isEmpty);
      expect(p.reason, isNull);
      expect(p.upvotes, 3);
      expect(p.imageUrls, ['https://a/1.jpg']);
      expect(p.bestComments.single.text, 'ㅋㅋ');
      expect(p.bestComments.single.replies, 3);
      expect(p.funny, 0.8);
      final r = snap.reactions['dc_best:100']!;
      expect(r.liked, isTrue);
      expect(r.bookmarked, isFalse);
      expect(r.seenAt, isNotNull);
    });
  });

  group('쓰기', () {
    late http.Request sent;
    late RestFeedRepository repo;

    setUp(() {
      repo = RestFeedRepository(
        MockClient((req) async {
          sent = req;
          return http.Response('', 201);
        }),
        _ok,
      );
    });

    test('setLiked 는 liked 만 upsert', () async {
      await repo.setLiked(_post(), true);
      expect(sent.method, 'POST');
      expect(sent.url.path, '/rest/v1/lifelog_feed_reactions');
      expect(sent.headers['Prefer'], contains('resolution=merge-duplicates'));
      expect(sent.headers['apikey'], 'anon-key');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['source_id'], 'dc_best');
      expect(body['post_no'], 100);
      expect(body['liked'], true);
      expect(body['updated_at'], isA<String>());
      expect(body.containsKey('bookmarked'), isFalse);
      expect(body.containsKey('seen_at'), isFalse);
    });

    test('setBookmarked 는 bookmarked 만', () async {
      await repo.setBookmarked(_post(), true);
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body['bookmarked'], true);
      expect(body.containsKey('liked'), isFalse);
    });

    test('markSeen 은 seen_at 만', () async {
      await repo.markSeen(_post());
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(DateTime.parse(body['seen_at'] as String).isUtc, isTrue);
      expect(body.containsKey('liked'), isFalse);
      expect(body.containsKey('bookmarked'), isFalse);
    });
  });

  group('bookmarks', () {
    test('반응에 끼워 온 글을 북마크 순서대로 돌려준다', () async {
      late http.Request sent;
      final repo = RestFeedRepository(
        MockClient((req) async {
          sent = req;
          return _json([
            {
              'source_id': 'dc_best',
              'post_no': 102,
              'bookmarked': true,
              'lifelog_feed_posts': _row(postNo: 102),
            },
            {
              'source_id': 'dc_best',
              'post_no': 7,
              'bookmarked': true,
              'lifelog_feed_posts': null,
            },
            {
              'source_id': 'dc_best',
              'post_no': 100,
              'bookmarked': true,
              'lifelog_feed_posts': _row(postNo: 100),
            },
          ]);
        }),
        _ok,
      );
      final posts = await repo.bookmarks();
      expect(posts.map((p) => p.postNo), ['102', '100']);
      expect(sent.url.queryParameters['bookmarked'], 'is.true');
      expect(sent.url.queryParameters['select'], '*,lifelog_feed_posts(*)');
      expect(sent.url.queryParameters['order'], 'updated_at.desc');
    });
  });

  group('likedPosts', () {
    test('좋아요한 반응에 끼워 온 글을 돌려준다', () async {
      late http.Request sent;
      final repo = RestFeedRepository(
        MockClient((req) async {
          sent = req;
          return _json([
            {'source_id': 'dc_best', 'post_no': 5, 'lifelog_feed_posts': null},
            {
              'source_id': 'dc_best',
              'post_no': 100,
              'liked': true,
              'lifelog_feed_posts': _row(postNo: 100),
            },
          ]);
        }),
        _ok,
      );
      final posts = await repo.likedPosts();
      expect(posts.map((p) => p.postNo), ['100']);
      expect(sent.url.path, '/rest/v1/lifelog_feed_reactions');
      expect(sent.url.queryParameters['liked'], 'is.true');
      expect(sent.url.queryParameters['select'], '*,lifelog_feed_posts(*)');
    });
  });

  group('실패', () {
    test('설정이 없으면 요청 없이 notConfigured', () async {
      var calls = 0;
      final repo = RestFeedRepository(
        MockClient((req) async {
          calls++;
          return _json([]);
        }),
        FeedConfig.parse(url: 'http://x', anonKey: ''),
      );
      await expectLater(repo.load(), throwsA(isA<FeedNotConfigured>()));
      await expectLater(
        repo.setLiked(_post(), true),
        throwsA(isA<FeedNotConfigured>()),
      );
      expect(calls, 0);
    });

    test('연결 실패는 unreachable', () async {
      for (final error in <Exception>[
        const SocketException('refused'),
        http.ClientException('x'),
      ]) {
        final repo = RestFeedRepository(
          MockClient((req) async => throw error),
          _ok,
        );
        await expectLater(repo.load(), throwsA(isA<FeedUnreachable>()));
        await expectLater(
          repo.markSeen(_post()),
          throwsA(isA<FeedUnreachable>()),
        );
      }
    });

    test('4xx · 5xx 는 server(status)', () async {
      for (final status in [401, 500]) {
        final repo = RestFeedRepository(
          MockClient((req) async => http.Response('no', status)),
          _ok,
        );
        await expectLater(
          repo.load(),
          throwsA(
            isA<FeedServerError>().having((e) => e.status, 'status', status),
          ),
        );
        await expectLater(
          repo.setLiked(_post(), true),
          throwsA(
            isA<FeedServerError>().having((e) => e.status, 'status', status),
          ),
        );
      }
    });
  });

  group('FeedConfig', () {
    test('주소와 키가 모두 있어야 설정됨', () {
      expect(
        FeedConfig.parse(url: 'http://h', anonKey: 'k').isConfigured,
        isTrue,
      );
      expect(
        FeedConfig.parse(url: 'http://h', anonKey: ' ').isConfigured,
        isFalse,
      );
      expect(FeedConfig.parse(url: '', anonKey: 'k').isConfigured, isFalse);
      expect(const FeedConfig().isConfigured, isFalse);
    });

    test('http · https 가 아닌 주소(scheme 없음)는 설정 안 됨', () {
      expect(
        FeedConfig.parse(url: 'localhost:54321', anonKey: 'k').isConfigured,
        isFalse,
      );
      expect(
        FeedConfig.parse(url: 'ftp://h', anonKey: 'k').isConfigured,
        isFalse,
      );
      expect(
        FeedConfig.parse(url: 'http://', anonKey: 'k').isConfigured,
        isFalse,
      );
    });

    test('scheme 없는 주소는 notConfigured 로 떨어진다', () async {
      final repo = RestFeedRepository(
        MockClient((req) async => _json([])),
        FeedConfig.parse(url: 'localhost:54321', anonKey: 'k'),
      );
      await expectLater(repo.load(), throwsA(isA<FeedNotConfigured>()));
    });

    test('클라이언트가 ArgumentError 를 던져도 FeedFailure 가 된다', () async {
      final repo = RestFeedRepository(
        MockClient((req) async => throw ArgumentError('bad')),
        _ok,
      );
      await expectLater(repo.load(), throwsA(isA<FeedUnreachable>()));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/feed/feed_post.dart';
import 'package:walk/domain/feed/feed_ranker.dart';
import 'package:walk/domain/feed/feed_reaction.dart';

FeedPost post(
  String no, {
  double funny = 0.8,
  List<String> types = const [],
  List<String> tags = const [],
  DateTime? at,
}) => FeedPost(
  sourceId: 's',
  postNo: no,
  title: no,
  board: '',
  url: Uri(),
  postedAt: at,
  upvotes: 0,
  commentCount: 0,
  bodyText: '',
  imageUrls: const [],
  bestComments: const [],
  funny: funny,
  types: types,
  tags: tags,
  reason: null,
);

FeedReaction react(FeedPost p, {bool liked = false, DateTime? seenAt}) =>
    FeedReaction(key: p.key, liked: liked, bookmarked: false, seenAt: seenAt);

void main() {
  const ranker = FeedRanker();
  List<String> nos(List<FeedPost> l) => [for (final p in l) p.postNo];

  test('빈 입력은 빈 결과', () {
    expect(ranker.rank([], {}, seed: 1), isEmpty);
  });

  test('본 글 · 좋아요한 글은 빠진다', () {
    final a = post('a'), b = post('b'), c = post('c');
    final out = ranker.rank(
      [a, b, c],
      {
        a.key: react(a, seenAt: DateTime(2026)),
        b.key: react(b, liked: true),
      },
      seed: 1,
    );
    expect(nos(out), ['c']);
  });

  test('좋아요 0개면 funny 순, 같으면 최신 우선', () {
    final a = post('a', funny: 0.7);
    final b = post('b', funny: 0.9);
    final c = post('c', funny: 0.7, at: DateTime(2026, 1, 2));
    final d = post('d', funny: 0.7, at: DateTime(2026, 1, 1));
    expect(nos(ranker.rank([a, d, c, b], {}, seed: 1)), ['b', 'c', 'd', 'a']);
  });

  test('좋아요 3개 이상이면 같은 funny 에서 태그 겹치는 글이 앞', () {
    final likes = [
      for (final n in ['l1', 'l2', 'l3'])
        post(n, types: ['x'], tags: ['cat']),
    ];
    final plain = post('plain', funny: 0.8, types: ['y'], tags: ['dog']);
    final match = post('match', funny: 0.8, types: ['x'], tags: ['cat']);
    final out = ranker.rank(
      [plain, match, ...likes],
      {for (final l in likes) l.key: react(l, liked: true)},
      seed: 1,
    );
    expect(nos(out), ['match', 'plain']);
  });

  test('personalScore 는 0..1, 좋아요 없으면 0', () {
    final p = post('p', types: ['x', 'y'], tags: ['a', 'b']);
    expect(ranker.personalScore(p, TasteProfile.fromLiked([])), 0);
    final t = TasteProfile.fromLiked([p, p]);
    expect(ranker.personalScore(p, t), closeTo(1.0, 1e-9));
  });

  group('탐색', () {
    final hi = [
      for (var i = 0; i < 9; i++) post('h$i', funny: 0.9 - i * 0.01),
    ];
    final mid = [
      for (var i = 0; i < 6; i++)
        post('m$i', funny: 0.3 + i * 0.01, types: ['t$i']),
    ];
    final all = [...hi, ...mid];

    test('3,6,9 번째에 탐색 글이 들어간다', () {
      final out = ranker.rank(all, {}, seed: 7);
      for (final i in [2, 5, 8]) {
        expect(out[i].funny, inInclusiveRange(0.3, 0.5999));
      }
      expect(out.length, all.length);
      expect({for (final p in out) p.key}.length, all.length);
    });

    test('같은 시드는 같은 결과, 다른 시드는 탐색 글만 달라질 수 있다', () {
      final a = nos(ranker.rank(all, {}, seed: 3));
      expect(nos(ranker.rank(all, {}, seed: 3)), a);
      final b = nos(ranker.rank(all, {}, seed: 4));
      for (final i in [0, 1, 3, 4, 6, 7]) {
        expect(b[i], a[i]);
      }
    });

    test('탐색 후보가 없으면 끼우지 않고 기본 순서', () {
      final out = ranker.rank(hi, {}, seed: 1);
      expect(nos(out), [for (final p in hi) p.postNo]);
    });
  });
}

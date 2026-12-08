import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/feed/feed_post.dart';
import 'package:walk/domain/feed/feed_reaction.dart';

void main() {
  test('key 는 sourceId:postNo, post_no 숫자도 문자열로', () {
    final p = FeedPost.fromRow({
      'source_id': 'dc_best',
      'post_no': 485185,
      'title': 't',
      'funny': 1,
    })!;
    expect(p.key, 'dc_best:485185');
    expect(p.funny, 1.0);
    expect(p.imageUrls, isEmpty);
    expect(p.bestComments, isEmpty);
    expect(p.postedAt, isNull);
  });

  test('funny 가 null 이면 null', () {
    expect(
      FeedPost.fromRow({
        'source_id': 'a',
        'post_no': 1,
        'title': 't',
        'funny': null,
      }),
      isNull,
    );
  });

  test('값 동등성', () {
    const a = BestComment(text: 'x', replies: 1);
    expect(a, const BestComment(text: 'x', replies: 1));
  });

  test('FeedReaction.fromRow', () {
    final r = FeedReaction.fromRow({
      'source_id': 'dc_best',
      'post_no': 5,
      'liked': true,
      'bookmarked': null,
      'seen_at': null,
    });
    expect(r.key, 'dc_best:5');
    expect(r.liked, isTrue);
    expect(r.bookmarked, isFalse);
    expect(r.seenAt, isNull);
  });
}

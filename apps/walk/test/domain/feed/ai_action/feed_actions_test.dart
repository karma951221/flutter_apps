import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/feed/ai_action/feed_actions.dart';

import '../../../support/fake_feed_repository.dart';

void main() {
  late FakeFeedRepository feed;
  late FeedActions actions;

  setUp(() {
    feed = FakeFeedRepository(
      posts: [fakeFeedPost(1), fakeFeedPost(2)],
      bookmarked: [fakeFeedPost(9)],
    );
    actions = FeedActions(feed);
  });

  Future<AiActionOutcome> run(String name, Map<String, Object?> input) =>
      actions.actions.firstWhere((a) => a.name == name).perform(input);

  test('feed_list 는 북마크 · 지금 피드를 post_id 와 함께', () async {
    final marked =
        (await run('feed_list', {'which': 'bookmarked'})) as AiActionDone;
    expect(
      (marked.echo['posts']! as List).single,
      containsPair('post_id', 'dc_best:9'),
    );
    final latest =
        (await run('feed_list', {'which': 'latest'})) as AiActionDone;
    expect(latest.echo['posts'], hasLength(2));
    expect(
      await run('feed_list', {'which': 'all'}),
      const AiActionOutcome.rejected('invalid_which'),
    );
  });

  test('feed_bookmark 는 피드에서 글을 찾아 켜고, 되돌리면 끈다', () async {
    final receipt =
        ((await run('feed_bookmark', {
                  'post_id': 'dc_best:2',
                  'bookmarked': true,
                }))
                as AiActionDone)
            .receipt!;
    expect(feed.bookmarkCalls.last.$2, isTrue);
    expect(receipt.verb, AiActionVerb.turnedOn);
    expect(receipt.title, '글 2');

    expect(await receipt.undo!(), isTrue);
    expect(feed.bookmarkCalls.last.$2, isFalse);
  });

  test('모르는 글은 not_found', () async {
    expect(
      await run('feed_bookmark', {'post_id': 'x:1', 'bookmarked': true}),
      const AiActionOutcome.rejected('not_found'),
    );
  });
}

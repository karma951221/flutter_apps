import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/feed/feed_failure.dart';
import 'package:walk/presentation/feed/cubit/bookmarks_cubit.dart';
import 'package:walk/presentation/feed/cubit/feed_message.dart';

import '../../../support/fake_feed_repository.dart';

void main() {
  test('load 는 북마크 목록을 채운다', () async {
    final repo = FakeFeedRepository(
      bookmarked: [fakeFeedPost(2), fakeFeedPost(1)],
    );
    final cubit = BookmarksCubit(repo);
    expect(cubit.state.loading, isTrue);
    await cubit.load();
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.items.map((p) => p.postNo), ['2', '1']);
    await cubit.close();
  });

  test('load 실패는 failure', () async {
    final repo = FakeFeedRepository()
      ..failure = const FeedFailure.unreachable();
    final cubit = BookmarksCubit(repo);
    await cubit.load();
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.failure, const FeedFailure.unreachable());
    await cubit.close();
  });

  test('remove 는 목록에서 빼고 해제를 보낸다', () async {
    final repo = FakeFeedRepository(
      bookmarked: [fakeFeedPost(2), fakeFeedPost(1)],
    );
    final cubit = BookmarksCubit(repo);
    await cubit.load();
    await cubit.remove(cubit.state.items.first);
    expect(cubit.state.items.map((p) => p.postNo), ['1']);
    expect(repo.bookmarkCalls.single.$2, isFalse);
    await cubit.close();
  });

  test('remove 실패는 제자리로 되돌리고 알린다', () async {
    final repo = FakeFeedRepository(
      bookmarked: [fakeFeedPost(3), fakeFeedPost(2), fakeFeedPost(1)],
    )..writeFailure = const FeedFailure.unreachable();
    final cubit = BookmarksCubit(repo);
    await cubit.load();
    final messages = <FeedMessage>[];
    final sub = cubit.messages.listen(messages.add);
    await cubit.remove(cubit.state.items[1]);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.items.map((p) => p.postNo), ['3', '2', '1']);
    expect(messages, [FeedMessage.bookmarkFailed]);
    await sub.cancel();
    await cubit.close();
  });
}

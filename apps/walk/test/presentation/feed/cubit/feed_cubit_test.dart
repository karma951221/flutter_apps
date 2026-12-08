import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/feed/feed_failure.dart';
import 'package:walk/domain/feed/feed_reaction.dart';
import 'package:walk/domain/feed/feed_repository.dart';
import 'package:walk/presentation/feed/cubit/feed_cubit.dart';
import 'package:walk/presentation/feed/cubit/feed_message.dart';

import '../../../support/fake_feed_repository.dart';

FeedCubit _cubit(FakeFeedRepository repo) => FeedCubit(repo, seed: () => 1);

FeedReaction _reaction(
  int no, {
  bool liked = false,
  bool bookmarked = false,
  DateTime? seenAt,
}) => FeedReaction(
  key: 'dc_best:$no',
  liked: liked,
  bookmarked: bookmarked,
  seenAt: seenAt,
);

void main() {
  group('load', () {
    test('성공하면 판정 점수 순으로 queue 가 찬다', () async {
      final repo = FakeFeedRepository(
        posts: [fakeFeedPost(1, funny: 0.7), fakeFeedPost(2, funny: 0.9)],
      );
      final cubit = _cubit(repo);
      await cubit.load();
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.queue.map((p) => p.postNo), ['2', '1']);
      await cubit.close();
    });

    test('unreachable · notConfigured 는 failure 로 남는다', () async {
      for (final f in <FeedFailure>[
        const FeedFailure.unreachable(),
        const FeedFailure.notConfigured(),
      ]) {
        final repo = FakeFeedRepository()..failure = f;
        final cubit = _cubit(repo);
        await cubit.load();
        expect(cubit.state.loading, isFalse);
        expect(cubit.state.failure, f);
        expect(cubit.state.queue, isEmpty);
        await cubit.close();
      }
    });

    test('좋아요한 글은 후보가 아니고, 최근 목록 밖의 좋아요도 취향에 쓰인다', () async {
      // 최근 목록에는 없는 좋아요 3개(태그 "고양이") → 후보 중 같은 태그가 앞선다.
      final liked = [
        for (var i = 100; i < 103; i++)
          fakeFeedPost(i, funny: 0.8, tags: ['고양이']),
      ];
      final repo = FakeFeedRepository(
        posts: [
          fakeFeedPost(1, funny: 0.8, tags: ['음식']),
          fakeFeedPost(2, funny: 0.78, tags: ['고양이']),
        ],
        reactions: {
          for (var i = 100; i < 103; i++)
            'dc_best:$i': _reaction(i, liked: true),
        },
        liked: liked,
      );
      final cubit = _cubit(repo);
      await cubit.load();
      expect(cubit.state.queue.map((p) => p.postNo), ['2', '1']);
      await cubit.close();
    });
  });

  group('본 글 기록', () {
    test('0.5초 만에 넘기면 기록하지 않고, 1초 머물면 한 번 기록한다', () {
      fakeAsync((async) {
        final repo = FakeFeedRepository(
          posts: [for (var i = 1; i <= 20; i++) fakeFeedPost(i)],
        );
        final cubit = _cubit(repo);
        unawaited(cubit.load());
        async.flushMicrotasks();
        // 첫 장 타이머는 넘기면서 취소된다.
        async.elapse(const Duration(milliseconds: 500));
        cubit.onPageChanged(1);
        async.elapse(const Duration(milliseconds: 500));
        cubit.onPageChanged(2);
        async.elapse(const Duration(milliseconds: 500));
        expect(repo.seen, isEmpty);
        async.elapse(const Duration(milliseconds: 500));
        expect(repo.seen.map((p) => p.postNo), [cubit.state.queue[2].postNo]);
        unawaited(cubit.close());
      });
    });
  });

  group('보임', () {
    test('처음 보일 때 한 번만 load 하고, 숨으면 load 하지 않는다', () async {
      final repo = FakeFeedRepository(posts: [fakeFeedPost(1)]);
      final cubit = _cubit(repo);
      cubit.setVisible(false);
      expect(repo.loadCalls, 0);
      cubit.setVisible(true);
      await Future<void>.delayed(Duration.zero);
      expect(repo.loadCalls, 1);
      expect(cubit.state.queue, hasLength(1));
      final states = <bool>[];
      final sub = cubit.stream.listen((s) => states.add(s.loading));
      cubit.setVisible(false);
      cubit.setVisible(true);
      await Future<void>.delayed(Duration.zero);
      // 다시 load 하지는 않고(로딩 없음), 끝 가까이라 이어 붙이기만 한 번 확인한다.
      expect(states, isNot(contains(true)));
      expect(repo.loadCalls, 2);
      await sub.cancel();
      await cubit.close();
    });

    test('숨은 동안에는 본 글 타이머가 멈추고, 돌아오면 지금 장부터 다시 잰다', () {
      fakeAsync((async) {
        final repo = FakeFeedRepository(
          posts: [for (var i = 1; i <= 3; i++) fakeFeedPost(i)],
        );
        final cubit = _cubit(repo);
        unawaited(cubit.load());
        async.flushMicrotasks();
        async.elapse(const Duration(milliseconds: 500));
        cubit.setVisible(false);
        async.elapse(const Duration(seconds: 5));
        expect(repo.seen, isEmpty);
        cubit.onPageChanged(1);
        async.elapse(const Duration(seconds: 5));
        expect(repo.seen, isEmpty);
        cubit.setVisible(true);
        async.elapse(const Duration(milliseconds: 999));
        expect(repo.seen, isEmpty);
        async.elapse(const Duration(milliseconds: 1));
        expect(repo.seen.map((p) => p.postNo), [cubit.state.queue[1].postNo]);
        unawaited(cubit.close());
      });
    });

    test('다 본 뒤 숨었다 돌아오면 이어 붙이기를 다시 확인한다', () async {
      final repo = FakeFeedRepository(
        posts: [for (var i = 1; i <= 3; i++) fakeFeedPost(i)],
      );
      final cubit = _cubit(repo);
      await cubit.load();
      cubit.onPageChanged(2);
      await Future<void>.delayed(Duration.zero);
      cubit.onPageChanged(2);
      await Future<void>.delayed(Duration.zero);
      expect(repo.loadCalls, 2); // load 1 + 확인 1, 그 뒤로는 막힘

      repo.posts = [...repo.posts, fakeFeedPost(4)];
      cubit
        ..setVisible(false)
        ..setVisible(true);
      await Future<void>.delayed(Duration.zero);
      expect(repo.loadCalls, 3);
      expect(cubit.state.queue.map((p) => p.postNo), contains('4'));

      cubit.onPageChanged(3);
      await Future<void>.delayed(Duration.zero);
      expect(repo.loadCalls, 4); // 다시 막히기 전까지 넘길 때 확인한다
      await cubit.close();
    });

    test('숨은 채 load 가 끝나면 첫 장을 기록하지 않는다', () {
      fakeAsync((async) {
        final repo = FakeFeedRepository(posts: [fakeFeedPost(1)]);
        final cubit = _cubit(repo)..setVisible(false);
        unawaited(cubit.load());
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 5));
        expect(repo.seen, isEmpty);
        unawaited(cubit.close());
      });
    });
  });

  group('이어 붙이기', () {
    test('남은 장이 5 이하이면 새 후보만 뒤에 붙고 중복은 없다', () async {
      final repo = FakeFeedRepository(
        posts: [for (var i = 1; i <= 10; i++) fakeFeedPost(i)],
      );
      final cubit = _cubit(repo);
      await cubit.load();
      expect(repo.loadCalls, 1);
      // 새 글 두 편이 서버에 생겼다.
      repo.posts = [...repo.posts, fakeFeedPost(11), fakeFeedPost(12)];

      cubit.onPageChanged(1); // 남은 장 8 → 호출 없음
      await Future<void>.delayed(Duration.zero);
      expect(repo.loadCalls, 1);

      cubit.onPageChanged(5); // 남은 장 4 → 호출
      await Future<void>.delayed(Duration.zero);
      expect(repo.loadCalls, 2);
      final keys = cubit.state.queue.map((p) => p.key).toList();
      expect(keys, hasLength(12));
      expect(keys.toSet(), hasLength(12));
      expect(keys.sublist(10).toSet(), {'dc_best:11', 'dc_best:12'});
      await cubit.close();
    });

    test('끝 카드 자리에 붙은 글도 1초 머물면 본 것으로 기록한다', () {
      fakeAsync((async) {
        final repo = FakeFeedRepository(
          posts: [for (var i = 1; i <= 3; i++) fakeFeedPost(i)],
        );
        final cubit = _cubit(repo);
        unawaited(cubit.load());
        async.flushMicrotasks();
        cubit.onPageChanged(2);
        async.flushMicrotasks();
        cubit.onPageChanged(3); // 끝 카드
        async.flushMicrotasks();
        repo.seen.clear();
        repo.posts = [...repo.posts, fakeFeedPost(4)];
        cubit
          ..setVisible(false)
          ..setVisible(true);
        async.flushMicrotasks();
        expect(cubit.state.queue, hasLength(4));
        expect(cubit.state.index, 3);
        async.elapse(const Duration(seconds: 1));
        expect(repo.seen.map((p) => p.postNo), ['4']);
        unawaited(cubit.close());
      });
    });

    test('새 글이 없으면 한 번 확인한 뒤로는 더 부르지 않는다', () async {
      final repo = FakeFeedRepository(
        posts: [for (var i = 1; i <= 3; i++) fakeFeedPost(i)],
      );
      final cubit = _cubit(repo);
      await cubit.load();
      for (final i in [0, 1, 2, 1, 2]) {
        cubit.onPageChanged(i);
        await Future<void>.delayed(Duration.zero);
      }
      expect(repo.loadCalls, 2); // load 1 + 확인 1
      expect(cubit.state.queue, hasLength(3));
      await cubit.close();
    });

    test('전부 본 상태면 queue 가 비고 무한히 load 하지 않는다', () async {
      final repo = FakeFeedRepository(
        posts: [fakeFeedPost(1), fakeFeedPost(2)],
        reactions: {
          'dc_best:1': _reaction(1, seenAt: DateTime.utc(2026, 12, 8)),
          'dc_best:2': _reaction(2, liked: true),
        },
      );
      final cubit = _cubit(repo);
      await cubit.load();
      expect(cubit.state.queue, isEmpty);
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.failure, isNull);
      expect(repo.loadCalls, 1);
      await cubit.close();
    });
  });

  group('세대', () {
    FeedSnapshot snap(List<int> nos, [Map<String, FeedReaction>? r]) =>
        FeedSnapshot(
          posts: [for (final n in nos) fakeFeedPost(n)],
          reactions: r ?? const {},
        );

    test('겹친 load 는 나중에 시작한 것이 이긴다', () async {
      final repo = FakeFeedRepository();
      final older = Completer<FeedSnapshot>();
      final newer = Completer<FeedSnapshot>();
      repo.loadGates.addAll([older, newer]);
      final cubit = _cubit(repo);
      final first = cubit.load();
      final second = cubit.load();
      newer.complete(snap([2]));
      await second;
      older.complete(snap([1]));
      await first;
      expect(cubit.state.queue.map((p) => p.postNo), ['2']);
      expect(cubit.state.loading, isFalse);
      await cubit.close();
    });

    test('먼저 시작한 load 가 늦게 실패해도 새 결과를 덮지 않는다', () async {
      final repo = FakeFeedRepository();
      final older = Completer<FeedSnapshot>();
      final newer = Completer<FeedSnapshot>();
      repo.loadGates.addAll([older, newer]);
      final cubit = _cubit(repo);
      final first = cubit.load();
      final second = cubit.load();
      newer.complete(snap([2]));
      await second;
      older.completeError(const FeedFailure.unreachable());
      await first;
      expect(cubit.state.failure, isNull);
      expect(cubit.state.queue.map((p) => p.postNo), ['2']);
      await cubit.close();
    });

    test('load 가 끝나기 전에 도착한 이어 붙이기 결과는 버린다', () async {
      final repo = FakeFeedRepository(posts: [fakeFeedPost(1)]);
      final cubit = _cubit(repo);
      await cubit.load();
      final more = Completer<FeedSnapshot>();
      repo.loadGates.add(more);
      cubit.onPageChanged(0); // 이어 붙이기가 more 에서 멈춘다.
      await Future<void>.delayed(Duration.zero);
      // 새로 고침: 1 은 이미 봤다.
      repo.posts = [fakeFeedPost(1), fakeFeedPost(2)];
      repo.reactions = {
        'dc_best:1': _reaction(1, seenAt: DateTime.utc(2026, 12, 8)),
      };
      await cubit.load();
      expect(cubit.state.queue.map((p) => p.postNo), ['2']);
      // 낡은 응답(1 이 안 본 상태)이 뒤늦게 도착한다.
      more.complete(snap([1, 3]));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.queue.map((p) => p.postNo), ['2']);
      expect(cubit.state.reactions.keys, ['dc_best:1']);
      await cubit.close();
    });
  });

  group('반응', () {
    test('좋아요 성공은 낙관적으로 켜지고 queue 순서는 그대로다', () async {
      final repo = FakeFeedRepository(
        posts: [fakeFeedPost(1, funny: 0.9), fakeFeedPost(2, funny: 0.7)],
      );
      final cubit = _cubit(repo);
      await cubit.load();
      final before = cubit.state.queue.map((p) => p.key).toList();
      await cubit.toggleLike(cubit.state.queue[1]);
      expect(cubit.state.reactions['dc_best:2']!.liked, isTrue);
      expect(cubit.state.queue.map((p) => p.key), before);
      expect(repo.likedCalls.single.$2, isTrue);
      await cubit.close();
    });

    test('좋아요 실패는 되돌리고 오류를 알린다', () async {
      final repo = FakeFeedRepository(posts: [fakeFeedPost(1)])
        ..writeFailure = const FeedFailure.unreachable();
      final cubit = _cubit(repo);
      await cubit.load();
      final messages = <FeedMessage>[];
      final sub = cubit.messages.listen(messages.add);
      await cubit.toggleLike(cubit.state.queue.first);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.reactions['dc_best:1']!.liked, isFalse);
      expect(messages, [FeedMessage.likeFailed]);
      await sub.cancel();
      await cubit.close();
    });

    test('북마크 실패도 되돌리고 알린다', () async {
      final repo = FakeFeedRepository(
        posts: [fakeFeedPost(1)],
        reactions: {'dc_best:1': _reaction(1, bookmarked: true)},
      )..writeFailure = const FeedFailure.server(500);
      final cubit = _cubit(repo);
      // 북마크한 글도 후보(보지도 좋아요도 안 함)다.
      await cubit.load();
      final messages = <FeedMessage>[];
      final sub = cubit.messages.listen(messages.add);
      await cubit.toggleBookmark(cubit.state.queue.first);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.reactions['dc_best:1']!.bookmarked, isTrue);
      expect(messages, [FeedMessage.bookmarkFailed]);
      await sub.cancel();
      await cubit.close();
    });

    test('연타하면 저장소 호출은 한 번이다', () async {
      final gate = Completer<void>();
      final repo = FakeFeedRepository(posts: [fakeFeedPost(1)])
        ..gate = gate.future;
      final cubit = _cubit(repo);
      await cubit.load();
      final post = cubit.state.queue.first;
      final first = cubit.toggleLike(post);
      await cubit.toggleLike(post);
      await cubit.toggleLike(post);
      expect(repo.likedCalls, hasLength(1));
      gate.complete();
      await first;
      expect(cubit.state.reactions['dc_best:1']!.liked, isTrue);
      // 끝난 뒤에는 다시 누를 수 있다(해제).
      await cubit.toggleLike(post);
      expect(repo.likedCalls, hasLength(2));
      expect(cubit.state.reactions['dc_best:1']!.liked, isFalse);
      await cubit.close();
    });
  });
}

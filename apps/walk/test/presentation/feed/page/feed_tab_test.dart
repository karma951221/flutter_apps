import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/feed/feed_failure.dart';
import 'package:walk/domain/feed/feed_post.dart';
import 'package:walk/domain/feed/feed_reaction.dart';
import 'package:walk/domain/feed/feed_repository.dart';
import 'package:walk/presentation/feed/page/bookmarks_page.dart';
import 'package:walk/presentation/feed/page/feed_tab.dart';
import 'package:walk/presentation/feed/widget/feed_card.dart';

import '../../../support/fake_feed_repository.dart';

FeedPost _funny(int no) => fakeFeedPost(no).copyWith(
  board: '냥갤',
  title: '고양이가 이불 뺏어감 $no',
  bestComments: const [
    BestComment(text: '주인 서열 확인됨', replies: 312),
    BestComment(text: 'ㅋㅋㅋ', replies: 0),
  ],
);

void main() {
  late FakeFeedRepository repo;
  late List<Uri> opened;
  late bool openResult;

  setUp(() {
    repo = FakeFeedRepository(posts: [_funny(1), _funny(2)]);
    opened = [];
    openResult = true;
    getIt.registerSingleton<FeedRepository>(repo);
  });

  tearDown(() => getIt.reset());

  Future<bool> fakeOpen(Uri url) async {
    opened.add(url);
    return openResult;
  }

  Future<void> pump(
    WidgetTester tester, {
    bool active = true,
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FeedTab(
          active: active,
          openLink: fakeOpen,
          imageBuilder: (_, url) => SizedBox(key: ValueKey(url)),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  AppCountAction likeButton(WidgetTester tester) => tester.widget(
    find.descendant(
      of: find.byType(FeedCard).first,
      matching: find.byKey(const Key('feed-like')),
    ),
  );

  Future<void> doubleTapTitle(WidgetTester tester, String title) async {
    final target = find.text(title);
    await tester.tap(target);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('읽는 동안 로딩, 끝나면 카드(제목 · 갤 · 유형 · 베스트 댓글 답글 수)', (tester) async {
    final gate = Completer<FeedSnapshot>();
    repo.loadGates.add(gate);
    await pump(tester, settle: false);
    await tester.pump();
    expect(find.byType(AppLoading), findsOneWidget);

    gate.complete(FeedSnapshot(posts: repo.posts, reactions: const {}));
    await tester.pumpAndSettle();
    expect(find.byType(AppLoading), findsNothing);
    final card = find.byType(FeedCard).first;
    expect(
      find.descendant(of: card, matching: find.textContaining('고양이가 이불 뺏어감')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('냥갤')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('드립')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('주인 서열 확인됨')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('답글 312')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('답글 0')),
      findsOneWidget,
    );
  });

  testWidgets('숨은 탭은 읽지 않는다', (tester) async {
    await pump(tester, active: false);
    expect(repo.loadCalls, 0);
    expect(find.byType(AppLoading), findsNothing);
  });

  testWidgets('설정이 없으면 config/feed.json 안내, 다시 시도는 없다', (tester) async {
    repo.failure = const FeedFailure.notConfigured();
    await pump(tester);
    expect(find.text('피드 서버 설정이 없어요'), findsOneWidget);
    expect(find.textContaining('config/feed.json'), findsOneWidget);
    expect(find.byKey(const Key('feed-retry')), findsNothing);
  });

  testWidgets('서버에 닿지 못하면 Supabase 안내, 다시 시도하면 카드가 뜬다', (tester) async {
    repo.failure = const FeedFailure.unreachable();
    await pump(tester);
    expect(find.text('맥에서 Supabase 가 켜져 있나요?'), findsOneWidget);

    repo.failure = null;
    await tester.tap(find.byKey(const Key('feed-retry')));
    await tester.pumpAndSettle();
    expect(repo.loadCalls, 2);
    expect(find.byType(FeedCard), findsWidgets);
  });

  testWidgets('서버 오류는 상태 코드와 다시 시도', (tester) async {
    repo.failure = const FeedFailure.server(500);
    await pump(tester);
    expect(find.text('피드를 불러오지 못했어요 (500)'), findsOneWidget);
    expect(find.byKey(const Key('feed-retry')), findsOneWidget);
  });

  testWidgets('새 글이 없으면 빈 안내, 다시 시도는 다시 읽는다', (tester) async {
    repo.posts = const [];
    await pump(tester);
    expect(find.text('새 글이 없어요'), findsOneWidget);

    repo.posts = [_funny(3)];
    await tester.tap(find.byKey(const Key('feed-retry')));
    await tester.pumpAndSettle();
    expect(repo.loadCalls, 2);
    expect(find.text('고양이가 이불 뺏어감 3'), findsOneWidget);
  });

  testWidgets('좋아요 버튼을 누르면 켜진다', (tester) async {
    await pump(tester);
    expect(likeButton(tester).isActive, isFalse);

    await tester.tap(find.byKey(const Key('feed-like')).first);
    await tester.pumpAndSettle();
    expect(likeButton(tester).isActive, isTrue);
    expect(repo.likedCalls.single.$2, isTrue);
  });

  testWidgets('두 번 톡하면 좋아요, 이미 좋아요면 그대로 둔다', (tester) async {
    await pump(tester);
    final title = tester
        .widget<FeedCard>(find.byType(FeedCard).first)
        .post
        .title;

    await doubleTapTitle(tester, title);
    expect(likeButton(tester).isActive, isTrue);

    await doubleTapTitle(tester, title);
    expect(likeButton(tester).isActive, isTrue);
    expect(repo.likedCalls, hasLength(1));
  });

  testWidgets('좋아요 저장이 실패하면 되돌리고 오류 스낵바', (tester) async {
    repo.writeFailure = const FeedFailure.unreachable();
    await pump(tester);

    await tester.tap(find.byKey(const Key('feed-like')).first);
    await tester.pump();
    await tester.pump();
    expect(find.text('좋아요를 저장하지 못했어요'), findsOneWidget);
    expect(likeButton(tester).isActive, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('이미 좋아요 · 북마크한 글은 켜진 채로 보인다', (tester) async {
    final post = _funny(1);
    repo
      ..posts = [post]
      ..reactions = {
        post.key: FeedReaction(
          key: post.key,
          liked: false,
          bookmarked: true,
          seenAt: null,
        ),
      };
    await pump(tester);
    final bookmark = tester.widget<IconButton>(
      find.byKey(const Key('feed-bookmark')),
    );
    expect(bookmark.isSelected, isTrue);
  });

  testWidgets('북마크하면 ⋮ › 북마크 목록에 보이고, 길게 눌러 해제한다', (tester) async {
    await pump(tester);
    final title = tester
        .widget<FeedCard>(find.byType(FeedCard).first)
        .post
        .title;

    await tester.tap(find.byKey(const Key('feed-bookmark')).first);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('feed-bookmark')).first)
          .isSelected,
      isTrue,
    );

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('feed-menu-bookmarks')));
    await tester.pumpAndSettle();
    expect(find.byType(BookmarksPage), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppListTile), matching: find.text(title)),
      findsOneWidget,
    );

    await tester.longPress(find.byType(AppListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bookmark-remove')));
    await tester.pumpAndSettle();
    expect(find.byType(AppListTile), findsNothing);
    expect(find.text('북마크한 글이 없어요'), findsOneWidget);
    expect(repo.bookmarkCalls.last.$2, isFalse);
  });

  testWidgets('원문 버튼은 글 주소를 열고, 못 열면 오류 스낵바', (tester) async {
    await pump(tester);
    final post = tester.widget<FeedCard>(find.byType(FeedCard).first).post;

    await tester.tap(find.byKey(const Key('feed-open')).first);
    await tester.pumpAndSettle();
    expect(opened, [post.url]);
    expect(find.text('원문을 열지 못했어요'), findsNothing);

    openResult = false;
    await tester.tap(find.byKey(const Key('feed-open')).first);
    await tester.pump();
    await tester.pump();
    expect(find.text('원문을 열지 못했어요'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('긴 카드는 안에서 끝까지 스크롤한 뒤 더 밀면 다음 글로 넘어간다', (tester) async {
    repo.posts = [
      _funny(1).copyWith(bodyText: List.filled(200, 'ㅋㅋㅋ').join('\n')),
      _funny(2),
    ];
    await pump(tester);
    final inner = find.descendant(
      of: find.byType(FeedCard).first,
      matching: find.byType(Scrollable),
    );

    // 안쪽 스크롤만 움직이고 장은 그대로.
    await tester.drag(inner, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('고양이가 이불 뺏어감 1').hitTestable(), findsOneWidget);

    // 끝에 닿은 뒤 더 밀면 다음 장.
    for (var i = 0; i < 20; i++) {
      await tester.drag(inner, const Offset(0, -1000));
      await tester.pumpAndSettle();
      if (find.text('고양이가 이불 뺏어감 2').hitTestable().evaluate().isNotEmpty) {
        break;
      }
    }
    expect(find.text('고양이가 이불 뺏어감 2').hitTestable(), findsOneWidget);
  });

  testWidgets('마지막 글 다음은 끝 카드, 다시 불러오면 처음부터 새로 읽는다', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('feed-end')), findsNothing);

    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(0, -400), 1000);
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('feed-end')).hitTestable(), findsOneWidget);
    expect(find.text('새 글을 다 봤어요'), findsOneWidget);

    repo.posts = [_funny(7), ...repo.posts];
    final before = repo.loadCalls;
    await tester.tap(find.byKey(const Key('feed-reload')));
    await tester.pumpAndSettle();
    // 다시 읽기 1 + 첫 장으로 돌아와 이어 붙이기 확인이 따라올 수 있다.
    expect(repo.loadCalls, greaterThan(before));
    expect(find.byKey(const Key('feed-end')).hitTestable(), findsNothing);
    final shown = tester
        .widget<FeedCard>(find.byType(FeedCard).hitTestable().first)
        .post;
    expect(shown.postNo, isIn(['1', '2', '7']));
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 0);
  });

  testWidgets('위로 밀면 다음 글로 넘어간다', (tester) async {
    await pump(tester);
    expect(find.text('고양이가 이불 뺏어감 1'), findsOneWidget);
    final first = tester.widget<FeedCard>(find.byType(FeedCard).first).post;

    await tester.fling(find.byType(PageView), const Offset(0, -400), 1000);
    await tester.pumpAndSettle();
    final shown = tester
        .widget<FeedCard>(find.byType(FeedCard).hitTestable().first)
        .post;
    expect(shown.key, isNot(first.key));
  });
}

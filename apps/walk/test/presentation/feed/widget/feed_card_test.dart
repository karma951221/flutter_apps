import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/feed/feed_post.dart';
import 'package:walk/presentation/feed/widget/feed_card.dart';
import 'package:walk/presentation/feed/widget/feed_image.dart';

import '../../../support/fake_feed_repository.dart';

/// 네트워크 없이 403 처럼 실패하는 캐시.
class _FailingCacheManager extends Fake implements BaseCacheManager {
  final requested = <(String, Map<String, String>?)>[];

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    requested.add((url, headers));
    return Stream.error(const HttpExceptionWithStatus(403, 'forbidden'));
  }
}

void main() {
  Future<void> pumpCard(
    WidgetTester tester,
    FeedPost post, {
    FeedImageBuilder? imageBuilder,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FeedCard(
            post: post,
            liked: false,
            bookmarked: false,
            onLike: () {},
            onDoubleTap: () {},
            onBookmark: () {},
            onOpenOriginal: () {},
            imageBuilder: imageBuilder ?? buildFeedImage,
            now: DateTime(2026, 12, 9),
          ),
        ),
      ),
    );
  }

  testWidgets('이미지가 403 이면 카드는 그대로, 자리에 깨진 이미지 아이콘', (tester) async {
    final cache = _FailingCacheManager();
    final post = fakeFeedPost(
      1,
    ).copyWith(title: '짤 모음', imageUrls: ['https://dcimg.example/a.gif']);
    await pumpCard(
      tester,
      post,
      imageBuilder: (_, url) => FeedImage(url: url, cacheManager: cache),
    );
    // 받는 중에는 고정 비율 자리.
    expect(find.byType(FeedImageSlot), findsWidgets);

    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('짤 모음'), findsOneWidget);
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    expect(cache.requested.first.$2, {'Referer': 'https://m.dcinside.com/'});
  });

  testWidgets('이미지는 Referer 헤더로 받고, 디코드는 폭 · 높이 둘 다 묶어 비율대로 줄인다', (
    tester,
  ) async {
    final cache = _FailingCacheManager();
    await pumpCard(
      tester,
      fakeFeedPost(1).copyWith(imageUrls: ['https://dcimg.example/long.jpg']),
      imageBuilder: (_, url) => FeedImage(url: url, cacheManager: cache),
    );
    final image = tester.widget<Image>(
      find.descendant(of: find.byType(FeedImage), matching: find.byType(Image)),
    );
    final resize = image.image as ResizeImage;
    // 논리 폭 × 배율 = 물리 폭. 세로로 긴 짤도 높이 상한 안에서 비율대로 줄인다.
    expect(resize.width, tester.view.physicalSize.width.round());
    expect(resize.height, FeedImage.maxDecodeHeight);
    expect(resize.policy, ResizeImagePolicy.fit);
    final source = resize.imageProvider as CachedNetworkImageProvider;
    expect(source.url, 'https://dcimg.example/long.jpg');
    expect(source.headers, {'Referer': 'https://m.dcinside.com/'});
    await tester.pumpAndSettle();
  });

  testWidgets('아주 넓은 화면에서도 디코드 폭은 상한을 넘지 않는다', (tester) async {
    tester.view.physicalSize = const Size(9000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpCard(
      tester,
      fakeFeedPost(1).copyWith(imageUrls: ['https://dcimg.example/wide.jpg']),
      imageBuilder: (_, url) =>
          FeedImage(url: url, cacheManager: _FailingCacheManager()),
    );
    final image = tester.widget<Image>(
      find.descendant(of: find.byType(FeedImage), matching: find.byType(Image)),
    );
    expect((image.image as ResizeImage).width, FeedImage.maxDecodeHeight);
    await tester.pumpAndSettle();
  });

  testWidgets('베스트 댓글은 다섯 개까지, 오늘 글은 시:분', (tester) async {
    final post = fakeFeedPost(1).copyWith(
      postedAt: DateTime(2026, 12, 9, 1, 31),
      bestComments: [
        for (var i = 0; i < 7; i++) BestComment(text: '댓글 $i', replies: i),
      ],
    );
    await pumpCard(tester, post);
    expect(find.textContaining('댓글 '), findsNWidgets(5));
    expect(find.text('댓글 5'), findsNothing);
    expect(find.text('잡갤 · 01:31'), findsOneWidget);
  });
}

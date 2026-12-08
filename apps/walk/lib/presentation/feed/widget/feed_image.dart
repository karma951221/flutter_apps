import 'package:cached_network_image/cached_network_image.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:l10n/l10n.dart';

/// 카드 안 이미지 한 장을 그린다. 테스트는 네트워크 없이 그리도록 바꿔 끼운다.
typedef FeedImageBuilder = Widget Function(BuildContext context, String url);

/// 기본 [FeedImageBuilder] — [FeedImage].
Widget buildFeedImage(BuildContext context, String url) => FeedImage(url: url);

/// 피드 글의 이미지(움짤 포함). 디시 이미지는 `Referer` 가 없으면 403 이라 헤더를 단다.
///
/// 디코드 크기는 폭(화면 폭 × 기기 배율)과 높이([maxDecodeHeight]) 둘 다로 묶고 비율은 지킨다
/// (`ResizeImage` · `fit`) — 세로로 아주 긴 짤도 메모리 · GPU 텍스처 한도 안에서만 올린다.
/// 받는 중에는 고정 비율 자리, 실패(403 · 깨진 주소)하면 같은 자리에 아이콘만 그려 카드는 그대로 둔다.
class FeedImage extends StatelessWidget {
  const FeedImage({required this.url, this.cacheManager, super.key});

  final String url;

  /// 테스트에서 바꿔 끼운다. 없으면 기본 캐시.
  final BaseCacheManager? cacheManager;

  static const headers = {'Referer': 'https://m.dcinside.com/'};

  /// 디코드 높이 · 폭 상한(물리 픽셀). 흔한 GPU 텍스처 한도이고, 화면 폭 1440 이면 약 24 MB 다.
  static const maxDecodeHeight = 4096;

  /// 받는 중 · 실패 자리의 가로세로 비율.
  static const slotAspectRatio = 4 / 3;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final decodeWidth = (width * ratio).round().clamp(1, maxDecodeHeight);
    return ClipRRect(
      borderRadius: AppRadius.smAll,
      child: Image(
        image: ResizeImage(
          CachedNetworkImageProvider(
            url,
            headers: headers,
            cacheManager: cacheManager,
          ),
          width: decodeWidth,
          height: maxDecodeHeight,
          policy: ResizeImagePolicy.fit,
        ),
        width: double.infinity,
        fit: BoxFit.fitWidth,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, sync) =>
            frame == null && !sync ? const FeedImageSlot() : child,
        errorBuilder: (context, _, _) => const FeedImageSlot(failed: true),
      ),
    );
  }
}

/// 이미지 자리. [failed] 면 깨진 이미지 아이콘을 얹는다.
class FeedImageSlot extends StatelessWidget {
  const FeedImageSlot({this.failed = false, super.key});

  final bool failed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: FeedImage.slotAspectRatio,
      child: ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: failed
            ? Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: scheme.onSurfaceVariant,
                  semanticLabel: AppLocalizations.of(
                    context,
                  ).walkFunFeedImageFailed,
                ),
              )
            : null,
      ),
    );
  }
}

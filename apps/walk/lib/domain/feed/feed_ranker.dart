import 'dart:math';

import 'feed_post.dart';
import 'feed_reaction.dart';

/// 좋아요한 글에서 배운 태그 · 유형별 빈도.
class TasteProfile {
  final int likedCount;
  final Map<String, int> typeCounts;
  final Map<String, int> tagCounts;

  const TasteProfile({
    required this.likedCount,
    required this.typeCounts,
    required this.tagCounts,
  });

  factory TasteProfile.fromLiked(Iterable<FeedPost> liked) {
    final types = <String, int>{};
    final tags = <String, int>{};
    var n = 0;
    for (final p in liked) {
      n++;
      for (final t in p.types.toSet()) {
        types[t] = (types[t] ?? 0) + 1;
      }
      for (final t in p.tags.toSet()) {
        tags[t] = (tags[t] ?? 0) + 1;
      }
    }
    return TasteProfile(likedCount: n, typeCounts: types, tagCounts: tags);
  }
}

/// 기본 점수 + 취향 점수로 글 순서를 정하고, 3 · 6 · 9 … 번째에 탐색 글을 끼운다.
class FeedRanker {
  const FeedRanker();

  static const _minLikesForTaste = 3;

  List<FeedPost> rank(
    List<FeedPost> posts,
    Map<String, FeedReaction> reactions, {
    required int seed,
  }) {
    final byKey = {for (final p in posts) p.key: p};
    final liked = [
      for (final r in reactions.values)
        if (r.liked && byKey[r.key] != null) byKey[r.key]!,
    ];
    final taste = TasteProfile.fromLiked(liked);

    final seen = <String>{};
    final candidates = <FeedPost>[];
    for (final p in posts) {
      final r = reactions[p.key];
      if (r != null && (r.liked || r.seenAt != null)) continue;
      if (!seen.add(p.key)) continue;
      candidates.add(p);
    }

    final scores = {for (final p in candidates) p.key: _total(p, taste)};
    candidates.sort((a, b) {
      final c = scores[b.key]!.compareTo(scores[a.key]!);
      if (c != 0) return c;
      final at = a.postedAt, bt = b.postedAt;
      if (at == null && bt == null) return 0;
      if (at == null) return 1;
      if (bt == null) return -1;
      return bt.compareTo(at);
    });

    final rng = Random(seed);
    final out = <FeedPost>[];
    final typeSeen = <String, int>{};
    final rest = [...candidates];

    while (rest.isNotEmpty) {
      FeedPost? pick;
      if ((out.length + 1) % 3 == 0) {
        pick = _explorePick(rest, typeSeen, rng);
      }
      pick ??= rest.first;
      rest.remove(pick);
      out.add(pick);
      for (final t in pick.types.toSet()) {
        typeSeen[t] = (typeSeen[t] ?? 0) + 1;
      }
    }
    return out;
  }

  double personalScore(FeedPost post, TasteProfile taste) {
    if (taste.likedCount == 0) return 0;
    double ratio(Iterable<String> labels, Map<String, int> counts) {
      var sum = 0.0;
      for (final l in labels.toSet()) {
        sum += (counts[l] ?? 0) / taste.likedCount;
      }
      return sum.clamp(0.0, 1.0);
    }

    return 0.5 * ratio(post.types, taste.typeCounts) +
        0.5 * ratio(post.tags, taste.tagCounts);
  }

  double _total(FeedPost p, TasteProfile taste) {
    if (taste.likedCount < _minLikesForTaste) return p.funny;
    return 0.6 * p.funny + 0.4 * personalScore(p, taste);
  }

  FeedPost? _explorePick(
    List<FeedPost> rest,
    Map<String, int> typeSeen,
    Random rng,
  ) {
    int rarity(FeedPost p) {
      if (p.types.isEmpty) return 0;
      return p.types.map((t) => typeSeen[t] ?? 0).reduce(min);
    }

    final pool = [
      for (final p in rest)
        if (p.funny >= 0.3 && p.funny < 0.6) p,
    ];
    if (pool.isEmpty) return null;
    final best = pool.map(rarity).reduce(min);
    final tied = [
      for (final p in pool)
        if (rarity(p) == best) p,
    ];
    return tied[rng.nextInt(tied.length)];
  }
}

import '../entity/diary_entry.dart';
import '../entity/story.dart';

/// 같은 날 기록 자동 묶기의 규칙(스펙 2026-12-16). 순수 함수.
abstract final class StoryBundleRule {
  /// 이웃한 두 기록 사이가 이보다 멀면 한 나들이로 보지 않는다.
  static const maxGap = Duration(hours: 4);

  /// 묶기 후보로 보내는 기록의 최대 수(새 기록 빼고).
  static const maxCandidates = 8;

  /// [at] 이 든 날의 0시(로컬).
  static DateTime startOfDay(DateTime at) =>
      DateTime(at.year, at.month, at.day);

  /// [at] 이 든 날의 끝 23:59:59.999(로컬). 자동 스토리를 닫는 시각.
  static DateTime endOfDay(DateTime at) =>
      DateTime(at.year, at.month, at.day, 23, 59, 59, 999);

  /// 새 기록 시각 [at] 과 묶을 수 있는 기록. [entries] 중 휴지통이 아니고 '일상'에 있고 [at] 과
  /// 같은 날인 기록을 시각순으로 놓고, [at] 에서 앞뒤로 이웃 간격이 [maxGap] 이하인 동안 잇는다.
  /// [at] 에 가까운 것부터 [maxCandidates] 개까지, 시각 오름차순으로 돌려준다.
  static List<DiaryEntry> candidates(DateTime at, List<DiaryEntry> entries) {
    final day = startOfDay(at);
    final sameDay = [
      for (final e in entries)
        if (!e.isTrashed &&
            e.storyId == Story.dailyId &&
            startOfDay(e.occurredAt) == day)
          e,
    ]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));

    final before = [
      for (final e in sameDay.reversed)
        if (!e.occurredAt.isAfter(at)) e,
    ];
    final after = [
      for (final e in sameDay)
        if (e.occurredAt.isAfter(at)) e,
    ];
    final picked = [..._chain(at, before), ..._chain(at, after)]
      ..sort(
        (a, b) =>
            _distance(a.occurredAt, at).compareTo(_distance(b.occurredAt, at)),
      );
    return picked.take(maxCandidates).toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  }

  /// [at] 에서 멀어지는 순서의 [ordered] 를 이웃 간격이 [maxGap] 이하인 동안 잇는다.
  static List<DiaryEntry> _chain(DateTime at, List<DiaryEntry> ordered) {
    final chain = <DiaryEntry>[];
    var last = at;
    for (final e in ordered) {
      if (_distance(e.occurredAt, last) > maxGap) break;
      chain.add(e);
      last = e.occurredAt;
    }
    return chain;
  }

  static Duration _distance(DateTime a, DateTime b) => a.difference(b).abs();
}

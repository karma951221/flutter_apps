import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

import '../../alarm/entity/ring_log_entry.dart';
import '../../alarm/ring_log/ring_archive.dart';
import '../../diary/repository/diary_repository.dart';
import '../../feed/feed_repository.dart';

/// 취향 프로필에 싣는, 기기 안에서 LLM 없이 센 기록 모음(2026-12-16). 출처마다 한 줄이고, 읽지 못하거나
/// 비면 그 줄은 뺀다. 던지지 않는다.
///
/// 지금 앱에 있는 출처만 쓴다:
/// - 일기 태그 · 장소 이름(많이 쓴 순) — [DiaryRepository.watchTagCounts] · [DiaryRepository.watchPlaceCounts]
/// - 알람을 끈 시각(최근 [wakeWindow], 평일 · 주말 중앙값) — 기상 기록 보관소([RingArchive])
/// - 피드에서 좋아요한 글의 태그 · 종류 — [FeedRepository.likedPosts](로컬 서버라 없으면 뺀다)
///
/// 걷기 '자주 간 곳'은 좌표 격자뿐이라(이름 없음) 싣지 않는다. 날씨는 지금 위치만 있고 기록이 없다.
@lazySingleton
class TasteSignals {
  TasteSignals(this._diary, this._rings, this._feed, this._clock);

  final DiaryRepository _diary;
  final RingArchive _rings;
  final FeedRepository _feed;
  final Clock _clock;

  /// 한 줄에 싣는 이름 수.
  static const topN = 8;

  /// 알람을 끈 시각을 보는 기간.
  static const wakeWindow = Duration(days: 30);

  /// 평일 · 주말 각각 이만큼 모여야 중앙값을 싣는다.
  static const minWakeSamples = 3;

  /// 출처 하나를 기다리는 시간 — 피드처럼 네트워크를 타는 것이 프로필을 막지 않게.
  static const sourceTimeout = Duration(seconds: 8);

  /// '- 일기 태그: #카페 12 · #러닝 8' 같은 줄들. 출처가 모두 비면 빈 목록.
  Future<List<String>> collect() async => [
    ?await _safe(_diaryTags),
    ?await _safe(_diaryPlaces),
    ?await _safe(_wakeTimes),
    ?await _safe(_feedLikes),
  ];

  Future<String?> _safe(Future<String?> Function() read) async {
    try {
      return await read().timeout(sourceTimeout);
    } on Object {
      return null;
    }
  }

  Future<String?> _diaryTags() async {
    final tags = await _diary.watchTagCounts(limit: topN).first;
    if (tags.isEmpty) return null;
    return '- 일기에 많이 단 태그: '
        '${tags.map((t) => '#${t.name} ${t.count}').join(' · ')}';
  }

  Future<String?> _diaryPlaces() async {
    final places = await _diary.watchPlaceCounts(limit: topN).first;
    if (places.isEmpty) return null;
    return '- 일기에 많이 적힌 장소: '
        '${places.map((p) => '${p.name} ${p.count}').join(' · ')}';
  }

  Future<String?> _wakeTimes() async {
    final now = _clock.now();
    final rings = await _rings.read(from: now.subtract(wakeWindow), to: now);
    final weekday = <int>[];
    final weekend = <int>[];
    for (final ring in rings) {
      if (ring.entry.kind != RingLogKind.stopped) continue;
      final at = ring.entry.at.toLocal();
      final minutes = at.hour * 60 + at.minute;
      (at.weekday >= DateTime.saturday ? weekend : weekday).add(minutes);
    }
    final parts = [
      if (weekday.length >= minWakeSamples) '평일 ${_clockText(_median(weekday))}',
      if (weekend.length >= minWakeSamples) '주말 ${_clockText(_median(weekend))}',
    ];
    if (parts.isEmpty) return null;
    return '- 알람을 끈 시각(최근 ${wakeWindow.inDays}일 중앙값): ${parts.join(' · ')}';
  }

  Future<String?> _feedLikes() async {
    final liked = await _feed.likedPosts();
    if (liked.isEmpty) return null;
    final counts = <String, int>{};
    for (final post in liked) {
      for (final tag in {...post.tags, ...post.types}) {
        final name = tag.trim();
        if (name.isEmpty) continue;
        counts[name] = (counts[name] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final top = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return '- 피드에서 좋아요한 글(${liked.length}개)의 태그: '
        '${top.take(topN).map((e) => '${e.key} ${e.value}').join(' · ')}';
  }

  static int _median(List<int> values) {
    final sorted = [...values]..sort();
    return sorted[sorted.length ~/ 2];
  }

  static final _hm = NumberFormat('00');

  static String _clockText(int minutes) =>
      '${_hm.format(minutes ~/ 60)}:${_hm.format(minutes % 60)}';
}

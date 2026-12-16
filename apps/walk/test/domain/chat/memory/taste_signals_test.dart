import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/alarm/entity/archived_ring.dart';
import 'package:walk/domain/alarm/entity/ring_log_entry.dart';
import 'package:walk/domain/alarm/ring_log/ring_archive.dart';
import 'package:walk/domain/chat/memory/taste_signals.dart';
import 'package:walk/domain/diary/entity/named_count.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/domain/feed/feed_failure.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_feed_repository.dart';

class _Diary implements DiaryRepository {
  List<NamedCount> tags = const [];
  List<NamedCount> places = const [];
  bool fail = false;

  @override
  Stream<List<NamedCount>> watchTagCounts({String query = '', int limit = 20}) =>
      fail ? Stream.error(StateError('db')) : Stream.value(tags.take(limit).toList());

  @override
  Stream<List<NamedCount>> watchPlaceCounts({
    String query = '',
    int limit = 20,
  }) => Stream.value(places.take(limit).toList());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Rings implements RingArchive {
  List<ArchivedRing> rings = const [];
  ({DateTime from, DateTime to})? asked;

  @override
  Future<List<ArchivedRing>> read({
    required DateTime from,
    required DateTime to,
  }) async {
    asked = (from: from, to: to);
    return rings;
  }

  @override
  Future<void> saveAll(List<ArchivedRing> rings) async {}
}

NamedCount _count(String name, int n) =>
    NamedCount(name: name, count: n, lastUsedAt: DateTime(2026, 12, 1));

ArchivedRing _ring(DateTime at, RingLogKind kind) =>
    ArchivedRing(entry: RingLogEntry(at: at, packageId: 1, kind: kind));

/// 2026-12-14 는 월요일.
DateTime _day(int offset, int hour, int minute) =>
    DateTime(2026, 12, 14 + offset, hour, minute);

void main() {
  late _Diary diary;
  late _Rings rings;
  late FakeFeedRepository feed;
  late TasteSignals signals;
  final now = DateTime(2026, 12, 21, 9);

  setUp(() {
    diary = _Diary();
    rings = _Rings();
    feed = FakeFeedRepository();
    signals = TasteSignals(diary, rings, feed, MutableClock(now));
  });

  test('출처가 모두 비면 빈 목록', () async {
    expect(await signals.collect(), isEmpty);
  });

  test('일기 태그 · 장소는 많이 쓴 순 그대로 한 줄씩', () async {
    diary
      ..tags = [_count('카페', 12), _count('러닝', 8)]
      ..places = [_count('성수동', 5)];

    expect(await signals.collect(), [
      '- 일기에 많이 단 태그: #카페 12 · #러닝 8',
      '- 일기에 많이 적힌 장소: 성수동 5',
    ]);
  });

  test('알람을 끈 시각은 최근 30일 평일 · 주말 중앙값(3번 이상일 때만)', () async {
    rings.rings = [
      _ring(_day(0, 7, 0), RingLogKind.stopped),
      _ring(_day(1, 7, 20), RingLogKind.stopped),
      _ring(_day(2, 7, 10), RingLogKind.stopped),
      _ring(_day(2, 6, 50), RingLogKind.rang),
      _ring(_day(3, 6, 0), RingLogKind.snoozed),
      // 주말 두 번 — 모자라 뺀다.
      _ring(_day(5, 9, 30), RingLogKind.stopped),
      _ring(_day(6, 9, 0), RingLogKind.stopped),
    ];

    final lines = await signals.collect();

    expect(lines, ['- 알람을 끈 시각(최근 30일 중앙값): 평일 07:10']);
    expect(rings.asked?.from, now.subtract(TasteSignals.wakeWindow));
    expect(rings.asked?.to, now);
  });

  test('피드 좋아요는 태그 · 종류를 세어 많은 순(같으면 이름 순)', () async {
    feed.liked = [
      fakeFeedPost(1, tags: ['고양이'], types: ['드립']),
      fakeFeedPost(2, tags: ['고양이', '회사'], types: ['드립']),
      fakeFeedPost(3, tags: ['회사'], types: const []),
    ];

    expect(await signals.collect(), [
      '- 피드에서 좋아요한 글(3개)의 태그: 고양이 2 · 드립 2 · 회사 2',
    ]);
  });

  test('한 출처가 실패해도 나머지는 싣는다', () async {
    diary
      ..fail = true
      ..places = [_count('성수동', 5)];
    feed.failure = const FeedFailure.unreachable();

    expect(await signals.collect(), ['- 일기에 많이 적힌 장소: 성수동 5']);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/diary/classify/story_bundle_rule.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/story.dart';

DiaryEntry _entry(
  String id,
  DateTime at, {
  String storyId = Story.dailyId,
  bool trashed = false,
}) => DiaryEntry(
  id: id,
  storyId: storyId,
  body: id,
  occurredAt: at,
  createdAt: at,
  updatedAt: at,
  deletedAt: trashed ? at : null,
  media: const [],
  tags: const [],
);

DateTime _at(int hour, [int minute = 0, int day = 16]) =>
    DateTime(2026, 12, day, hour, minute);

List<String> _ids(List<DiaryEntry> entries) => [for (final e in entries) e.id];

void main() {
  group('candidates', () {
    test('같은 날 이웃 간격이 4시간 이하인 동안 앞으로 잇는다(시각순)', () {
      final picked = StoryBundleRule.candidates(_at(15), [
        _entry('early', _at(6)), // 10:00 과 4시간 넘게 떨어져 끊긴다
        _entry('a', _at(10, 30)),
        _entry('b', _at(13)),
        _entry('c', _at(14, 30)),
      ]);
      expect(_ids(picked), ['a', 'b', 'c']);
    });

    test('간격이 정확히 4시간이면 잇는다, 넘으면 끊는다', () {
      expect(
        _ids(
          StoryBundleRule.candidates(_at(15), [
            _entry('a', _at(7)),
            _entry('b', _at(11)),
          ]),
        ),
        ['a', 'b'],
      );
      expect(
        StoryBundleRule.candidates(_at(15, 1), [_entry('b', _at(11))]),
        isEmpty,
      );
    });

    test('새 기록보다 늦은 같은 날 기록도 이어지면 넣는다', () {
      final picked = StoryBundleRule.candidates(_at(12), [
        _entry('a', _at(11)),
        _entry('later', _at(13)),
        _entry('far', _at(18)),
      ]);
      expect(_ids(picked), ['a', 'later']);
    });

    test('다른 날 · 일상이 아닌 스토리 · 휴지통 기록은 뺀다', () {
      final picked = StoryBundleRule.candidates(_at(1), [
        _entry('yesterday', _at(23, 30, 15)),
        _entry('trip', _at(0, 30), storyId: 'jeju'),
        _entry('trashed', _at(0, 40), trashed: true),
        _entry('ok', _at(0, 50)),
      ]);
      expect(_ids(picked), ['ok']);
    });

    test('새 기록에 가까운 것부터 8개까지', () {
      final entries = [
        for (var i = 0; i < 12; i++) _entry('e$i', _at(9, i * 5)),
      ];
      final picked = StoryBundleRule.candidates(_at(10), entries);
      expect(picked, hasLength(StoryBundleRule.maxCandidates));
      expect(_ids(picked), [for (var i = 4; i < 12; i++) 'e$i']);
    });
  });

  test('endOfDay 는 그날 23:59:59.999', () {
    expect(
      StoryBundleRule.endOfDay(_at(10)),
      DateTime(2026, 12, 16, 23, 59, 59, 999),
    );
  });
}

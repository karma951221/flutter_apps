import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/view/diary_folders.dart';
import 'package:walk/domain/diary/view/diary_view_mode.dart';

import '../../../support/life_facts_fixtures.dart';

DiaryEntry _e(
  String id,
  DateTime at, {
  String story = 'daily',
  String? place,
  List<String> tags = const [],
}) => lifeEntry(id, at, place: place, storyId: story).copyWith(tags: tags);

final _entries = [
  _e('a', DateTime(2026, 12, 19, 9), story: 's1', place: '회사', tags: ['출근', '출근 ']),
  _e('b', DateTime(2026, 12, 19, 21), place: '집', tags: ['저녁', 'Run']),
  _e('c', DateTime(2026, 12, 2, 8), story: 's1', place: '회사', tags: ['run']),
  _e('d', DateTime(2025, 11, 30, 23), place: ' ', tags: ['출근']),
];

void main() {
  test('날짜별 묶음은 그날 최신순', () {
    final byDay = DiaryFolders.byDay(_entries);
    expect(byDay[DateTime(2026, 12, 19)]!.map((e) => e.id), ['b', 'a']);
    expect(byDay[DateTime(2025, 11, 30)]!.single.id, 'd');
  });

  test('달 안 기록', () {
    expect(
      DiaryFolders.inMonth(_entries, DateTime(2026, 12)).map((e) => e.id),
      ['b', 'a', 'c'],
    );
  });

  test('달 폴더는 최신 달부터', () {
    final folders = DiaryFolders.group(_entries, DiaryFolderGroup.month);
    expect(folders.map((f) => (f.key, f.count)), [('2026-12', 3), ('2025-11', 1)]);
    expect(folders.first.month, DateTime(2026, 12));
    expect(folders.first.last, DateTime(2026, 12, 19, 21));
  });

  test('스토리 · 장소 폴더는 수 → 최근 순, 빈 장소는 빼고', () {
    expect(
      DiaryFolders.group(_entries, DiaryFolderGroup.story).map((f) => (f.key, f.count)),
      [('daily', 2), ('s1', 2)],
    );
    expect(
      DiaryFolders.group(_entries, DiaryFolderGroup.place).map((f) => (f.key, f.count)),
      [('회사', 2), ('집', 1)],
    );
  });

  test('태그 폴더 — 한 기록 안 같은 태그는 한 번', () {
    final tags = {
      for (final f in DiaryFolders.group(_entries, DiaryFolderGroup.tag))
        f.key: f.count,
    };
    expect(tags['출근'], 2);
    expect(tags['저녁'], 1);
  });
}

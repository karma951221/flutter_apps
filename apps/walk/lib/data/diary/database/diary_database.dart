import 'package:drift/drift.dart';

import '../../../domain/diary/entity/entry_media.dart';
import '../../../domain/diary/entity/story.dart';
import 'tables.dart';

part 'diary_database.g.dart';

@DriftDatabase(tables: [Stories, Places, Tags, Entries, Media, EntryTags])
class DiaryDatabase extends _$DiaryDatabase {
  /// [now] 는 기본 스토리의 시각을 정한다. 테스트는 고정 함수를 넘긴다.
  DiaryDatabase(super.executor, {required DateTime Function() now})
    : _now = now;

  final DateTime Function() _now;

  /// 1: 처음. 2(2026-12-16, 같은 날 기록 자동 묶기): stories.auto_created(null 허용 — 예전 행 ·
  /// 예전 백업은 null 로 남고 false 로 읽는다).
  @override
  int get schemaVersion => 2;

  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(stories, stories.autoCreated);
    },
    beforeOpen: (details) async {
      // 꺼져 있으면 ON DELETE CASCADE 가 조용히 동작하지 않는다.
      await customStatement('PRAGMA foreign_keys = ON');
      // 처음 만들 때뿐 아니라 지워졌을 때도 되살린다. 기본 스토리가 없으면
      // 기록을 둘 곳이 없다.
      await ensureDailyStory();
    },
  );

  /// 기본 스토리가 없으면 [_now] 시각으로 만든다. 있으면 그대로 둔다.
  /// 백업 복원도 테이블을 비우고 다시 채운 뒤 부른다.
  Future<void> ensureDailyStory() {
    final now = _now();
    return into(stories).insert(
      StoriesCompanion.insert(
        id: Story.dailyId,
        title: '',
        status: StoryStatus.open,
        startedAt: now,
        createdAt: now,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }
}

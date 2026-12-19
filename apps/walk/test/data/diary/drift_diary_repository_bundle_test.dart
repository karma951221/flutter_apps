import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/diary/entity/entry_filter.dart';
import 'package:walk/domain/diary/entity/story.dart';

import '../../support/diary_fixtures.dart';

/// 같은 날 기록 자동 묶기(스펙 2026-12-16) — bundleEntries · unbundleEntries.
void main() {
  late DiaryHarness h;

  setUp(() => h = DiaryHarness(now: DateTime(2026, 12, 16, 18)));
  tearDown(() => h.close());

  Future<String> entryAt(int hour, {String storyId = Story.dailyId}) async =>
      okValue(
        await h.repository.createEntry(
          entryDraft(
            storyId: storyId,
            body: '$hour시',
            occurredAt: DateTime(2026, 12, 16, hour),
          ),
        ),
      ).id;

  Future<Map<String, String>> storyOf(List<String> ids) async => {
    for (final id in ids) id: okValue(await h.repository.entry(id)).storyId,
  };

  Future<List<Story>> stories() => h.repository.watchStories().first;

  group('bundleEntries', () {
    test('열린 자동 스토리를 만들고(시작 = 가장 이른 기록) 기록을 옮긴다', () async {
      final a = await entryAt(11);
      final b = await entryAt(13);
      final c = await entryAt(15);

      final bundle = okValue(
        await h.repository.bundleEntries(title: '서촌 나들이', entryIds: [c, a, b]),
      );

      final story = bundle.story;
      expect(story.title, '서촌 나들이');
      expect(story.autoCreated, isTrue);
      expect(story.isOpen, isTrue);
      expect(story.endedAt, isNull);
      expect(story.startedAt, DateTime(2026, 12, 16, 11));
      expect(story.lastPostedAt, h.clock.now());
      expect(bundle.count, 3);
      expect(bundle.previousStoryIds, {
        a: Story.dailyId,
        b: Story.dailyId,
        c: Story.dailyId,
      });
      expect(await storyOf([a, b, c]), {a: story.id, b: story.id, c: story.id});
      expect((await stories()).singleWhere((s) => s.id == story.id), story);
    });

    test('옮기기 전 스토리를 기억한다(일상이 아닌 기록도)', () async {
      final jeju = okValue(
        await h.repository.createStory(
          title: '제주',
          startedAt: DateTime(2026, 12),
        ),
      );
      final a = await entryAt(11);
      final b = await entryAt(12, storyId: jeju.id);

      final bundle = okValue(
        await h.repository.bundleEntries(title: '나들이', entryIds: [a, b]),
      );

      expect(bundle.previousStoryIds, {a: Story.dailyId, b: jeju.id});
    });

    test('휴지통 · 없는 기록은 빼고, 남는 기록이 둘 미만이면 아무것도 바꾸지 않는다', () async {
      final a = await entryAt(11);
      final b = await entryAt(12);
      await h.trashDirectly(b);

      final result = await h.repository.bundleEntries(
        title: '나들이',
        entryIds: [a, b, 'missing'],
      );

      expect(errFailure(result), isA<NotFoundFailure>());
      expect(await stories(), hasLength(1));
      expect(await storyOf([a]), {a: Story.dailyId});
    });
  });

  group('unbundleEntries', () {
    test('기록을 옮기기 전 스토리로 돌리고 빈 자동 스토리를 지운다', () async {
      final jeju = okValue(
        await h.repository.createStory(
          title: '제주',
          startedAt: DateTime(2026, 12),
        ),
      );
      final a = await entryAt(11);
      final b = await entryAt(12, storyId: jeju.id);
      final bundle = okValue(
        await h.repository.bundleEntries(title: '나들이', entryIds: [a, b]),
      );

      okValue(await h.repository.unbundleEntries(bundle));

      expect(await storyOf([a, b]), {a: Story.dailyId, b: jeju.id});
      expect(
        (await stories()).map((s) => s.id),
        isNot(contains(bundle.story.id)),
      );
    });

    test('그사이 다른 기록이 들어왔으면 스토리는 남긴다, 다른 곳으로 옮긴 기록은 그대로', () async {
      final jeju = okValue(
        await h.repository.createStory(
          title: '제주',
          startedAt: DateTime(2026, 12),
        ),
      );
      final a = await entryAt(11);
      final b = await entryAt(12);
      final bundle = okValue(
        await h.repository.bundleEntries(title: '나들이', entryIds: [a, b]),
      );
      final later = await entryAt(16, storyId: bundle.story.id);
      okValue(await h.repository.moveEntries([b], jeju.id));

      okValue(await h.repository.unbundleEntries(bundle));

      expect(await storyOf([a, b, later]), {
        a: Story.dailyId,
        b: jeju.id,
        later: bundle.story.id,
      });
      expect(
        await h.repository
            .watchEntries(EntryFilter.story(bundle.story.id))
            .first,
        hasLength(1),
      );
    });

    test('옮기기 전 스토리가 지워졌으면 일상으로', () async {
      final jeju = okValue(
        await h.repository.createStory(
          title: '제주',
          startedAt: DateTime(2026, 12),
        ),
      );
      final a = await entryAt(11);
      final b = await entryAt(12, storyId: jeju.id);
      final bundle = okValue(
        await h.repository.bundleEntries(title: '나들이', entryIds: [a, b]),
      );
      okValue(await h.repository.deleteStory(jeju.id));

      okValue(await h.repository.unbundleEntries(bundle));

      expect(await storyOf([a, b]), {a: Story.dailyId, b: Story.dailyId});
    });

    test('휴지통 기록이 자동 스토리를 가리키면 스토리는 남긴다', () async {
      final a = await entryAt(11);
      final b = await entryAt(12);
      final bundle = okValue(
        await h.repository.bundleEntries(title: '나들이', entryIds: [a, b]),
      );
      final trashed = await entryAt(13, storyId: bundle.story.id);
      await h.trashDirectly(trashed);

      okValue(await h.repository.unbundleEntries(bundle));

      expect((await stories()).map((s) => s.id), contains(bundle.story.id));
    });
  });
}

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/diary/ai_action/ai_diary_access.dart';
import 'package:walk/domain/diary/ai_action/diary_actions.dart';
import 'package:walk/domain/diary/ai_fill/diary_form_tools.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/entry_draft.dart';
import 'package:walk/domain/diary/entity/story.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';
import 'package:walk/domain/diary/usecase/diary_use_case.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/fake_diary_preferences.dart';

class _UseCase extends Mock implements DiaryUseCase {}

class _Repo extends Mock implements DiaryRepository {}

final _now = DateTime(2026, 12, 18, 21);

DiaryEntry _entry(String id, EntryDraft d) => DiaryEntry(
  id: id,
  storyId: d.storyId,
  body: d.body,
  occurredAt: d.occurredAt,
  createdAt: _now,
  updatedAt: _now,
  location: d.location,
  media: d.media,
  tags: d.tags,
);

void main() {
  late _UseCase diary;
  late _Repo repo;
  late AiDiaryAccess access;
  late DiaryActions actions;
  late List<EntryDraft> saved;

  setUpAll(
    () => registerFallbackValue(
      EntryDraft(
        storyId: Story.dailyId,
        body: '',
        occurredAt: _now,
        media: const [],
        tags: const [],
      ),
    ),
  );

  setUp(() {
    diary = _UseCase();
    repo = _Repo();
    access = AiDiaryAccess()..unlocked = true;
    saved = [];
    final clock = MutableClock(_now);
    when(() => repo.watchStories()).thenAnswer(
      (_) => Stream.value([
        Story(
          id: Story.dailyId,
          title: '일상',
          status: StoryStatus.open,
          startedAt: DateTime(2026),
          createdAt: DateTime(2026),
        ),
      ]),
    );
    when(() => diary.save(any())).thenAnswer((i) async {
      final d = i.positionalArguments.single as EntryDraft;
      saved.add(d);
      return Ok(_entry('e1', d));
    });
    when(() => diary.trash(any())).thenAnswer((_) async => const Ok(null));
    when(() => diary.restore(any())).thenAnswer(
      (_) async => Ok(
        _entry(
          'e1',
          EntryDraft(
            storyId: Story.dailyId,
            body: '',
            occurredAt: _now,
            media: const [],
            tags: const [],
          ),
        ),
      ),
    );
    actions = DiaryActions(
      diary,
      repo,
      DiaryFormTools(FakeDiaryPreferences(), clock),
      access,
      clock,
    );
  });

  Future<AiActionOutcome> run(String name, Map<String, Object?> input) =>
      actions.actions.firstWhere((a) => a.name == name).perform(input);

  test('도구 이름은 diary_ 접두사', () {
    expect(actions.actions.map((a) => a.name), [
      'diary_create',
      'diary_trash',
      'diary_update',
    ]);
    for (final a in actions.actions) {
      expect(chatToolKindOf(a.name), ChatToolKind.appAction);
    }
  });

  test('잠겨 있으면 쓰지도 지우지도 않는다', () async {
    access.unlocked = false;
    expect(
      await run('diary_create', {'body': '산책했다'}),
      const AiActionOutcome.rejected('diary_locked'),
    );
    expect(
      await run('diary_trash', {'entry_id': 'e1'}),
      const AiActionOutcome.rejected('diary_locked'),
    );
    verifyNever(() => diary.save(any()));
  });

  test('diary_create 는 지금 시각 · 기본 스토리로 바로 올리고, 되돌리면 휴지통으로', () async {
    final out = await run('diary_create', {
      'body': '한강에서 걸었다.\n노을이 예뻤다.',
      'tags': ['산책'],
    });
    final receipt = (out as AiActionDone).receipt!;
    expect(saved.single.occurredAt, _now);
    expect(saved.single.storyId, Story.dailyId);
    expect(saved.single.media, isEmpty);
    expect(saved.single.tags, ['산책']);
    expect(receipt.area, AiActionArea.diary);
    expect(receipt.title, '한강에서 걸었다.');

    expect(await receipt.undo!(), isTrue);
    verify(() => diary.trash('e1')).called(1);
  });

  test('diary_trash 는 확인 뒤에만 휴지통으로 · 되돌리면 꺼낸다', () async {
    when(() => repo.entry('e1')).thenAnswer(
      (_) async => Ok(
        _entry(
          'e1',
          EntryDraft(
            storyId: Story.dailyId,
            body: '어제 일기',
            occurredAt: _now,
            media: const [],
            tags: const [],
          ),
        ),
      ),
    );
    final confirm =
        (await run('diary_trash', {'entry_id': 'e1'})) as AiActionNeedsConfirm;
    expect(confirm.preview.titles, ['어제 일기']);
    verifyNever(() => diary.trash(any()));

    final receipt = ((await confirm.apply()) as AiActionDone).receipt!;
    verify(() => diary.trash('e1')).called(1);
    expect(await receipt.undo!(), isTrue);
    verify(() => diary.restore('e1')).called(1);
  });

  test('확인을 기다리는 사이 잠기면 하지 않는다', () async {
    when(() => repo.entry('e1')).thenAnswer(
      (_) async => Ok(
        _entry(
          'e1',
          EntryDraft(
            storyId: Story.dailyId,
            body: '어제',
            occurredAt: _now,
            media: const [],
            tags: const [],
          ),
        ),
      ),
    );
    final confirm =
        (await run('diary_trash', {'entry_id': 'e1'})) as AiActionNeedsConfirm;
    access.unlocked = false;
    expect(
      await confirm.apply(),
      const AiActionOutcome.rejected('diary_locked'),
    );
    verifyNever(() => diary.trash(any()));
  });

  group('diary_update', () {
    late DiaryEntry original;

    setUp(() {
      original = DiaryEntry(
        id: 'e1',
        storyId: 'trip',
        body: '바다에 갔다.',
        occurredAt: DateTime(2026, 12, 17, 15),
        createdAt: _now,
        updatedAt: DateTime(2026, 12, 17, 16),
        media: const [],
        tags: const ['여행'],
      );
      var current = original;
      when(() => repo.entry('e1')).thenAnswer((_) async => Ok(current));
      when(() => diary.save(any(), editingId: 'e1')).thenAnswer((i) async {
        final d = i.positionalArguments.single as EntryDraft;
        saved.add(d);
        current = _entry(
          'e1',
          d,
        ).copyWith(updatedAt: DateTime(2026, 12, 18, 22));
        return Ok(current);
      });
    });

    test('고친 글은 확인 카드 뒤에만 저장 · 준 것만 바뀐다 · 되돌리면 원래 글', () async {
      final confirm =
          (await run('diary_update', {
                'entry_id': 'e1',
                'body': '바다에 갔다. 바람이 셌다.',
              }))
              as AiActionNeedsConfirm;
      expect(confirm.preview.verb, AiActionVerb.updated);
      expect(confirm.preview.titles, ['바다에 갔다. 바람이 셌다.']);
      expect(saved, isEmpty);

      final receipt = ((await confirm.apply()) as AiActionDone).receipt!;
      final edited = saved.single;
      expect(edited.body, '바다에 갔다. 바람이 셌다.');
      expect(edited.storyId, 'trip');
      expect(edited.occurredAt, original.occurredAt);
      expect(edited.tags, ['여행']);

      expect(await receipt.undo!(), isTrue);
      expect(saved.last.body, '바다에 갔다.');
    });

    test('바뀐 것이 없으면 no_change · 잠겨 있으면 diary_locked', () async {
      expect(
        await run('diary_update', {'entry_id': 'e1', 'body': '바다에 갔다.'}),
        const AiActionOutcome.rejected('no_change'),
      );
      access.unlocked = false;
      expect(
        await run('diary_update', {'entry_id': 'e1', 'body': 'x'}),
        const AiActionOutcome.rejected('diary_locked'),
      );
    });
  });
}

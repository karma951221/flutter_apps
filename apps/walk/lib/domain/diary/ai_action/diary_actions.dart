import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../ai_action/ai_action.dart';
import '../../ai_fill/ai_fill_form.dart';
import '../../chat/chat_model.dart';
import '../ai_fill/diary_form_tools.dart';
import '../entity/entry_draft.dart';
import '../entity/entry_location.dart';
import '../repository/diary_repository.dart';
import '../usecase/diary_use_case.dart';
import '../usecase/story_suggestion.dart';
import 'ai_diary_access.dart';

/// 일기 AI 모드 도구 — 쓰기 · 휴지통으로(스펙 2026-12-18 §4). 일기 잠금이 풀려 있을 때만 한다.
///
/// 쓰기는 "AI로 채우기"(`fill_diary_form`)와 같은 검증([DiaryFormTools.fill] — 태그 다듬기 · 해시태그
/// 자동 달기 설정 · 미래 시각 거절)을 거쳐 바로 올린다. 스토리는 작성 화면의 기본처럼 그 시각에 맞는
/// 스토리([StorySuggestion.forTime]). 사진은 넣지 않는다. 휴지통으로 보내기는 확인을 받는다.
@lazySingleton
class DiaryActions extends AiActionGroup {
  DiaryActions(this._diary, this._repo, this._form, this._access, this._clock);

  final DiaryUseCase _diary;
  final DiaryRepository _repo;
  final DiaryFormTools _form;
  final AiDiaryAccess _access;
  final Clock _clock;

  @override
  String get rule =>
      '일기: 오늘 · 지난 일 · 기분을 일기로 남기라고 하면 diary_create 로 바로 올린다(작성 화면을 열지 '
      '않는다). 글은 사용자가 말한 것만으로 1인칭으로 쓰고 지어내지 않는다. 지우기는 search_diary 로 '
      'entry_id 를 찾고 diary_trash(사용자가 화면에서 확인해야 휴지통으로 간다). 고치기는 diary_update '
      '— 사용자가 쓴 글이라 고친 글을 확인 카드로 보여 주고, 사용자가 [적용]해야 바뀐다. 사용자가 고치라고 한 '
      '곳만 바꾸고 나머지 글은 그대로 둔다. diary_locked 면 일기 잠금을 풀어 달라고 말한다.';

  @override
  late final List<AiAction> actions = [
    _DiaryCreate(this),
    _DiaryTrash(this),
    _DiaryUpdate(this),
  ];

  static const createName = 'diary_create';
  static const trashName = 'diary_trash';
  static const updateName = 'diary_update';

  static const _locked = AiActionOutcome.rejected('diary_locked');

  /// 카드 제목 — 글의 첫 줄(40자까지).
  static String _title(String body) {
    final line = body.trim().split('\n').first.trim();
    return line.length > 40 ? '${line.substring(0, 40)}…' : line;
  }
}

class _DiaryCreate extends AiAction {
  const _DiaryCreate(this._g);

  final DiaryActions _g;

  @override
  String get name => DiaryActions.createName;

  @override
  ToolSpec get spec => ToolSpec(
    name: DiaryActions.createName,
    description:
        '일기를 바로 올린다(사용자는 결과 카드에서 되돌릴 수 있다). 사진은 넣지 않는다. 글은 사용자가 말한 '
        '것만으로 쓴다. 시각을 모르면 빼서 지금으로.',
    parameters: DiaryFormTools.toolSpec.parameters,
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    if (!_g._access.unlocked) return DiaryActions._locked;
    final filled = await _g._form.fill(input);
    final DiaryFillDraft draft;
    switch (filled) {
      case AiFillRejected(:final code):
        return AiActionOutcome.rejected(code);
      case AiFillFilled(draft: final d):
        draft = d;
    }
    final at = draft.occurredAt ?? _g._clock.now();
    final stories = await _g._repo.watchStories().first;
    final place = draft.placeName?.trim() ?? '';
    final result = await _g._diary.save(
      EntryDraft(
        storyId: StorySuggestion.forTime(stories, at),
        body: draft.body,
        occurredAt: at,
        location: place.isEmpty ? null : EntryLocation(placeName: place),
        media: const [],
        tags: draft.tags,
      ),
    );
    switch (result) {
      case Err():
        return const AiActionOutcome.rejected('save_failed');
      case Ok(value: final entry):
        return AiActionOutcome.done(
          {
            'entry_id': entry.id,
            'occurred_at': at.toIso8601String().substring(0, 16),
            if (draft.tags.isNotEmpty) 'tags': draft.tags,
          },
          receipt: AiActionReceipt(
            area: AiActionArea.diary,
            verb: AiActionVerb.created,
            title: DiaryActions._title(draft.body),
            when: at,
            undo: () async => await _g._diary.trash(entry.id) is Ok,
          ),
        );
    }
  }
}

class _DiaryTrash extends AiAction {
  const _DiaryTrash(this._g);

  final DiaryActions _g;

  @override
  String get name => DiaryActions.trashName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: DiaryActions.trashName,
    description:
        '일기 하나를 휴지통으로 보낸다. 사용자가 화면의 확인 카드에서 [지우기]를 눌러야 간다 — 결과가 '
        'declined_by_user 면 보내지 않은 것이다.',
    parameters: {
      'type': 'object',
      'properties': {
        'entry_id': {'type': 'string', 'description': 'search_diary 가 준 일기 id'},
      },
      'required': ['entry_id'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    if (!_g._access.unlocked) return DiaryActions._locked;
    final id = input['entry_id'];
    if (id is! String || id.isEmpty) {
      return const AiActionOutcome.rejected('not_found');
    }
    final found = await _g._repo.entry(id);
    if (found case Err()) return const AiActionOutcome.rejected('not_found');
    final entry = (found as Ok).value;
    final title = DiaryActions._title(entry.body);
    return AiActionOutcome.confirm(
      AiActionPreview(
        area: AiActionArea.diary,
        verb: AiActionVerb.deleted,
        titles: [title],
        count: 1,
      ),
      () async {
        // 확인을 기다리는 사이 잠겼으면 하지 않는다.
        if (!_g._access.unlocked) return DiaryActions._locked;
        if (await _g._diary.trash(id) case Err()) {
          return const AiActionOutcome.rejected('not_found');
        }
        return AiActionOutcome.done(
          {'trashed': id},
          receipt: AiActionReceipt(
            area: AiActionArea.diary,
            verb: AiActionVerb.deleted,
            title: title,
            when: entry.occurredAt,
            undo: () async => await _g._diary.restore(id) is Ok,
          ),
        );
      },
    );
  }
}

class _DiaryUpdate extends AiAction {
  const _DiaryUpdate(this._g);

  final DiaryActions _g;

  @override
  String get name => DiaryActions.updateName;

  @override
  ToolSpec get spec => ToolSpec(
    name: DiaryActions.updateName,
    description:
        '일기 하나를 고친다(글 · 태그 · 날짜/시각 · 장소 중 준 것만). body 는 고친 뒤의 글 전체다. 사용자가 '
        '화면의 확인 카드에서 [적용]을 눌러야 바뀐다 — 결과가 declined_by_user 면 바꾸지 않은 것이다. '
        '사진은 그대로 둔다.',
    parameters: {
      'type': 'object',
      'properties': {
        'entry_id': {'type': 'string', 'description': 'search_diary 가 준 일기 id'},
        ...(DiaryFormTools.toolSpec.parameters['properties']!
            as Map<String, Object?>),
      },
      'required': ['entry_id'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    if (!_g._access.unlocked) return DiaryActions._locked;
    final id = input['entry_id'];
    if (id is! String || id.isEmpty) {
      return const AiActionOutcome.rejected('not_found');
    }
    final found = await _g._repo.entry(id);
    if (found case Err()) return const AiActionOutcome.rejected('not_found');
    final entry = (found as Ok).value;

    final timed = input['date'] != null || input['time'] != null;
    final filled = await _g._form.fill({
      'body': input['body'] ?? entry.body,
      'tags': ?input['tags'],
      'date': ?input['date'],
      'time': ?input['time'],
      'place': ?input['place'],
    });
    final DiaryFillDraft draft;
    switch (filled) {
      case AiFillRejected(:final code):
        return AiActionOutcome.rejected(code);
      case AiFillFilled(draft: final d):
        draft = d;
    }
    final placeInput = input['place'];
    final place = draft.placeName?.trim() ?? '';
    final edited = EntryDraft(
      storyId: entry.storyId,
      body: draft.body,
      occurredAt: timed
          ? (draft.occurredAt ?? entry.occurredAt)
          : entry.occurredAt,
      location: placeInput == null
          ? entry.location
          : place.isEmpty
          ? null
          : EntryLocation(placeName: place),
      media: entry.media,
      tags: input['tags'] == null ? entry.tags : draft.tags,
    );
    final before = EntryDraft(
      storyId: entry.storyId,
      body: entry.body,
      occurredAt: entry.occurredAt,
      location: entry.location,
      media: entry.media,
      tags: entry.tags,
    );
    if (edited == before) return const AiActionOutcome.rejected('no_change');
    final title = DiaryActions._title(edited.body);
    return AiActionOutcome.confirm(
      AiActionPreview(
        area: AiActionArea.diary,
        verb: AiActionVerb.updated,
        titles: [title],
        count: 1,
      ),
      () async {
        if (!_g._access.unlocked) return DiaryActions._locked;
        final saved = await _g._diary.save(edited, editingId: id);
        if (saved case Err()) {
          return const AiActionOutcome.rejected('save_failed');
        }
        final after = (saved as Ok).value;
        return AiActionOutcome.done(
          {'entry_id': id, 'updated': true},
          receipt: AiActionReceipt(
            area: AiActionArea.diary,
            verb: AiActionVerb.updated,
            title: title,
            when: edited.occurredAt,
            undo: () async {
              // 그사이 사람이 다시 고쳤으면 덮지 않는다.
              final current = await _g._repo.entry(id);
              if (current case Err()) return false;
              if ((current as Ok).value.updatedAt != after.updatedAt) {
                return false;
              }
              return await _g._diary.save(before, editingId: id) is Ok;
            },
          ),
        );
      },
    );
  }
}

import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/diary/ai_fill/diary_form_tools.dart';
import '../../../domain/diary/classify/story_classifier.dart';
import '../../../domain/diary/classify/story_pick.dart';
import '../../../domain/diary/diary_failure.dart';
import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/diary/draft/draft_context.dart';
import '../../../domain/diary/draft/photo_meta.dart';
import '../../../domain/diary/entity/entry_draft.dart';
import '../../../domain/diary/entity/entry_location.dart';
import '../../../domain/diary/entity/entry_media.dart';
import '../../../domain/diary/entity/media_limits.dart';
import '../../../domain/diary/entity/story.dart';
import '../../../domain/diary/entity/story_bundle.dart';
import '../../../domain/diary/entity/tag_name.dart';
import '../../../domain/diary/location/place_lookup.dart';
import '../../../domain/diary/location/place_source.dart';
import '../../../domain/diary/media/media_store.dart';
import '../../../domain/diary/media/photo_meta_reader.dart';
import '../../../domain/diary/repository/diary_preferences.dart';
import '../../../domain/diary/repository/diary_repository.dart';
import '../../../domain/diary/usecase/diary_use_case.dart';
import '../../../domain/diary/usecase/story_order.dart';
import '../../../domain/diary/usecase/story_suggestion.dart';
import '../media_picker.dart';
import 'entry_editor_state.dart';

/// 기록 작성 · 수정(스펙 §6.2). 저장 · 취소의 파일 정리는 [DiaryUseCase] 가 한다.
class EntryEditorCubit extends Cubit<EntryEditorState> {
  EntryEditorCubit(
    this._useCase,
    this._repo,
    this._media,
    this._places,
    this._clock, {
    PhotoMetaReader? photoMeta,
    StoryClassifier? classifier,
    DiaryPreferences? prefs,
  }) : _photoMeta = photoMeta,
       _classifier = classifier,
       _prefs = prefs,
       super(_blank(_clock.now()));

  final DiaryUseCase _useCase;
  final DiaryRepository _repo;
  final MediaStore _media;
  final PlaceSource _places;
  final Clock _clock;

  /// 고른 원본의 촬영 시각 · 좌표(초안 재료). null 이면 읽지 않는다.
  final PhotoMetaReader? _photoMeta;

  /// 저장할 때 스토리를 고르는 AI. null 이면 고르지 않는다(지금 스토리 그대로).
  final StoryClassifier? _classifier;

  /// 위치 자동 기록 설정. null 이면 켠 것으로 본다.
  final DiaryPreferences? _prefs;

  /// 위치 자동 기록(스펙 2026-12-17, 기본 켬).
  bool get _autoLocation => _prefs?.autoLocation ?? true;

  StreamSubscription<List<Story>>? _stories;

  /// 시작했을 때의 입력. 이것과 다르면 닫을 때 버릴지 묻는다.
  EntryDraft? _baseline;

  /// [cancel] 뒤에 끝난 가져오기는 바로 버린다.
  bool _cancelled = false;

  static EntryEditorState _blank(DateTime now) => EntryEditorState(
    draft: EntryDraft(
      storyId: Story.dailyId,
      body: '',
      occurredAt: now,
      media: const [],
      tags: const [],
    ),
    createdAt: now,
  );

  /// 시작한 뒤 입력을 바꿨는지. 자동으로 붙은 지금 위치는 바꾼 것으로 치지 않는다.
  bool get hasChanges => _baseline != null && state.draft != _baseline;

  /// 기본 스토리(`StorySuggestion.defaultFor`), 시각은 지금, 그다음 지금 위치를 찾는다.
  /// 위치를 찾는 동안 시각을 바꾸거나 위치를 빼거나 사진 위치가 붙으면 늦게 온 위치를 버린다.
  ///
  /// 위치 자동 기록(스펙 2026-12-17): 설정이 꺼져 있으면 찾지 않고 장소를 직접 입력한다. 켜져 있어도
  /// 권한은 묻지 않는다(`current(ask: false)`) — 이미 허용된 때만 붙고, 아니면 직접 입력이다.
  /// 찾는 동안에도 저장은 막지 않는다.
  Future<void> startNew() async {
    // 어제 묶은 자동 스토리가 오늘 기본값이 되지 않게 먼저 닫는다. 실패해도 쓰기는 연다.
    try {
      await _useCase.closeEndedAutoStories();
    } catch (_) {}
    if (isClosed) return;
    final now = _clock.now();
    final stories = await _watchStories();
    if (isClosed) return;
    final draft = EntryDraft(
      storyId: StorySuggestion.defaultFor(stories),
      body: '',
      occurredAt: now,
      media: const [],
      tags: const [],
    );
    _baseline = draft;
    if (!_autoLocation) {
      emit(state.copyWith(draft: draft, createdAt: now, manualPlace: true));
      return;
    }
    emit(state.copyWith(draft: draft, createdAt: now, locating: true));

    EntryLocation? location;
    try {
      location = await _places.current(ask: false);
    } catch (_) {
      // 위치 실패는 오류가 아니다 — 위치 없이 쓴다.
    }
    if (isClosed) return;
    if (state.manualPlace || state.photoPlace || state.saved) {
      emit(state.copyWith(locating: false));
      return;
    }
    _baseline = _baseline?.copyWith(location: location);
    emit(
      state.copyWith(
        locating: false,
        manualPlace: location == null,
        draft: state.draft.copyWith(location: location),
      ),
    );
  }

  /// 기록을 읽어 채운다. 좌표가 없는 기록은 장소 이름을 직접 고친다.
  Future<void> startEdit(String entryId) async {
    unawaited(_watchStories());
    switch (await _repo.entry(entryId)) {
      case Err(:final failure):
        if (!isClosed) _reportFailure(failure);
      case Ok(value: final entry):
        if (isClosed) return;
        if (entry.isTrashed) {
          _report(DiaryFailure.notFound);
          return;
        }
        final draft = EntryDraft(
          storyId: entry.storyId,
          body: entry.body,
          occurredAt: entry.occurredAt,
          location: entry.location,
          media: entry.media,
          tags: entry.tags,
        );
        _baseline = draft;
        emit(
          state.copyWith(
            editingId: entry.id,
            draft: draft,
            createdAt: entry.createdAt,
            manualPlace: !(entry.location?.hasCoordinates ?? false),
          ),
        );
    }
  }

  /// 미래면 무시한다. 새 기록을 과거로 옮기면 지금 위치(좌표)를 빼고 장소를 직접 입력한다.
  /// 그 시각이 든 열린 스토리를 제안한다(없으면 '일상'). 닫힌 스토리의 기록은 옮기지 않는다.
  ///
  /// 시각은 분 단위로 고른다 — [EntryEditorState.createdAt] 과 같은 분이면 [revertTime] 과
  /// 같다(occurredAt = 초까지의 실제 createdAt, 위치 · 스토리는 그대로).
  void setTime(DateTime at) {
    if (at.isAfter(_clock.now())) return;
    if (EntryEditorState.sameMinute(at, state.createdAt)) {
      revertTime();
      return;
    }
    var draft = state.draft.copyWith(occurredAt: at);
    var manualPlace = state.manualPlace;
    // 사진을 찍은 곳은 그 시각의 자리라 시각을 바꿔도 둔다.
    if (!state.isEditing && !state.photoPlace) {
      manualPlace = true;
      if (draft.location?.hasCoordinates ?? false) {
        draft = draft.copyWith(location: null);
      }
    }
    final current = state.stories
        .where((s) => s.id == draft.storyId)
        .firstOrNull;
    if (current == null || current.isOpen) {
      draft = draft.copyWith(
        storyId: StorySuggestion.forTime(state.stories, at),
      );
    }
    emit(state.copyWith(draft: draft, manualPlace: manualPlace));
  }

  /// 기록 시각을 [EntryEditorState.createdAt] 으로 되돌린다.
  void revertTime() => emit(
    state.copyWith(draft: state.draft.copyWith(occurredAt: state.createdAt)),
  );

  /// 사용자가 고른 스토리 — 저장할 때 AI 가 다시 고르지 않는다([EntryEditorState.storyChosen]).
  void setStory(String storyId) => emit(
    state.copyWith(
      draft: state.draft.copyWith(storyId: storyId),
      storyChosen: true,
    ),
  );

  /// 저장할 때 AI 에게 스토리를 물을까 — 새 기록이고, 스토리를 직접 고르지 않았고, 글이 있다.
  bool get wantsStoryAi =>
      _classifier != null &&
      !state.isEditing &&
      !state.storyChosen &&
      state.draft.body.trim().isNotEmpty;

  /// AI 스토리 고르기의 키 · 설정 · 동의. 고르지 않을 때([wantsStoryAi] 가 아니면) unavailable.
  Future<StoryAiAvailability> storyAiAvailability() async {
    final classifier = _classifier;
    if (classifier == null || !wantsStoryAi) {
      return const StoryAiAvailability.unavailable();
    }
    return classifier.availability();
  }

  /// 첫 사용 동의. 던지지 않는다.
  Future<void> consentStoryAi(ChatVendor vendor) async {
    try {
      await _classifier?.consent(vendor);
    } catch (_) {}
  }

  /// 첫 사용 동의에서 '안 함' — 일기 설정에서 다시 켤 때까지 묻지 않는다. 던지지 않는다.
  Future<void> declineStoryAi() async {
    try {
      await _classifier?.decline();
    } catch (_) {}
  }

  /// 저장 전에 AI 가 스토리를 고른다. 실패하면 지금 스토리의 [StoryPick.fallback].
  /// 고르는 동안 [EntryEditorState.classifying]. 이미 고르는 중 · 저장 중이면 null.
  Future<StoryPick?> classifyStory({
    required String dailyTitle,
    String? locale,
  }) async {
    final classifier = _classifier;
    if (state.classifying || state.saving || state.saved) return null;
    final fallback = StoryPick.fallback(state.draft.storyId);
    if (classifier == null || !wantsStoryAi) return fallback;
    emit(state.copyWith(classifying: true));
    final pick = await classifier.classify(
      state.draft,
      state.stories,
      dailyTitle: dailyTitle,
      fallbackId: state.draft.storyId,
      locale: locale,
    );
    if (isClosed) return null;
    emit(state.copyWith(classifying: false));
    return pick;
  }

  /// 이름이 [title] 인 열린 스토리를 만들고(시작 = 기록 시각) 그 스토리로 저장한다.
  /// 만들지 못하면 알리고 저장하지 않는다.
  Future<void> saveToNewStory(String title) async {
    final name = title.trim();
    if (name.isEmpty || state.saving || state.importing || state.saved) return;
    emit(state.copyWith(saving: true));
    final created = await _repo.createStory(
      title: name,
      startedAt: state.draft.occurredAt,
    );
    if (isClosed) return;
    switch (created) {
      case Err(:final failure):
        emit(state.copyWith(saving: false));
        _reportFailure(failure);
      case Ok(:final value):
        emit(
          state.copyWith(
            saving: false,
            draft: state.draft.copyWith(storyId: value.id),
            storyChosen: true,
          ),
        );
        await save();
    }
  }

  void setBody(String body) =>
      emit(state.copyWith(draft: state.draft.copyWith(body: body)));

  /// `TagName.normalize` 로 다듬는다. 빈 입력 · 30자 초과 · 이미 있는 칩은 무시한다.
  void addTag(String raw) {
    final name = TagName.normalize(raw);
    if (name == null || state.draft.tags.contains(name)) return;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(tags: [...state.draft.tags, name]),
      ),
    );
  }

  /// 초안이 단 태그를 붙인다([addTag] 와 같은 규칙). 새로 붙은 이름만 돌려준다.
  List<String> addTags(List<String> raws) {
    if (isClosed) return const [];
    final added = <String>[];
    for (final raw in raws) {
      final name = TagName.normalize(raw);
      if (name == null ||
          state.draft.tags.contains(name) ||
          added.contains(name)) {
        continue;
      }
      added.add(name);
    }
    if (added.isNotEmpty) {
      emit(
        state.copyWith(
          draft: state.draft.copyWith(tags: [...state.draft.tags, ...added]),
        ),
      );
    }
    return added;
  }

  /// [names] 를 한꺼번에 뗀다(초안 되돌리기).
  void removeTags(List<String> names) {
    if (isClosed) return;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          tags: [
            for (final t in state.draft.tags)
              if (!names.contains(t)) t,
          ],
        ),
      ),
    );
  }

  /// "AI로 채우기" 초안을 넣는다(새 기록). 시각([setTime] 규칙 — 미래면 무시) → 글 → 장소(직접 입력) →
  /// 태그(이미 있는 칩은 둔다). 글 칸을 다시 채우게 [EntryEditorState.fills] 를 올린다.
  void applyFill(DiaryFillDraft fill) {
    if (isClosed || state.isEditing) return;
    final at = fill.occurredAt;
    if (at != null) setTime(at);
    final place = fill.placeName?.trim() ?? '';
    emit(
      state.copyWith(
        fills: state.fills + 1,
        manualPlace: place.isEmpty ? state.manualPlace : true,
        photoPlace: place.isEmpty && state.photoPlace,
        draft: state.draft.copyWith(
          body: fill.body,
          location: place.isEmpty
              ? state.draft.location
              : EntryLocation(placeName: place),
        ),
      ),
    );
    addTags(fill.tags);
  }

  /// "AI로 채우기"가 실패했을 때 — 글 칸이 비었으면 적은 글을 넣는다(✨ 메모로 이어 쓴다).
  void applyFillFallback(String text) {
    if (isClosed || state.draft.body.trim().isNotEmpty) return;
    emit(
      state.copyWith(
        fills: state.fills + 1,
        draft: state.draft.copyWith(body: DiaryFormTools.clipBody(text)),
      ),
    );
  }

  void removeTag(String name) => emit(
    state.copyWith(
      draft: state.draft.copyWith(
        tags: [
          for (final t in state.draft.tags)
            if (t != name) t,
        ],
      ),
    ),
  );

  /// 직접 입력한 장소 이름(좌표 없음). 비면 위치 없음.
  void setPlaceName(String? name) {
    final trimmed = name?.trim() ?? '';
    emit(
      state.copyWith(
        photoPlace: false,
        draft: state.draft.copyWith(
          location: trimmed.isEmpty ? null : EntryLocation(placeName: trimmed),
        ),
      ),
    );
  }

  /// 위치를 빼고 장소 이름 직접 입력으로 바꾼다.
  void clearLocation() => emit(
    state.copyWith(
      manualPlace: true,
      photoPlace: false,
      draft: state.draft.copyWith(location: null),
    ),
  );

  /// 사진 위치를 쓸까(스펙 2026-12-17): 위치 자동 기록이 켜져 있고, 아직 사진 위치가 없고, 위치가
  /// 비었거나 자동으로 잡힌 지금 위치일 때. 직접 입력한 장소 · 고치는 기록의 기존 위치는 덮지 않는다.
  bool get _wantsPhotoPlace {
    if (!_autoLocation || state.photoPlace) return false;
    final location = state.draft.location;
    if (location == null) return true;
    return !state.isEditing && !state.manualPlace;
  }

  /// [meta] 의 촬영 위치를 기록 위치로 붙이고, 이름 · 자세한 주소를 찾아 채운다(네트워크 — 실패하면 좌표만
  /// 두고 일기 탭 유지 작업이 나중에 채운다). 그 사이 위치가 바뀌었으면 늦게 온 이름을 버린다.
  Future<void> _usePhotoPlace(PhotoMeta meta) async {
    final lat = meta.lat;
    final lng = meta.lng;
    if (lat == null || lng == null) return;
    final location = EntryLocation(lat: lat, lng: lng);
    emit(
      state.copyWith(
        locating: false,
        manualPlace: false,
        photoPlace: true,
        draft: state.draft.copyWith(location: location),
      ),
    );
    PlaceLookup lookup;
    try {
      lookup = await _places.nameFor(lat, lng);
    } catch (_) {
      return;
    }
    if (isClosed || state.saved || state.draft.location != location) return;
    if (lookup case PlaceNamed(:final name, :final address)) {
      emit(
        state.copyWith(
          draft: state.draft.copyWith(
            location: location.copyWith(
              placeName: name,
              addressDetail: address,
            ),
          ),
        ),
      );
    }
  }

  /// 고른 순서대로 **하나씩** 임시 사본을 만든다(영상 압축은 동시에 하나만 된다).
  /// 10개를 넘는 것은 가져오지 않고 tooManyMedia, 30초 넘는 영상 · 처리 실패는 건너뛰고
  /// 마지막 오류를 알린다. 가져오는 중에 다시 부르면 무시한다.
  Future<void> addMedia(List<PickedMedia> picked) async {
    if (picked.isEmpty || state.importing || state.saving || state.saved) {
      return;
    }
    emit(state.copyWith(importing: true));
    DiaryFailure? error;
    var failed = false;
    try {
      for (final p in picked) {
        if (!MediaLimits.canAdd(state.draft.media.length, 1)) {
          error = DiaryFailure.tooManyMedia;
          break;
        }
        // 원본은 가져온 뒤 지워지므로(EXIF 도 압축 사본에서 빠진다) 먼저 읽는다.
        final meta = p.kind == MediaKind.photo
            ? await _photoMeta?.read(p.path)
            : null;
        final result = switch (p.kind) {
          MediaKind.photo => await _media.importPhoto(p.path),
          MediaKind.video => await _media.importVideo(p.path),
        };
        if (isClosed || _cancelled) {
          if (result case Ok(:final value)) await _useCase.cancelDraft([value]);
          return;
        }
        switch (result) {
          case Ok(:final value):
            emit(
              state.copyWith(
                draft: state.draft.copyWith(
                  media: [...state.draft.media, value],
                ),
                newMedia: [...state.newMedia, value],
                photoMetas: meta == null
                    ? state.photoMetas
                    : {...state.photoMetas, value.id: meta},
              ),
            );
            if (meta != null && meta.hasCoordinates && _wantsPhotoPlace) {
              unawaited(_usePhotoPlace(meta));
            }
          case Err(:final failure):
            final diary = _diaryFailureOf(failure);
            if (diary == null) {
              failed = true;
            } else {
              error = diary;
            }
        }
      }
    } finally {
      // 가져오기가 던져도(예상 못 한 오류) 가져오는 중 표시가 남지 않게 한다.
      if (!isClosed) emit(state.copyWith(importing: false));
    }
    if (error != null) {
      _report(error);
    } else if (failed) {
      _reportFailed();
    }
  }

  /// 새로 가져온 것이면 임시 사본을 바로 지운다. 원래 있던 것은 저장이 성공한 뒤에만
  /// [DiaryUseCase.save] 가 지운다.
  void removeMedia(String mediaId) {
    final removed = state.draft.media.where((m) => m.id == mediaId).firstOrNull;
    if (removed == null) return;
    final isNew = state.newMedia.any((m) => m.id == mediaId);
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          media: [
            for (final m in state.draft.media)
              if (m.id != mediaId) m,
          ],
        ),
        newMedia: [
          for (final m in state.newMedia)
            if (m.id != mediaId) m,
        ],
        photoMetas: {...state.photoMetas}..remove(mediaId),
      ),
    );
    if (isNew) unawaited(_useCase.cancelDraft([removed]));
  }

  /// [from] 자리의 미디어를 빼서 [to] 자리(뺀 뒤 목록 기준)에 넣는다.
  void reorderMedia(int from, int to) {
    final media = [...state.draft.media];
    if (from < 0 || from >= media.length || to < 0 || to >= media.length) {
      return;
    }
    media.insert(to, media.removeAt(from));
    emit(state.copyWith(draft: state.draft.copyWith(media: media)));
  }

  /// 초안 재료(스펙 2026-11-15 §4). 촬영 범위는 지금 붙어 있는 사진의 메타데이터로.
  /// 장소가 자동으로 잡힌 현재 위치면 [DraftContext.autoPlace] — 사진이 먼 때 찍혔으면 프롬프트에서 뺀다.
  /// [locale] 은 앱 언어 코드(메모가 비면 이 언어로 쓴다).
  DraftContext draftContext(String memo, {String? locale}) {
    final draft = state.draft;
    final range = currentPhotoMetas.takenRange;
    return DraftContext(
      memo: memo,
      occurredAt: draft.occurredAt,
      placeName: draft.location?.placeName,
      autoPlace:
          !state.isEditing &&
          !state.manualPlace &&
          (draft.location?.hasCoordinates ?? false),
      now: _clock.now(),
      locale: locale,
      photoCount: draft.media.where((m) => m.kind == MediaKind.photo).length,
      videoCount: draft.media.where((m) => m.kind == MediaKind.video).length,
      photoTakenFrom: range?.from,
      photoTakenTo: range?.to,
      tags: draft.tags,
    );
  }

  /// 지금 붙어 있는 미디어 순서대로의 사진 메타데이터.
  List<PhotoMeta> get currentPhotoMetas => [
    for (final m in state.draft.media) ?state.photoMetas[m.id],
  ];

  /// 붙어 있는 사진 중 가장 이른 촬영 시각("찍은 시각으로" 칩). 없으면 null.
  DateTime? get photoTakenAt => currentPhotoMetas.takenRange?.from;

  /// 저장 중 · 가져오는 중 · 저장한 뒤에는 무시한다.
  Future<void> save() => _save();

  /// AI 가 같은 날 기록과 묶자고 했다(스펙 2026-12-16) — 확인 없이 저장한 뒤 [pick] 의 기록과 새 기록을
  /// 자동 스토리로 묶는다. 묶기가 실패하면 기록은 지금 스토리에 저장된 채로 끝난다(묶기만 빠진다).
  /// 결과는 [EntryEditorState.bundle](화면이 되돌리기 스낵바를 띄운다).
  Future<void> saveBundled(StoryPickBundle pick) => _save(bundle: pick);

  Future<void> _save({StoryPickBundle? bundle}) async {
    if (state.saving || state.importing || state.saved || state.classifying) {
      return;
    }
    emit(state.copyWith(saving: true));
    final result = await _useCase.save(state.draft, editingId: state.editingId);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        final made = bundle == null || state.isEditing
            ? null
            : await _bundle(bundle, value.id);
        if (isClosed) return;
        emit(
          state.copyWith(
            saving: false,
            saved: true,
            newMedia: const [],
            bundle: made,
            draft: made == null
                ? state.draft
                : state.draft.copyWith(storyId: made.story.id),
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(saving: false));
        _reportFailure(failure);
    }
  }

  /// 던지지 않는다 — 실패면 null.
  Future<StoryBundle?> _bundle(StoryPickBundle pick, String entryId) async {
    try {
      final result = await _repo.bundleEntries(
        title: pick.title,
        entryIds: [...pick.entryIds, entryId],
      );
      return switch (result) {
        Ok(:final value) => value,
        Err() => null,
      };
    } catch (_) {
      return null;
    }
  }

  /// 저장하지 않고 닫는다: 새로 가져온 임시 사본을 지운다.
  Future<void> cancel() async {
    if (state.saved) return;
    _cancelled = true;
    final discard = state.newMedia;
    emit(state.copyWith(newMedia: const []));
    await _useCase.cancelDraft(discard);
  }

  /// 스토리 목록을 구독하고 첫 목록을 돌려준다. 읽지 못하면 빈 목록('일상'만).
  Future<List<Story>> _watchStories() {
    final first = Completer<List<Story>>();
    unawaited(_stories?.cancel());
    _stories = _repo.watchStories().listen(
      (stories) {
        if (!first.isCompleted) first.complete(stories);
        emit(
          state.copyWith(
            stories: stories,
            openStories: StoryOrder.split(stories).open,
          ),
        );
      },
      onError: (Object _) {
        if (!first.isCompleted) first.complete(const []);
      },
    );
    return first.future;
  }

  static DiaryFailure? _diaryFailureOf(Failure failure) => switch (failure) {
    ValidationFailure(:final field) =>
      DiaryFailure.values.where((f) => f.name == field).firstOrNull,
    NotFoundFailure() => DiaryFailure.notFound,
    _ => null,
  };

  void _reportFailure(Failure failure) {
    final diary = _diaryFailureOf(failure);
    if (diary == null) {
      _reportFailed();
    } else {
      _report(diary);
    }
  }

  /// 같은 오류가 이어져도 화면이 다시 알리도록 비운 상태를 먼저 내보낸다.
  void _report(DiaryFailure error) {
    emit(state.copyWith(error: null, failed: false));
    emit(state.copyWith(error: error));
  }

  void _reportFailed() {
    emit(state.copyWith(error: null, failed: false));
    emit(state.copyWith(failed: true));
  }

  @override
  Future<void> close() async {
    await _stories?.cancel();
    return super.close();
  }
}

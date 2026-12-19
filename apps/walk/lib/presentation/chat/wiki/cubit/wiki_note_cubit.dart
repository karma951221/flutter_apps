import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/chat/entity/wiki_note.dart';
import '../../../../domain/chat/memory/chat_memory_settings.dart';
import '../../../../domain/chat/repository/chat_history_repository.dart';
import '../../../../domain/chat/repository/wiki_repository.dart';
import '../../../../domain/diary/entity/diary_entry.dart';
import '../../../../domain/diary/repository/diary_repository.dart';
import 'wiki_note_state.dart';

/// 메모 보기 화면. 메모 하나를 구독하고, 받을 때마다 본문의 링크(메모 · 일기) ·
/// 역링크 · 출처 대화가 남았는지를 다시 읽는다. 메모가 사라지면 [WikiNoteState.deleted].
class WikiNoteCubit extends Cubit<WikiNoteState> {
  WikiNoteCubit(
    this._wiki,
    this._diary,
    this._history, {
    required int id,
    ChatMemorySettings? memory,
  }) : _id = id,
       _memory = memory,
       super(const WikiNoteState()) {
    _subscription = _wiki
        .watchNote(id)
        .listen(
          _load,
          onError: (Object _) {
            if (!isClosed) emit(state.copyWith(loading: false, failed: true));
          },
        );
  }

  final WikiRepository _wiki;
  final DiaryRepository _diary;
  final ChatHistoryRepository _history;
  final int _id;

  /// 자동 메모를 지우면 그 제목을 기억해 자동 기억이 다시 만들지 않게 한다.
  final ChatMemorySettings? _memory;
  late final StreamSubscription<WikiNote?> _subscription;

  /// 늦게 끝난 앞선 읽기가 새 결과를 덮지 않게.
  int _generation = 0;

  Future<void> _load(WikiNote? note) async {
    final generation = ++_generation;
    if (note == null) {
      emit(state.copyWith(loading: false, note: null, deleted: true));
      return;
    }
    try {
      final links = wikiLinksIn(note.body);
      final noteIds = [
        for (final l in links)
          if (l case WikiNoteLink(:final id)) id,
      ];
      final entryIds = [
        for (final l in links)
          if (l case WikiDiaryLink(:final entryId)) entryId,
      ];
      final linked = await _wiki.byIds(noteIds);
      final entries = <String, DiaryEntry>{};
      for (final id in entryIds) {
        if (await _diary.entry(id) case Ok(
          :final value,
        ) when !value.isTrashed) {
          entries[id] = value;
        }
      }
      final backlinks = await _wiki.backlinks(_id);
      final source = note.sourceConversationId;
      final sourceExists =
          source != null && await _history.watchExists(source).first;
      if (isClosed || generation != _generation) return;
      emit(
        WikiNoteState(
          loading: false,
          note: note,
          linkedNotes: {for (final n in linked) n.id: n},
          linkedEntries: entries,
          backlinks: backlinks,
          sourceExists: sourceExists,
        ),
      );
    } on Object {
      if (isClosed || generation != _generation) return;
      emit(state.copyWith(loading: false, note: note, failed: true));
    }
  }

  /// 링크된 화면에서 돌아온 뒤 — 링크 · 역링크를 다시 읽는다.
  Future<void> reload() async {
    final note = state.note;
    if (note != null && !state.deleted) await _load(note);
  }

  /// 저장소가 던지면 그대로 던진다 — 화면이 실패를 알린다. 성공하면 구독이 [WikiNoteState.deleted] 를 낸다.
  /// 자동 기억이 만든 메모면 제목을 지운 제목으로 남긴다(실패해도 지우기는 한다). '내 취향' 프로필이면
  /// 다시 만들지 않게 '취향 프로필' 스위치를 끈다 — 설정에서 다시 켠다.
  Future<void> delete() async {
    final note = state.note;
    await _wiki.delete(_id);
    if (note != null && note.pinned) {
      try {
        await _memory?.setTasteProfile(false);
      } on Object catch (_) {}
    } else if (note != null && note.autoMemory) {
      try {
        await _memory?.forget(note.title);
      } on Object catch (_) {}
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

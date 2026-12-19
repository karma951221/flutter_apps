import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/chat/persona/import/persona_import_prompt.dart';

part 'persona_import_state.freezed.dart';

enum PersonaImportMode { link, text }

enum PersonaImportPhase { input, fetching, analyzing, review, saving }

enum PersonaImportError {
  invalidUrl,
  unreachable,
  notFound,
  unsupported,
  empty,
  notReady,
  invalidKey,
  aiFailed,
  saveFailed,
}

/// 글에서 가져오기 화면(설계 2026-12-19 import §3).
@freezed
class PersonaImportState with _$PersonaImportState {
  @override
  final PersonaImportMode mode;
  @override
  final PersonaImportPhase phase;
  @override
  final PersonaImportError? error;

  /// 키 · 전송 동의가 있나. 읽기 전엔 true(배너 깜빡임 방지).
  @override
  final bool ready;

  /// '대화에서 배우기' 스위치.
  @override
  final bool learn;

  /// 보낸 글 수.
  @override
  final int docCount;
  @override
  final List<PersonaCandidate> candidates;

  /// 체크한 후보의 [candidates] 순번.
  @override
  final Set<int> selected;

  /// 새로 넣을 수 있는 자리(30 − 지금 개수).
  @override
  final int freeSlots;

  const PersonaImportState({
    this.mode = PersonaImportMode.link,
    this.phase = PersonaImportPhase.input,
    this.error,
    this.ready = true,
    this.learn = true,
    this.docCount = 0,
    this.candidates = const [],
    this.selected = const {},
    this.freeSlots = 0,
  });

  /// 체크한 것 중 새로 들어갈(이미 있지 않은) 수.
  int get selectedNew => [
    for (final i in selected)
      if (i < candidates.length && candidates[i].existingId == null) i,
  ].length;

  /// 자리가 없어 빠질 수.
  int get overflow => selectedNew > freeSlots ? selectedNew - freeSlots : 0;

  bool get busy =>
      phase == PersonaImportPhase.fetching ||
      phase == PersonaImportPhase.analyzing ||
      phase == PersonaImportPhase.saving;
}

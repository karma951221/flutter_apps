import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/chat/persona/import/persona_import_prompt.dart';
import '../../../../domain/chat/persona/import/persona_importer.dart';
import '../../../../domain/chat/persona/import/persona_source.dart';
import '../../../../domain/chat/persona/persona_settings.dart';
import '../../../../domain/chat/persona/persona_trait.dart';
import 'persona_import_state.dart';

/// 글에서 가져오기(설계 2026-12-19 import). 받기 → 뽑기 → 고르기 → 저장.
class PersonaImportCubit extends Cubit<PersonaImportState> {
  PersonaImportCubit(this._fetcher, this._importer, this._settings)
    : super(PersonaImportState(learn: _settings.learn));

  final PersonaSourceFetcher _fetcher;
  final PersonaImporter _importer;
  final PersonaSettings _settings;

  /// 취소 · 새 시작마다 늘린다 — 늦게 온 결과를 버린다.
  int _generation = 0;

  /// 기본 체크 분류 — 지시문에 가까운 답 방식 · 피하기는 사용자가 켠다(설계 §3).
  static const checkedByDefault = {
    PersonaCategory.taste,
    PersonaCategory.decision,
  };

  Future<void> load() async {
    final ready = await _importer.ready();
    if (!isClosed) emit(state.copyWith(ready: ready, learn: _settings.learn));
  }

  /// 첫 전송 확인을 받아야 하나.
  bool get needsConsent => !_settings.importConsented;

  Future<void> consent() => _settings.setImportConsented();

  void setMode(PersonaImportMode mode) {
    if (state.busy) return;
    emit(state.copyWith(mode: mode, error: null));
  }

  /// [input] 은 링크 또는 붙여 넣은 글.
  Future<void> start(String input) async {
    if (state.busy) return;
    final generation = ++_generation;
    var docs = <SourceDoc>[];
    if (state.mode == PersonaImportMode.link) {
      final url = parseSourceUrl(input);
      if (url == null) {
        emit(state.copyWith(error: PersonaImportError.invalidUrl));
        return;
      }
      emit(state.copyWith(phase: PersonaImportPhase.fetching, error: null));
      try {
        docs = await _fetcher.fetch(url);
      } on PersonaFetchException catch (e) {
        if (_stale(generation)) return;
        emit(
          state.copyWith(
            phase: PersonaImportPhase.input,
            error: _fetchError(e.failure),
          ),
        );
        return;
      } on Object {
        if (_stale(generation)) return;
        emit(
          state.copyWith(
            phase: PersonaImportPhase.input,
            error: PersonaImportError.unreachable,
          ),
        );
        return;
      }
    } else {
      final text = input.trim();
      if (text.isEmpty) return;
      docs = [SourceDoc(title: '', text: text)];
    }
    if (_stale(generation)) return;
    docs = clampSourceDocs(docs);
    if (docs.isEmpty) {
      emit(
        state.copyWith(
          phase: PersonaImportPhase.input,
          error: PersonaImportError.empty,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        phase: PersonaImportPhase.analyzing,
        docCount: docs.length,
        error: null,
      ),
    );
    final result = await _importer.suggest(docs);
    if (_stale(generation)) return;
    switch (result) {
      case PersonaSuggestCandidates(:final candidates):
        final free = await _importer.freeSlots();
        if (_stale(generation)) return;
        emit(
          state.copyWith(
            phase: PersonaImportPhase.review,
            candidates: candidates,
            selected: {
              for (var i = 0; i < candidates.length; i++)
                if (checkedByDefault.contains(candidates[i].category)) i,
            },
            freeSlots: free,
          ),
        );
      case PersonaSuggestNotReady():
        _fail(PersonaImportError.notReady, ready: false);
      case PersonaSuggestInvalidKey():
        _fail(PersonaImportError.invalidKey);
      case PersonaSuggestFailed():
        _fail(PersonaImportError.aiFailed);
    }
  }

  bool _stale(int generation) => isClosed || generation != _generation;

  void _fail(PersonaImportError error, {bool? ready}) => emit(
    state.copyWith(
      phase: PersonaImportPhase.input,
      error: error,
      ready: ready ?? state.ready,
    ),
  );

  static PersonaImportError _fetchError(PersonaFetchFailure f) => switch (f) {
    PersonaFetchFailure.invalidUrl => PersonaImportError.invalidUrl,
    PersonaFetchFailure.unreachable => PersonaImportError.unreachable,
    PersonaFetchFailure.notFound => PersonaImportError.notFound,
    PersonaFetchFailure.unsupported => PersonaImportError.unsupported,
    PersonaFetchFailure.empty => PersonaImportError.empty,
  };

  /// 받기 · 뽑기를 그만둔다. 결과는 버린다(이미 간 요청은 사용량에 남는다).
  void cancel() {
    if (state.phase != PersonaImportPhase.fetching &&
        state.phase != PersonaImportPhase.analyzing) {
      return;
    }
    _generation++;
    emit(state.copyWith(phase: PersonaImportPhase.input, error: null));
  }

  /// 후보에서 입력으로 돌아간다.
  void back() {
    if (state.busy) return;
    emit(
      state.copyWith(
        phase: PersonaImportPhase.input,
        candidates: const [],
        selected: const {},
        error: null,
      ),
    );
  }

  void toggle(int index) {
    if (state.phase != PersonaImportPhase.review) return;
    final next = {...state.selected};
    if (!next.remove(index)) next.add(index);
    emit(state.copyWith(selected: next, error: null));
  }

  /// 체크한 후보를 저장한다. 실패면 null(화면에 오류 배너).
  Future<PersonaImportSaved?> save() async {
    if (state.phase != PersonaImportPhase.review || state.selected.isEmpty) {
      return null;
    }
    final chosen = <PersonaCandidate>[
      for (var i = 0; i < state.candidates.length; i++)
        if (state.selected.contains(i)) state.candidates[i],
    ];
    emit(state.copyWith(phase: PersonaImportPhase.saving, error: null));
    try {
      final saved = await _importer.save(chosen);
      if (!isClosed) emit(state.copyWith(phase: PersonaImportPhase.review));
      return saved;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            phase: PersonaImportPhase.review,
            error: PersonaImportError.saveFailed,
          ),
        );
      }
      return null;
    }
  }
}

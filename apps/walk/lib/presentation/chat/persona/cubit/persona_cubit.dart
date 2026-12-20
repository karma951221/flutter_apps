import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/chat/persona/persona_learner.dart';
import '../../../../domain/chat/persona/persona_repository.dart';
import '../../../../domain/chat/persona/persona_settings.dart';
import '../../../../domain/chat/persona/persona_trait.dart';
import 'persona_state.dart';

/// "AI가 아는 나" 화면(설계 2026-12-19 §3.3). 보고 · 지우고 · 스위치만 — 쓰기는 없다.
class PersonaCubit extends Cubit<PersonaState> {
  PersonaCubit(this._repository, this._settings, this._learner, this._clock)
    : super(PersonaState(learn: _settings.learn, now: _clock.now()));

  final PersonaRepository _repository;
  final PersonaSettings _settings;
  final PersonaLearner _learner;
  final Clock _clock;
  StreamSubscription<List<PersonaTrait>>? _sub;

  void load() {
    _sub ??= _repository.watchAll().listen(
      (traits) {
        if (isClosed) return;
        final now = _clock.now();
        emit(
          state.copyWith(
            loading: false,
            now: now,
            // 사라질 항목(effective 0 이하)은 보이지 않는다 — 다음 배우기에서 지운다.
            traits: [
              for (final t in traits)
                if (t.effectiveStrength(now) > 0) t,
            ],
          ),
        );
      },
      onError: (Object _) {
        if (!isClosed) emit(state.copyWith(loading: false));
      },
    );
  }

  Future<void> setLearn(bool value) async {
    emit(state.copyWith(learn: value));
    try {
      await _learner.setEnabled(value);
    } on Object {
      if (!isClosed) emit(state.copyWith(learn: _settings.learn));
      rethrow;
    }
  }

  /// 항목을 지우고 지운 글로 기억한다(다시 배우지 않는다).
  Future<void> delete(PersonaTrait trait) async {
    await _repository.delete(trait.id);
    await _settings.forget(trait.text);
  }

  /// [delete] 되돌리기.
  Future<void> undoDelete(PersonaTrait trait) async {
    await _repository.restore(trait);
    await _settings.unforget(trait.text);
  }

  /// 모두 지우기 — 지운 글 목록에는 넣지 않는다(다시 배울 수 있다).
  Future<void> deleteAll() => _repository.deleteAll();

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}

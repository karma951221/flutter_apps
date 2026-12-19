import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/day_recap/day_recap_prompt.dart';
import '../../domain/day_recap/day_recap_rule.dart';
import '../../domain/day_recap/day_recapper.dart';
import '../../domain/life_review/life_ai.dart';
import 'day_recap_state.dart';

/// 초안 만들기의 결과 — 작성 화면에 넣을 [body]. 모델이 실패했으면 [error] 와 함께 사용자가 적은 글.
typedef RecapDraftOutcome = ({String body, LifeAiError? error});

/// 하루 되짚기 화면. 잠금 게이트 **바깥**(라우트 scope)에 두어 잠겼다 풀려도 적은 답이 남는다.
class DayRecapCubit extends Cubit<DayRecapState> {
  DayRecapCubit(this._recapper, Clock clock, {this.locale})
    : super(DayRecapState(day: DayRecapRule.targetDay(clock.now())));

  final DayRecapper _recapper;
  final String? locale;

  Future<void> start() async {
    final facts = await _recapper.facts(state.day);
    final ai = await _recapper.availability();
    if (isClosed) return;
    emit(state.copyWith(loading: false, facts: facts, ai: ai));
    if (ai is LifeAiReady) await _ask();
  }

  /// 첫 사용 동의 — 보낸 뒤 질문을 받는다.
  Future<void> consent() async {
    final ai = state.ai;
    if (ai is! LifeAiConsentNeeded) return;
    await _recapper.consent(ai);
    if (isClosed) return;
    emit(state.copyWith(ai: LifeAiAvailability.ready(ai.vendor)));
    await _ask();
  }

  /// 질문을 다시 받는다(실패 뒤 [다시 시도]).
  Future<void> retryQuestions() => _ask();

  Future<void> _ask() async {
    final facts = state.facts;
    if (facts == null || state.asking) return;
    emit(state.copyWith(asking: true, questionsError: null));
    final result = await _recapper.questions(facts, locale: locale);
    if (isClosed) return;
    emit(
      state.copyWith(
        asking: false,
        questions: result.questions,
        questionsError: result.error,
        answers: const {},
        skipped: const {},
      ),
    );
  }

  void answer(int index, String text) {
    emit(
      state.copyWith(
        answers: {...state.answers, index: text},
        skipped: {...state.skipped}..remove(index),
      ),
    );
  }

  void skip(int index) {
    emit(
      state.copyWith(
        skipped: {...state.skipped, index},
        answers: {...state.answers}..remove(index),
      ),
    );
  }

  void setExtra(String text) => emit(state.copyWith(extra: text));

  List<RecapAnswer> get _answers => [
    for (var i = 0; i < state.questions.length; i++)
      RecapAnswer(
        question: state.questions[i].text,
        answer: state.skipped.contains(i) ? '' : state.answers[i] ?? '',
      ),
  ];

  /// 초안을 만든다. 모델을 쓸 수 없거나 실패하면 사용자가 적은 글을 그대로 낸다.
  Future<RecapDraftOutcome> makeDraft() async {
    final facts = state.facts;
    final answers = _answers;
    final fallback = DayRecapPrompt.fallbackBody(answers, state.extra);
    if (facts == null || !state.aiReady) {
      return (body: fallback, error: null);
    }
    emit(state.copyWith(drafting: true));
    final result = await _recapper.draft(
      facts,
      answers,
      state.extra,
      locale: locale,
    );
    if (!isClosed) emit(state.copyWith(drafting: false));
    return switch (result) {
      LifeAiText(:final text) => (body: text, error: null),
      LifeAiFailed(:final error) => (body: fallback, error: error),
    };
  }
}

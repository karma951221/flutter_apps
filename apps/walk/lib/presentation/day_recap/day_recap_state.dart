import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/day_recap/day_recap_prompt.dart';
import '../../domain/life_review/life_ai.dart';
import '../../domain/life_review/life_facts.dart';

part 'day_recap_state.freezed.dart';

/// 하루 되짚기 화면 상태. 답 글을 담으므로 생성 toString 을 끈다.
@Freezed(toStringOverride: false)
class DayRecapState with _$DayRecapState {
  /// 되짚을 날(0시).
  @override
  final DateTime day;

  /// 하루 사실을 모으는 중.
  @override
  final bool loading;

  @override
  final LifeFacts? facts;

  /// 키 · 동의. 아직 모르면 null.
  @override
  final LifeAiAvailability? ai;

  /// 질문을 받는 중.
  @override
  final bool asking;

  @override
  final List<RecapQuestion> questions;

  /// 질문 요청이 실패했다 — 질문 자리에 '한 줄 더' 만 남는다.
  @override
  final LifeAiError? questionsError;

  /// 질문 순번 → 답.
  @override
  final Map<int, String> answers;

  /// 건너뛴 질문 순번.
  @override
  final Set<int> skipped;

  @override
  final String extra;

  /// 초안을 쓰는 중.
  @override
  final bool drafting;

  const DayRecapState({
    required this.day,
    this.loading = true,
    this.facts,
    this.ai,
    this.asking = false,
    this.questions = const [],
    this.questionsError,
    this.answers = const {},
    this.skipped = const {},
    this.extra = '',
    this.drafting = false,
  });

  bool get aiReady => ai is LifeAiReady;

  @override
  String toString() =>
      'DayRecapState(loading: $loading, asking: $asking, '
      'questions: ${questions.length}, drafting: $drafting)';
}

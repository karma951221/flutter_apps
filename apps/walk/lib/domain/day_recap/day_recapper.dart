import 'package:injectable/injectable.dart';

import '../chat/chat_usage_log.dart';
import '../diary/repository/diary_preferences.dart';
import '../life_review/life_ai.dart';
import '../life_review/life_facts.dart';
import '../life_review/life_facts_reader.dart';
import 'day_recap_prompt.dart';

/// 하루 되짚기(스펙 2026-11-24 §9): 하루 사실을 모으고, 빈 곳을 묻고, 답으로 일기 초안을 쓴다.
///
/// 질문 · 초안 모두 초안 모델([LifeAiTier.draft]) 한 번씩. 답과 질문은 저장하지 않는다 — 초안이 작성 화면에
/// 들어가고 저장은 기존 경로가 한다. **던지지 않는다.**
@lazySingleton
class DayRecapper {
  DayRecapper(this._reader, this._ai, this._prefs);

  final LifeFactsReader _reader;
  final LifeAi _ai;
  final DiaryPreferences _prefs;

  static const questionsMaxTokens = 400;
  static const draftMaxTokens = 700;

  Future<LifeFacts> facts(DateTime day) => _reader.read(day, day);

  Future<LifeAiAvailability> availability() => _ai.availability();

  Future<void> consent(LifeAiConsentNeeded need) => _ai.consent(need.vendor);

  /// 질문 최대 3개. 사실이 없으면 묻지 않는다(빈 목록, 비용 없음).
  Future<({List<RecapQuestion> questions, LifeAiError? error})> questions(
    LifeFacts facts, {
    String? locale,
  }) async {
    final lines = DayRecapPrompt.facts(facts);
    if (lines.isEmpty) return (questions: const <RecapQuestion>[], error: null);
    final result = await _ai.complete(
      system: DayRecapPrompt.questionsSystem(locale),
      user: DayRecapPrompt.questionsUser(facts.from, lines),
      maxOutputTokens: questionsMaxTokens,
      purpose: ChatUsagePurpose.dayRecap,
    );
    return switch (result) {
      LifeAiText(:final text) => switch (DayRecapPrompt.parseQuestions(
        text,
        lines.length,
      )) {
        final parsed? => (questions: parsed, error: null),
        null => (
          questions: const <RecapQuestion>[],
          error: LifeAiError.unusable,
        ),
      },
      LifeAiFailed(:final error) => (
        questions: const <RecapQuestion>[],
        error: error,
      ),
    };
  }

  /// 초안 글. 실패하면 [LifeAiFailed] — 부르는 쪽이 [DayRecapPrompt.fallbackBody] 로 잇는다.
  Future<LifeAiResult> draft(
    LifeFacts facts,
    List<RecapAnswer> answers,
    String extra, {
    String? locale,
  }) => _ai.complete(
    system: DayRecapPrompt.draftSystem(
      style: _prefs.draftStyle,
      locale: locale,
    ),
    user: DayRecapPrompt.draftUser(
      facts.from,
      DayRecapPrompt.facts(facts),
      answers,
      extra,
    ),
    maxOutputTokens: draftMaxTokens,
    purpose: ChatUsagePurpose.dayRecap,
  );
}

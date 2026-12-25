import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../chat/chat_usage_log.dart';
import '../life_review/life_ai.dart';
import '../life_review/life_facts.dart';
import '../life_review/life_facts_reader.dart';
import 'period_review.dart';
import 'review_period.dart';
import 'review_prompt.dart';
import 'review_stats.dart';
import 'review_store.dart';

part 'review_writer.freezed.dart';

/// 한 기간의 숫자(이번 · 지난 기간)와 사실.
final class ReviewData {
  const ReviewData({
    required this.facts,
    required this.stats,
    required this.previous,
  });

  final LifeFacts facts;
  final ReviewStats stats;

  /// 지난 기간 숫자 — 비교 한 줄에 쓴다.
  final ReviewStats previous;
}

/// 글 만들기 결과.
@freezed
sealed class ReviewWriteResult with _$ReviewWriteResult {
  const factory ReviewWriteResult.written(PeriodReview review) = ReviewWritten;

  /// 기록이 적어 글을 만들지 않았다(비용 없음).
  const factory ReviewWriteResult.tooLittle() = ReviewTooLittle;

  const factory ReviewWriteResult.failed(LifeAiError error) = ReviewFailed;
}

/// 주간 · 월간 돌아보기(후보 문서 §5-3 · §10). 숫자는 앱이 세고 글만 모델(물어보기에서 고른 모델)이 쓴다.
///
/// 저절로 만들기([runAuto])는 앱이 앞에 있고 일기 잠금이 풀렸을 때(일기 피드가 보일 때) 하루 한 번만 시도하고,
/// 놓친 기간은 주 4개 · 달 1개까지만 거슬러 만든다. **던지지 않는다.**
@lazySingleton
class ReviewWriter {
  ReviewWriter(this._reader, this._ai, this._store, this._clock);

  final LifeFactsReader _reader;
  final LifeAi _ai;
  final ReviewStore _store;
  final Clock _clock;

  /// 글 1,200 + 생각 몫 1,024. 고른 Claude 가 생각을 끌 수 없는 모델(Sonnet 5.6 등)이면
  /// 생각이 이 상한을 나눠 쓴다(공식 이전 가이드의 권장 여유).
  static const maxOutputTokens = 1200 + 1024;

  /// 저절로 만들 때 거슬러 가는 기간 수.
  static const autoBackfill = {ReviewKind.week: 4, ReviewKind.month: 1};

  ReviewStore get store => _store;

  Future<LifeAiAvailability> availability() => _ai.availability();

  Future<void> consent(LifeAiConsentNeeded need) => _ai.consent(need.vendor);

  Future<ReviewData> load(ReviewPeriod period) async {
    final facts = await _reader.read(period.start, period.end);
    final prev = period.previous;
    final prevFacts = await _reader.read(prev.start, prev.end);
    return ReviewData(
      facts: facts,
      stats: ReviewStats.of(period, facts),
      previous: ReviewStats.of(prev, prevFacts),
    );
  }

  /// [data] 로 글을 만들어 저장한다. 같은 기간 글이 있으면 바꿔 넣는다.
  Future<ReviewWriteResult> write(ReviewData data, {String? locale}) async {
    final stats = data.stats;
    if (!stats.enoughForText) return const ReviewWriteResult.tooLittle();
    final sent = ReviewPrompt.pick(data.facts.entries);
    final model = _ai.modelFor(LifeAiTier.quality) ?? '';
    final result = await _ai.complete(
      system: ReviewPrompt.system(stats.period.kind, locale),
      user: ReviewPrompt.user(stats, sent),
      maxOutputTokens: maxOutputTokens,
      purpose: ChatUsagePurpose.periodReview,
      tier: LifeAiTier.quality,
    );
    switch (result) {
      case LifeAiFailed(:final error):
        return ReviewWriteResult.failed(error);
      case LifeAiText(:final text):
        final review = ReviewPrompt.parse(
          text,
          stats: stats,
          sent: sent,
          model: model,
          now: _clock.now(),
        );
        if (review == null) {
          return const ReviewWriteResult.failed(LifeAiError.unusable);
        }
        try {
          await _store.save(review);
        } catch (_) {
          return const ReviewWriteResult.failed(LifeAiError.unusable);
        }
        return ReviewWriteResult.written(review);
    }
  }

  /// 저절로 만들기. 켠 단위만, 끝난 기간 중 글이 없는 것을 오래된 순으로. 만든 수를 돌려준다.
  ///
  /// 키 · 동의가 없으면 시도한 날로 치지 않는다(설정한 날 바로 돈다). 키 거부 · 크레딧 부족이면 거기서 멈춘다.
  Future<int> runAuto({String? locale}) async {
    try {
      final kinds = [
        for (final k in ReviewKind.values)
          if (_store.autoOn(k)) k,
      ];
      if (kinds.isEmpty) return 0;
      final now = _clock.now();
      final today = DateTime(now.year, now.month, now.day);
      if (_store.lastAutoAttempt == today) return 0;
      if (await _ai.availability() is! LifeAiReady) return 0;
      await _store.setLastAutoAttempt(today);

      var made = 0;
      for (final kind in kinds) {
        final due = ReviewPeriod.recentEnded(
          kind,
          now,
          count: autoBackfill[kind]!,
        ).reversed.where((p) => _store.find(p) == null);
        for (final period in due) {
          final data = await load(period);
          final result = await write(data, locale: locale);
          switch (result) {
            case ReviewWritten():
              made++;
            case ReviewTooLittle():
              break;
            case ReviewFailed(:final error):
              if (error == LifeAiError.invalidKey ||
                  error == LifeAiError.quota ||
                  error == LifeAiError.unavailable) {
                return made;
              }
          }
        }
      }
      return made;
    } catch (_) {
      return 0;
    }
  }

  /// 피드 카드에 보일 글 — 저장된 것 중 가장 최근 기간이고 아직 열어 보지 않은 것.
  PeriodReview? unseenLatest() {
    try {
      final now = _clock.now();
      final recent = {
        for (final k in ReviewKind.values)
          ReviewPeriod.recentEnded(k, now).single,
      };
      for (final r in _store.all()) {
        if (recent.contains(r.period) && !_store.seen(r.period)) return r;
      }
    } catch (_) {}
    return null;
  }
}

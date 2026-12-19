import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/life_review/life_ai.dart';
import '../../domain/period_review/period_review.dart';
import '../../domain/period_review/review_period.dart';
import '../../domain/period_review/review_writer.dart';

part 'review_detail_state.freezed.dart';

/// 돌아보기 한 편 화면.
@Freezed(toStringOverride: false)
class ReviewDetailState with _$ReviewDetailState {
  @override
  final ReviewPeriod period;
  @override
  final bool loading;

  /// 숫자 · 사실(열 때마다 다시 센다).
  @override
  final ReviewData? data;

  /// 저장된 글.
  @override
  final PeriodReview? review;
  @override
  final LifeAiAvailability? ai;
  @override
  final bool writing;
  @override
  final LifeAiError? error;

  /// 기록이 적어 글을 만들지 않는다.
  @override
  final bool tooLittle;

  const ReviewDetailState({
    required this.period,
    this.loading = true,
    this.data,
    this.review,
    this.ai,
    this.writing = false,
    this.error,
    this.tooLittle = false,
  });

  @override
  String toString() =>
      'ReviewDetailState(${period.key}, loading: $loading, '
      'review: ${review != null}, writing: $writing, error: $error)';
}

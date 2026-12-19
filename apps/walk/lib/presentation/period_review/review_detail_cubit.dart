import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/life_review/life_ai.dart';
import '../../domain/period_review/review_period.dart';
import '../../domain/period_review/review_writer.dart';
import 'review_detail_state.dart';

class ReviewDetailCubit extends Cubit<ReviewDetailState> {
  ReviewDetailCubit(this._writer, ReviewPeriod period, {this.locale})
    : super(ReviewDetailState(period: period));

  final ReviewWriter _writer;
  final String? locale;

  Future<void> start() async {
    final period = state.period;
    final review = _writer.store.find(period);
    if (review != null) await _writer.store.markSeen(period);
    final data = await _writer.load(period);
    final ai = await _writer.availability();
    if (isClosed) return;
    emit(
      state.copyWith(
        loading: false,
        data: data,
        review: review,
        ai: ai,
        tooLittle: !data.stats.enoughForText,
      ),
    );
  }

  Future<void> consent() async {
    final ai = state.ai;
    if (ai is! LifeAiConsentNeeded) return;
    await _writer.consent(ai);
    if (isClosed) return;
    emit(state.copyWith(ai: LifeAiAvailability.ready(ai.vendor)));
  }

  /// 글을 만든다(있으면 다시 쓴다).
  Future<void> write() async {
    final data = state.data;
    if (data == null || state.writing || state.ai is! LifeAiReady) return;
    emit(state.copyWith(writing: true, error: null));
    final result = await _writer.write(data, locale: locale);
    if (isClosed) return;
    switch (result) {
      case ReviewWritten(:final review):
        await _writer.store.markSeen(review.period);
        if (isClosed) return;
        emit(state.copyWith(writing: false, review: review));
      case ReviewTooLittle():
        emit(state.copyWith(writing: false, tooLittle: true));
      case ReviewFailed(:final error):
        emit(state.copyWith(writing: false, error: error));
    }
  }
}

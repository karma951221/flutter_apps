import 'period_review.dart';
import 'review_period.dart';

/// 돌아보기 글과 설정. 기기 안에만 둔다.
abstract interface class ReviewStore {
  /// 저장된 글, 기간 최신순.
  List<PeriodReview> all();

  PeriodReview? find(ReviewPeriod period);

  /// 같은 기간이면 바꿔 넣는다.
  Future<void> save(PeriodReview review);

  Future<void> delete(ReviewPeriod period);

  /// 저장 목록이 바뀔 때마다.
  Stream<void> get changes;

  /// 기간이 끝나면 저절로 만들기. 기본 false — 처음 켤 때 무엇을 보내는지 안내한다.
  bool autoOn(ReviewKind kind);
  Future<void> setAutoOn(ReviewKind kind, bool on);

  /// 피드 카드에서 열어 본 기간 키.
  bool seen(ReviewPeriod period);
  Future<void> markSeen(ReviewPeriod period);

  /// 저절로 만들기를 마지막으로 시도한 날(0시). 하루 한 번만 시도한다.
  DateTime? get lastAutoAttempt;
  Future<void> setLastAutoAttempt(DateTime day);
}

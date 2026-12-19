import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/period_review/prefs_review_store.dart';
import 'package:walk/domain/period_review/period_review.dart';
import 'package:walk/domain/period_review/review_period.dart';

PeriodReview _review(ReviewPeriod p, String headline) => PeriodReview(
  period: p,
  headline: headline,
  paragraphs: const [ReviewParagraph(text: 't')],
  model: 'm',
  createdAt: DateTime(2026, 12, 21),
);

void main() {
  late PrefsReviewStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = PrefsReviewStore(await SharedPreferences.getInstance());
  });

  test('저장 · 바꿔 넣기 · 최신순 · 지우기 · 바뀜 알림', () async {
    final w1 = ReviewPeriod.weekOf(DateTime(2026, 12, 7));
    final w2 = ReviewPeriod.weekOf(DateTime(2026, 12, 14));
    var changes = 0;
    final sub = store.changes.listen((_) => changes++);
    await store.save(_review(w1, 'a'));
    await store.save(_review(w2, 'b'));
    await store.save(_review(w1, 'a2'));
    expect(store.all().map((r) => r.headline), ['b', 'a2']);
    expect(store.find(w1)!.headline, 'a2');
    await store.delete(w2);
    expect(store.find(w2), isNull);
    await pumpEventQueue();
    expect(changes, 4);
    await sub.cancel();
  });

  test('자동 스위치 · 열어 봄 · 마지막 시도 날', () async {
    final w = ReviewPeriod.weekOf(DateTime(2026, 12, 14));
    expect(store.autoOn(ReviewKind.week), isFalse);
    await store.setAutoOn(ReviewKind.week, true);
    expect(store.autoOn(ReviewKind.week), isTrue);
    expect(store.autoOn(ReviewKind.month), isFalse);
    expect(store.seen(w), isFalse);
    await store.markSeen(w);
    expect(store.seen(w), isTrue);
    await store.setLastAutoAttempt(DateTime(2026, 12, 21));
    expect(store.lastAutoAttempt, DateTime(2026, 12, 21));
  });

  test('깨진 값이면 빈 목록', () async {
    SharedPreferences.setMockInitialValues({PrefsReviewStore.itemsKey: '{x'});
    store = PrefsReviewStore(await SharedPreferences.getInstance());
    expect(store.all(), isEmpty);
  });
}

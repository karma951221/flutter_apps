import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/period_review/prefs_review_store.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/life_review/life_ai.dart';
import 'package:walk/domain/life_review/life_facts.dart';
import 'package:walk/domain/life_review/life_facts_reader.dart';
import 'package:walk/domain/period_review/review_period.dart';
import 'package:walk/domain/period_review/review_writer.dart';

import '../../support/diary_fixtures.dart';
import '../../support/life_facts_fixtures.dart';

class _MockReader extends Mock implements LifeFactsReader {}

class _MockAi extends Mock implements LifeAi {}

const _answer =
    '{"headline":"한 주","paragraphs":[{"text":"글","entry_ids":["e1"]}],"question":null}';

/// 2026-12-21(월) 10시 — 지난주는 12-14 ~ 12-20, 지난달은 11월.
final _now = DateTime(2026, 12, 21, 10);

void main() {
  late _MockReader reader;
  late _MockAi ai;
  late PrefsReviewStore store;
  late MutableClock clock;

  LifeFacts rich(DateTime from, DateTime to) => LifeFacts(
    from: from,
    to: to,
    entries: [
      lifeEntry('a', from.add(const Duration(hours: 20)), body: '하나'),
      lifeEntry('b', from.add(const Duration(hours: 44)), body: '둘'),
    ],
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = PrefsReviewStore(await SharedPreferences.getInstance());
    reader = _MockReader();
    ai = _MockAi();
    clock = MutableClock(_now);
    when(() => reader.read(any(), any())).thenAnswer(
      (inv) async => rich(
        inv.positionalArguments[0] as DateTime,
        inv.positionalArguments[1] as DateTime,
      ),
    );
    when(() => ai.availability()).thenAnswer(
      (_) async => const LifeAiAvailability.ready(ChatVendor.anthropic),
    );
    when(() => ai.modelFor(LifeAiTier.quality)).thenReturn('claude-sonnet-x');
    when(
      () => ai.complete(
        system: any(named: 'system'),
        user: any(named: 'user'),
        maxOutputTokens: any(named: 'maxOutputTokens'),
        purpose: any(named: 'purpose'),
        tier: any(named: 'tier'),
      ),
    ).thenAnswer((_) async => const LifeAiResult.text(_answer));
  });

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(ChatUsagePurpose.periodReview);
    registerFallbackValue(LifeAiTier.quality);
  });

  ReviewWriter writer() => ReviewWriter(reader, ai, store, clock);

  test('write — 고른 모델로 글을 만들고 근거 id 를 실제 id 로 저장한다', () async {
    final w = writer();
    final period = ReviewPeriod.weekOf(DateTime(2026, 12, 14));
    final result = await w.write(await w.load(period), locale: 'ko');
    final review = (result as ReviewWritten).review;
    expect(review.model, 'claude-sonnet-x');
    expect(review.paragraphs.single.entryIds, ['a']);
    expect(store.find(period), isNotNull);
    verify(
      () => ai.complete(
        system: any(named: 'system'),
        user: any(named: 'user'),
        maxOutputTokens: ReviewWriter.maxOutputTokens,
        purpose: ChatUsagePurpose.periodReview,
        tier: LifeAiTier.quality,
      ),
    ).called(1);
  });

  test('기록이 적으면 부르지 않는다', () async {
    when(() => reader.read(any(), any())).thenAnswer(
      (inv) async => LifeFacts(
        from: inv.positionalArguments[0] as DateTime,
        to: inv.positionalArguments[1] as DateTime,
      ),
    );
    final w = writer();
    final data = await w.load(ReviewPeriod.weekOf(DateTime(2026, 12, 14)));
    expect(await w.write(data), const ReviewWriteResult.tooLittle());
    verifyNever(
      () => ai.complete(
        system: any(named: 'system'),
        user: any(named: 'user'),
        maxOutputTokens: any(named: 'maxOutputTokens'),
        purpose: any(named: 'purpose'),
        tier: any(named: 'tier'),
      ),
    );
  });

  group('runAuto', () {
    test('꺼져 있으면 아무것도 하지 않는다', () async {
      expect(await writer().runAuto(), 0);
      verifyNever(() => reader.read(any(), any()));
    });

    test('주 4개 · 달 1개를 오래된 순으로, 하루 한 번만', () async {
      await store.setAutoOn(ReviewKind.week, true);
      await store.setAutoOn(ReviewKind.month, true);
      final w = writer();
      expect(await w.runAuto(), 5);
      expect(store.all().map((r) => r.key), [
        'week:2026-12-14',
        'week:2026-12-07',
        'week:2026-11-30',
        'week:2026-11-23',
        'month:2026-11-01',
      ]);
      expect(await w.runAuto(), 0);
      clock.advance(const Duration(days: 1));
      expect(await w.runAuto(), 0); // 새 날이지만 만들 것이 없다
    });

    test('키 · 동의가 없으면 시도한 날로 치지 않는다', () async {
      await store.setAutoOn(ReviewKind.week, true);
      when(
        () => ai.availability(),
      ).thenAnswer((_) async => const LifeAiAvailability.unavailable());
      expect(await writer().runAuto(), 0);
      expect(store.lastAutoAttempt, isNull);
    });

    test('키 거부면 거기서 멈춘다', () async {
      await store.setAutoOn(ReviewKind.week, true);
      when(
        () => ai.complete(
          system: any(named: 'system'),
          user: any(named: 'user'),
          maxOutputTokens: any(named: 'maxOutputTokens'),
          purpose: any(named: 'purpose'),
          tier: any(named: 'tier'),
        ),
      ).thenAnswer(
        (_) async => const LifeAiResult.failed(LifeAiError.invalidKey),
      );
      expect(await writer().runAuto(), 0);
      verify(
        () => ai.complete(
          system: any(named: 'system'),
          user: any(named: 'user'),
          maxOutputTokens: any(named: 'maxOutputTokens'),
          purpose: any(named: 'purpose'),
          tier: any(named: 'tier'),
        ),
      ).called(1);
    });
  });

  test('unseenLatest — 지난주 · 지난달 글 중 열어 보지 않은 것', () async {
    final w = writer();
    final last = ReviewPeriod.weekOf(DateTime(2026, 12, 14));
    final older = ReviewPeriod.weekOf(DateTime(2026, 12, 7));
    await w.write(await w.load(older));
    expect(w.unseenLatest(), isNull);
    await w.write(await w.load(last));
    expect(w.unseenLatest()!.period, last);
    await store.markSeen(last);
    expect(w.unseenLatest(), isNull);
  });
}

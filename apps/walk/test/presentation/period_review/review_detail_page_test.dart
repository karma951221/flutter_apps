import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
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
import 'package:walk/domain/walk/entity/daily_activity.dart';
import 'package:walk/presentation/period_review/review_detail_cubit.dart';
import 'package:walk/presentation/period_review/review_detail_page.dart';

import '../../support/diary_fixtures.dart';
import '../../support/life_facts_fixtures.dart';

class _MockReader extends Mock implements LifeFactsReader {}

class _MockAi extends Mock implements LifeAi {}

final _now = DateTime(2026, 12, 21, 10);
final _week = ReviewPeriod.weekOf(DateTime(2026, 12, 14));

void main() {
  late ReviewWriter writer;
  late _MockAi ai;
  late PrefsReviewStore store;

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(ChatUsagePurpose.periodReview);
    registerFallbackValue(LifeAiTier.quality);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = PrefsReviewStore(await SharedPreferences.getInstance());
    final reader = _MockReader();
    ai = _MockAi();
    when(() => reader.read(any(), any())).thenAnswer((inv) async {
      final from = inv.positionalArguments[0] as DateTime;
      return LifeFacts(
        from: from,
        to: inv.positionalArguments[1] as DateTime,
        steps: [DailyActivity(date: from, steps: 8000)],
        stepGoal: 6000,
        stays: [
          StayFact(
            start: from.add(const Duration(hours: 9)),
            end: from.add(const Duration(hours: 18)),
            place: '회사',
          ),
        ],
        entries: [
          lifeEntry('a', from.add(const Duration(hours: 21)), body: '하나'),
          lifeEntry('b', from.add(const Duration(hours: 45)), body: '둘'),
        ],
        locationOn: true,
        stepsOn: true,
      );
    });
    when(() => ai.availability()).thenAnswer(
      (_) async => const LifeAiAvailability.ready(ChatVendor.anthropic),
    );
    when(() => ai.modelFor(any())).thenReturn('claude-sonnet-x');
    when(
      () => ai.complete(
        system: any(named: 'system'),
        user: any(named: 'user'),
        maxOutputTokens: any(named: 'maxOutputTokens'),
        purpose: any(named: 'purpose'),
        tier: any(named: 'tier'),
      ),
    ).thenAnswer(
      (_) async => const LifeAiResult.text(
        '{"headline":"차분한 한 주","paragraphs":[{"text":"회사와 집을 오갔다.",'
        '"entry_ids":["e1"]}],"question":"다음 주엔 산책을?"}',
      ),
    );
    writer = ReviewWriter(reader, ai, store, MutableClock(_now));
    getIt.registerSingleton<Clock>(MutableClock(_now));
  });

  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider(
            create: (_) =>
                ReviewDetailCubit(writer, _week, locale: 'ko')..start(),
            child: const ReviewDetailPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('숫자를 보이고, 글 만들기 → 글 · 근거 칩 · 질문', (tester) async {
    await pump(tester);
    expect(find.text('12월 14일 – 12월 20일'), findsOneWidget);
    expect(find.text('하루 평균 8,000걸음'), findsOneWidget);
    expect(find.text('회사'), findsOneWidget);
    expect(find.text('일기 2편'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('review-write')), 200);
    await tester.tap(find.byKey(const Key('review-write')));
    await tester.pumpAndSettle();
    expect(find.text('차분한 한 주'), findsOneWidget);
    expect(find.byKey(const Key('review-chip-a')), findsOneWidget);
    expect(find.text('다음 주엔 산책을?'), findsOneWidget);
    expect(find.text('다시 쓰기'), findsOneWidget);
    expect(store.seen(_week), isTrue);
  });

  testWidgets('실패하면 경고 띠와 다시 시도', (tester) async {
    when(
      () => ai.complete(
        system: any(named: 'system'),
        user: any(named: 'user'),
        maxOutputTokens: any(named: 'maxOutputTokens'),
        purpose: any(named: 'purpose'),
        tier: any(named: 'tier'),
      ),
    ).thenAnswer((_) async => const LifeAiResult.failed(LifeAiError.network));
    await pump(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('review-write')), 200);
    await tester.tap(find.byKey(const Key('review-write')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('review-failed')), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  testWidgets('360dp · 글자 1.6배에서 넘치지 않는다', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.6),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider(
            create: (_) =>
                ReviewDetailCubit(writer, _week, locale: 'ko')..start(),
            child: const ReviewDetailPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

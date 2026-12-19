import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/day_recap/day_recap_prompt.dart';
import 'package:walk/domain/day_recap/day_recapper.dart';
import 'package:walk/domain/life_review/life_ai.dart';
import 'package:walk/domain/life_review/life_facts.dart';
import 'package:walk/domain/walk/entity/daily_activity.dart';
import 'package:walk/presentation/day_recap/day_recap_cubit.dart';
import 'package:walk/presentation/day_recap/day_recap_page.dart';

import '../../support/diary_fixtures.dart';

class _MockRecapper extends Mock implements DayRecapper {}

final _now = DateTime(2026, 12, 19, 21);
final _day = DateTime(2026, 12, 19);

void main() {
  late _MockRecapper recapper;

  setUpAll(() {
    registerFallbackValue(LifeFacts(from: _day, to: _day));
    registerFallbackValue(const LifeAiConsentNeeded(ChatVendor.anthropic));
  });

  setUp(() {
    recapper = _MockRecapper();
    getIt.registerSingleton<Clock>(MutableClock(_now));
    when(() => recapper.facts(any())).thenAnswer(
      (_) async => LifeFacts(
        from: _day,
        to: _day,
        stays: [
          StayFact(
            start: DateTime(2026, 12, 19, 12, 10),
            end: DateTime(2026, 12, 19, 12, 50),
            place: '역삼동 테헤란로',
          ),
        ],
        wakes: [
          WakeFact(
            at: DateTime(2026, 12, 19, 7),
            rangAt: DateTime(2026, 12, 19, 7),
            snoozes: 2,
          ),
        ],
        steps: [DailyActivity(date: _day, steps: 8120)],
        stepGoal: 8000,
        locationOn: true,
        stepsOn: true,
      ),
    );
    when(
      () => recapper.questions(any(), locale: any(named: 'locale')),
    ).thenAnswer(
      (_) async => (
        questions: const [RecapQuestion(about: 2, text: '점심에 누구랑?')],
        error: null,
      ),
    );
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
                DayRecapCubit(recapper, MutableClock(_now), locale: 'ko')
                  ..start(),
            child: const DayRecapPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('타임라인 · 질문을 보이고 건너뛰면 답 칸이 사라진다', (tester) async {
    when(() => recapper.availability()).thenAnswer(
      (_) async => const LifeAiAvailability.ready(ChatVendor.anthropic),
    );
    await pump(tester);

    expect(find.text('오늘 되짚기'), findsOneWidget);
    expect(find.text('07:00 기상'), findsOneWidget);
    expect(find.text('스누즈 2번'), findsOneWidget);
    expect(find.text('역삼동 테헤란로'), findsOneWidget);
    expect(find.text('12:10–12:50 · 40분'), findsOneWidget);
    expect(find.text('8,120걸음'), findsOneWidget);
    expect(find.text('점심에 누구랑?'), findsOneWidget);
    expect(find.text('초안 만들기'), findsOneWidget);

    await tester.tap(find.byKey(const Key('recap-skip-0')));
    await tester.pump();
    expect(find.byKey(const Key('recap-answer-0')), findsNothing);
    expect(find.text('적기'), findsOneWidget);
  });

  testWidgets('동의가 없으면 안내 띠, 누르면 질문을 받는다', (tester) async {
    when(() => recapper.availability()).thenAnswer(
      (_) async => const LifeAiAvailability.needsConsent(ChatVendor.anthropic),
    );
    when(() => recapper.consent(any())).thenAnswer((_) async {});
    await pump(tester);

    expect(find.byKey(const Key('life-ai-consent')), findsOneWidget);
    expect(find.text('점심에 누구랑?'), findsNothing);
    expect(find.text('그냥 쓰기'), findsOneWidget);

    await tester.tap(find.byKey(const Key('life-ai-consent-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('life-ai-consent')), findsNothing);
    expect(find.text('점심에 누구랑?'), findsOneWidget);
  });

  testWidgets('키가 없으면 안내 띠만, 질문 칸은 없다', (tester) async {
    when(
      () => recapper.availability(),
    ).thenAnswer((_) async => const LifeAiAvailability.unavailable());
    await pump(tester);

    expect(find.byKey(const Key('life-ai-no-key')), findsOneWidget);
    expect(find.text('빈 곳 채우기'), findsNothing);
    expect(find.text('그냥 쓰기'), findsOneWidget);
  });

  testWidgets('360dp · 글자 1.6배에서 넘치지 않는다', (tester) async {
    when(() => recapper.availability()).thenAnswer(
      (_) async => const LifeAiAvailability.ready(ChatVendor.anthropic),
    );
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
                DayRecapCubit(recapper, MutableClock(_now), locale: 'ko')
                  ..start(),
            child: const DayRecapPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/day_recap/day_recap_prompt.dart';
import 'package:walk/domain/day_recap/day_recapper.dart';
import 'package:walk/domain/life_review/life_ai.dart';
import 'package:walk/domain/life_review/life_facts.dart';
import 'package:walk/presentation/day_recap/day_recap_cubit.dart';

import '../../support/diary_fixtures.dart';

class _MockRecapper extends Mock implements DayRecapper {}

final _day = DateTime(2026, 12, 19);
final _facts = LifeFacts(
  from: _day,
  to: _day,
  stays: [
    StayFact(
      start: DateTime(2026, 12, 19, 12),
      end: DateTime(2026, 12, 19, 13),
      place: '테헤란로',
    ),
  ],
);

const _questions = [
  RecapQuestion(about: 1, text: '점심에 뭐 했어요?'),
  RecapQuestion(about: 1, text: '누구랑?'),
];

void main() {
  late _MockRecapper recapper;

  setUpAll(() {
    registerFallbackValue(_facts);
    registerFallbackValue(const LifeAiConsentNeeded(ChatVendor.anthropic));
  });

  setUp(() {
    recapper = _MockRecapper();
    when(() => recapper.facts(any())).thenAnswer((_) async => _facts);
    when(
      () => recapper.questions(any(), locale: any(named: 'locale')),
    ).thenAnswer((_) async => (questions: _questions, error: null));
  });

  DayRecapCubit cubitAt(DateTime now) =>
      DayRecapCubit(recapper, MutableClock(now), locale: 'ko');

  test('새벽이면 어제의 사실을 읽는다', () async {
    when(
      () => recapper.availability(),
    ).thenAnswer((_) async => const LifeAiAvailability.unavailable());
    final cubit = cubitAt(DateTime(2026, 12, 20, 2));
    await cubit.start();
    verify(() => recapper.facts(DateTime(2026, 12, 19))).called(1);
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.questions, isEmpty);
    verifyNever(() => recapper.questions(any(), locale: any(named: 'locale')));
    await cubit.close();
  });

  test('준비됐으면 질문을 받고, 답 · 건너뛰기로 초안을 만든다', () async {
    when(() => recapper.availability()).thenAnswer(
      (_) async => const LifeAiAvailability.ready(ChatVendor.anthropic),
    );
    List<RecapAnswer>? sent;
    when(
      () => recapper.draft(any(), any(), any(), locale: any(named: 'locale')),
    ).thenAnswer((inv) async {
      sent = inv.positionalArguments[1] as List<RecapAnswer>;
      return const LifeAiResult.text('초안 글');
    });
    final cubit = cubitAt(DateTime(2026, 12, 19, 21));
    await cubit.start();
    expect(cubit.state.questions, _questions);

    cubit
      ..answer(0, '국밥')
      ..answer(1, '혼자')
      ..skip(1)
      ..setExtra('추웠다');
    final outcome = await cubit.makeDraft();
    expect(outcome, (body: '초안 글', error: null));
    expect(sent!.map((a) => a.answer), ['국밥', '']);
    expect(cubit.state.drafting, isFalse);
    await cubit.close();
  });

  test('초안이 실패하면 적은 글을 그대로 낸다', () async {
    when(() => recapper.availability()).thenAnswer(
      (_) async => const LifeAiAvailability.ready(ChatVendor.anthropic),
    );
    when(
      () => recapper.draft(any(), any(), any(), locale: any(named: 'locale')),
    ).thenAnswer((_) async => const LifeAiResult.failed(LifeAiError.network));
    final cubit = cubitAt(DateTime(2026, 12, 19, 21));
    await cubit.start();
    cubit
      ..answer(0, '국밥')
      ..setExtra('추웠다');
    expect(await cubit.makeDraft(), (
      body: '국밥\n추웠다',
      error: LifeAiError.network,
    ));
    await cubit.close();
  });

  test('키가 없으면 모델을 부르지 않고 한 줄 더만 낸다', () async {
    when(
      () => recapper.availability(),
    ).thenAnswer((_) async => const LifeAiAvailability.unavailable());
    final cubit = cubitAt(DateTime(2026, 12, 19, 21));
    await cubit.start();
    cubit.setExtra('그냥 쓴다');
    expect(await cubit.makeDraft(), (body: '그냥 쓴다', error: null));
    verifyNever(
      () => recapper.draft(any(), any(), any(), locale: any(named: 'locale')),
    );
    await cubit.close();
  });

  test('동의하면 질문을 받는다 · 질문 실패는 다시 시도할 수 있다', () async {
    when(() => recapper.availability()).thenAnswer(
      (_) async => const LifeAiAvailability.needsConsent(ChatVendor.anthropic),
    );
    when(() => recapper.consent(any())).thenAnswer((_) async {});
    when(
      () => recapper.questions(any(), locale: any(named: 'locale')),
    ).thenAnswer(
      (_) async =>
          (questions: const <RecapQuestion>[], error: LifeAiError.network),
    );
    final cubit = cubitAt(DateTime(2026, 12, 19, 21));
    await cubit.start();
    expect(cubit.state.aiReady, isFalse);

    await cubit.consent();
    expect(cubit.state.aiReady, isTrue);
    expect(cubit.state.questionsError, LifeAiError.network);

    when(
      () => recapper.questions(any(), locale: any(named: 'locale')),
    ).thenAnswer((_) async => (questions: _questions, error: null));
    await cubit.retryQuestions();
    expect(cubit.state.questionsError, isNull);
    expect(cubit.state.questions, hasLength(2));
    await cubit.close();
  });
}

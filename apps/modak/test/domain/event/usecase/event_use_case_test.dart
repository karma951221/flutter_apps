import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/event/entity/event_draft.dart';
import 'package:modak/domain/event/usecase/event_use_case.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';

void main() {
  final now = DateTime(2026, 11, 22, 12);

  setUpAll(
    () => registerFallbackValue(
      EventDraft(title: 'x', startsAt: DateTime(2026), place: 'x'),
    ),
  );

  test('create 는 Clock 기준 규칙을 본 뒤 만든다', () async {
    final events = MockEventRepository();
    final useCase = DefaultEventUseCase(events, FixedClock(now));
    when(
      () => events.create(any(), any()),
    ).thenAnswer((_) async => const Ok('e1'));

    expect(
      codeOf(
        await useCase.create(
          'g1',
          EventDraft(
            title: '러닝',
            startsAt: now.add(const Duration(minutes: 5)),
            place: '한강',
          ),
        ),
      ),
      FailureCode.eventStartsTooSoon,
    );
    verifyNever(() => events.create(any(), any()));

    final startsAt = now.add(const Duration(hours: 2));
    expect(
      valueOf(
        await useCase.create(
          'g1',
          EventDraft(title: ' 러닝 ', startsAt: startsAt, place: '한강'),
        ),
      ),
      'e1',
    );
    verify(
      () => events.create(
        'g1',
        EventDraft(title: '러닝', startsAt: startsAt, place: '한강'),
      ),
    ).called(1);
  });

  test('fetch 는 저장소에 그대로 묻는다', () async {
    final events = MockEventRepository();
    final useCase = DefaultEventUseCase(events, FixedClock(now));
    const failure = Failure.notFound(failureCode: FailureCode.targetNotFound);
    when(() => events.fetch('e1')).thenAnswer((_) async => const Err(failure));

    expect(codeOf(await useCase.fetch('e1')), FailureCode.targetNotFound);
    verify(() => events.fetch('e1')).called(1);
  });
}

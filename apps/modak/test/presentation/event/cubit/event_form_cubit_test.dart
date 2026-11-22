import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/event/entity/event_draft.dart';
import 'package:modak/presentation/event/cubit/event_form_cubit.dart';
import 'package:modak/presentation/event/cubit/event_form_state.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';

void main() {
  late MockEventUseCase events;
  final now = DateTime(2026, 11, 22, 12);
  final tomorrow = DateTime(2026, 11, 23);
  const evening = Duration(hours: 19);

  setUpAll(
    () => registerFallbackValue(
      EventDraft(title: 'x', startsAt: DateTime(2026), place: 'x'),
    ),
  );

  setUp(() => events = MockEventUseCase());

  EventFormCubit build() => EventFormCubit(events, FixedClock(now), 'g1');

  EventFormState picked({Duration time = evening, DateTime? day}) =>
      EventFormState(day: day ?? tomorrow, timeOfDay: time);

  Future<void> submit(
    EventFormCubit cubit, {
    String title = '한강 러닝',
    String place = '망원',
    String capacity = '',
    String description = '',
  }) => cubit.submit(
    title: title,
    description: description,
    place: place,
    capacity: capacity,
  );

  FailureCode? codeIn(EventFormCubit cubit) => cubit.state.failure?.failureCode;

  blocTest<EventFormCubit, EventFormState>(
    '날짜 · 시각을 고르면 합쳐서 startsAt 을 만든다',
    build: build,
    act: (cubit) => cubit
      ..setDay(DateTime(2026, 11, 23, 8, 30))
      ..setTimeOfDay(19, 30),
    verify: (cubit) {
      expect(cubit.state.startsAt, DateTime(2026, 11, 23, 19, 30));
      expect(cubit.state.canSubmit, isTrue);
    },
  );

  blocTest<EventFormCubit, EventFormState>(
    '시각을 안 고르면 만들지 않는다',
    build: build,
    act: (cubit) async {
      cubit.setDay(tomorrow);
      await submit(cubit);
    },
    verify: (_) => verifyNever(() => events.create(any(), any())),
  );

  blocTest<EventFormCubit, EventFormState>(
    '제목이 짧으면 title 칸 실패, 서버에 묻지 않는다',
    build: build,
    seed: picked,
    act: (cubit) => submit(cubit, title: '가'),
    verify: (cubit) {
      expect(codeIn(cubit), FailureCode.eventTitleLength);
      expect(
        cubit.state.failure,
        isA<ValidationFailure>().having((f) => f.field, 'field', 'title'),
      );
      verifyNever(() => events.create(any(), any()));
    },
  );

  blocTest<EventFormCubit, EventFormState>(
    '10분 안의 시각은 startsAt 실패, 날짜를 다시 고르면 지운다',
    build: build,
    seed: () =>
        picked(day: DateTime(2026, 11, 22), time: const Duration(hours: 12)),
    act: (cubit) async {
      await submit(cubit);
      expect(codeIn(cubit), FailureCode.eventStartsTooSoon);
      cubit.setDay(tomorrow);
    },
    verify: (cubit) => expect(cubit.state.failure, isNull),
  );

  blocTest<EventFormCubit, EventFormState>(
    '정원 1 은 capacity 실패',
    build: build,
    seed: picked,
    act: (cubit) => submit(cubit, capacity: '1'),
    verify: (cubit) => expect(codeIn(cubit), FailureCode.eventCapacityInvalid),
  );

  blocTest<EventFormCubit, EventFormState>(
    '만들면 saving → saved(id)',
    setUp: () => when(
      () => events.create(any(), any()),
    ).thenAnswer((_) async => const Ok('e9')),
    build: build,
    seed: picked,
    act: (cubit) => submit(cubit, capacity: '6', description: '천천히'),
    expect: () => [
      picked().copyWith(status: EventFormStatus.saving),
      picked().copyWith(status: EventFormStatus.saved, createdId: 'e9'),
    ],
    verify: (_) => verify(
      () => events.create(
        'g1',
        EventDraft(
          title: '한강 러닝',
          description: '천천히',
          startsAt: DateTime(2026, 11, 23, 19),
          place: '망원',
          capacity: 6,
        ),
      ),
    ).called(1),
  );

  blocTest<EventFormCubit, EventFormState>(
    '서버가 거부하면 editing 으로 돌아와 실패를 든다',
    setUp: () => when(() => events.create(any(), any())).thenAnswer(
      (_) async =>
          const Err(Failure.forbidden(failureCode: FailureCode.groupNotMember)),
    ),
    build: build,
    seed: picked,
    act: submit,
    verify: (cubit) {
      expect(cubit.state.status, EventFormStatus.editing);
      expect(codeIn(cubit), FailureCode.groupNotMember);
    },
  );
}

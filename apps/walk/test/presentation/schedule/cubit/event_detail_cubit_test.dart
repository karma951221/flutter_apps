import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/presentation/schedule/cubit/event_detail_cubit.dart';
import 'package:walk/presentation/schedule/cubit/event_detail_state.dart';

import '../../../support/schedule_fakes.dart';

void main() {
  late FakeScheduleRepository repo;
  late DefaultScheduleUseCase useCase;
  late EventDetailCubit cubit;
  final day = DateTime(2026, 11, 25);
  final event = scheduleEvent(
    eventContent(title: '회의', start: DateTime(2026, 11, 25, 14)),
  );

  setUp(() {
    repo = FakeScheduleRepository();
    useCase = DefaultScheduleUseCase(repo, const Clock());
    cubit = EventDetailCubit(useCase);
  });
  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('읽으면 일정 · 회차 · 분류', () async {
    repo.stored.add(event);
    expect(cubit.state, const EventDetailState.loading());
    await cubit.start('e', day);
    final state = cubit.state as EventDetailLoaded;
    expect(state.event, event);
    expect(state.occurrence.content, event.content);
    expect(state.category, defaultCategory);
  });

  test('없어진 분류는 기본 분류', () async {
    repo.stored.add(
      event.copyWith(content: event.content.copyWith(categoryId: 'gone')),
    );
    await cubit.start('e', day);
    expect((cubit.state as EventDetailLoaded).category.id, kDefaultCategoryId);
  });

  test('없으면 gone', () async {
    await cubit.start('e', day);
    expect(cubit.state, const EventDetailState.gone());
  });

  test('고치면 · 지우면 · 되살리면 따라간다(날짜를 옮겨도)', () async {
    repo.stored.add(event);
    await cubit.start('e', day);
    await useCase.saveEvent(
      event.copyWith(
        content: eventContent(title: '옮김', start: DateTime(2026, 12, 3, 9)),
      ),
    );
    await settle();
    final moved = cubit.state as EventDetailLoaded;
    expect(moved.occurrence.content.title, '옮김');
    expect(moved.occurrence.occurrenceDay, DateTime(2026, 12, 3));

    await useCase.trashEvent('e');
    await settle();
    expect(cubit.state, const EventDetailState.gone());

    await useCase.restoreEvent('e');
    await settle();
    expect(cubit.state, isA<EventDetailLoaded>());
  });

  test('못 읽으면 failed, 다시 읽으면 풀린다', () async {
    repo
      ..stored.add(event)
      ..failure = const FormatException('x');
    await cubit.start('e', day);
    expect(cubit.state, const EventDetailState.failed());
    repo.failure = null;
    await cubit.load();
    expect(cubit.state, isA<EventDetailLoaded>());
  });
}

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/presentation/schedule/cubit/schedule_search_cubit.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';

void main() {
  const debounce = Duration(milliseconds: 300);
  late FakeScheduleRepository repo;
  late ScheduleSearchCubit cubit;

  setUp(() {
    repo = FakeScheduleRepository();
    cubit = ScheduleSearchCubit(
      scheduleUseCase(repo, clock: MutableClock(DateTime(2026, 11, 25, 10))),
      debounce: debounce,
    );
  });
  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);
  void add(String title, {String id = 'e'}) => repo.stored.add(
    scheduleEvent(
      eventContent(title: title, start: DateTime(2026, 12, 1, 9)),
      id: id,
    ),
  );

  test('처음에는 비어 있고 읽지 않는다', () {
    expect(cubit.state.query, '');
    expect(cubit.state.results, isEmpty);
    expect(cubit.state.loading, isFalse);
  });

  test('입력은 디바운스 뒤에 찾는다', () {
    fakeAsync((async) {
      add('치과');
      cubit.setQuery('치');
      cubit.setQuery('치과');
      async.elapse(debounce - const Duration(milliseconds: 1));
      expect(cubit.state.results, isEmpty);
      async.elapse(const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(cubit.state.results.map((o) => o.content.title), ['치과']);
      expect(cubit.state.searched, '치과');
      expect(cubit.state.loading, isFalse);
      expect(cubit.state.categories.keys, [kDefaultCategoryId]);
    });
  });

  test('입력을 비우면 바로 결과를 비운다', () {
    fakeAsync((async) {
      add('치과');
      cubit.setQuery('치과');
      async.elapse(debounce);
      async.flushMicrotasks();
      expect(cubit.state.results, hasLength(1));
      cubit.setQuery('  ');
      expect(cubit.state.results, isEmpty);
      expect(cubit.state.searched, '');
      expect(cubit.state.loading, isFalse);
    });
  });

  test('늦게 온 옛 검색 결과는 버린다', () async {
    add('치과', id: 'a');
    add('점심', id: 'b');
    final gate = Completer<void>();
    repo.eventsGate = gate;
    final cubit2 = ScheduleSearchCubit(
      scheduleUseCase(repo, clock: MutableClock(DateTime(2026, 11, 25, 10))),
      debounce: Duration.zero,
    );
    addTearDown(cubit2.close);
    cubit2.setQuery('치과');
    await settle();
    repo.eventsGate = null;
    cubit2.setQuery('점심');
    await settle();
    await settle();
    expect(cubit2.state.results.map((o) => o.content.title), ['점심']);
    gate.complete();
    await settle();
    await settle();
    expect(cubit2.state.results.map((o) => o.content.title), ['점심']);
    expect(cubit2.state.searched, '점심');
  });

  test('읽기에 실패하면 failed, 다시 시도하면 풀린다', () async {
    add('치과');
    repo.failure = StateError('x');
    final c = ScheduleSearchCubit(
      scheduleUseCase(repo),
      debounce: Duration.zero,
    );
    addTearDown(c.close);
    c.setQuery('치과');
    await settle();
    await settle();
    expect(c.state.failed, isTrue);
    expect(c.state.loading, isFalse);
    repo.failure = null;
    unawaited(c.retry());
    await settle();
    await settle();
    expect(c.state.failed, isFalse);
    expect(c.state.results, hasLength(1));
  });

  test('일정이 바뀌면 결과를 다시 읽는다 — 깜빡이지 않고', () async {
    final c = ScheduleSearchCubit(
      scheduleUseCase(repo, clock: MutableClock(DateTime(2026, 11, 25, 10))),
      debounce: Duration.zero,
    );
    addTearDown(c.close);
    add('치과');
    c.setQuery('치과');
    await settle();
    await settle();
    expect(c.state.results, hasLength(1));

    final seen = <bool>[];
    final sub = c.stream.listen((s) => seen.add(s.loading));
    await repo.trash('e');
    await settle();
    await settle();
    await sub.cancel();
    expect(c.state.results, isEmpty);
    expect(seen, everyElement(isFalse));
  });

  test('검색어가 없을 때 바뀌어도 읽지 않는다', () async {
    var reads = 0;
    repo.onRead = () => reads++;
    add('치과');
    repo.notify();
    await settle();
    expect(reads, 0);
  });
}

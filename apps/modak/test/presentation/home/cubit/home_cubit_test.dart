import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/presentation/home/cubit/home_cubit.dart';
import 'package:modak/presentation/home/cubit/home_state.dart';

import '../../../support/group_fixtures.dart';
import '../../../support/mocks.dart';

void main() {
  late MockGroupUseCase groups;
  late MockEventUseCase events;
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);

  final open = testGroup(id: 'g1', name: '보드게임', myRole: GroupRole.member);
  final other = testGroup(id: 'g2', name: '러닝', myRole: GroupRole.owner);
  final closed = testGroup(
    id: 'g3',
    name: '꺼진',
    isMember: true,
    isClosed: true,
  );

  setUp(() {
    groups = MockGroupUseCase();
    events = MockEventUseCase();
  });

  blocTest<HomeCubit, HomeState>(
    '꺼지지 않은 모닥의 불만, 꺼진 불은 빼고 이른 것부터 모은다',
    setUp: () {
      when(
        () => groups.myGroups(),
      ).thenAnswer((_) async => Ok([open, other, closed]));
      when(() => events.upcoming('g1')).thenAnswer(
        (_) async => Ok([
          testEvent(id: 'late', startsAt: DateTime.utc(2026, 12, 5)),
          testEvent(id: 'off', isCanceled: true),
        ]),
      );
      when(() => events.upcoming('g2')).thenAnswer(
        (_) async => Ok([
          testEvent(
            id: 'soon',
            groupId: 'g2',
            startsAt: DateTime.utc(2026, 11, 25),
          ),
        ]),
      );
    },
    build: () => HomeCubit(groups, events),
    act: (cubit) => cubit.load(),
    expect: () => [
      const HomeState.loading(),
      HomeState.loaded(
        groups: [open, other, closed],
        events: [
          HomeEvent(
            event: testEvent(
              id: 'soon',
              groupId: 'g2',
              startsAt: DateTime.utc(2026, 11, 25),
            ),
            groupName: '러닝',
          ),
          HomeEvent(
            event: testEvent(id: 'late', startsAt: DateTime.utc(2026, 12, 5)),
            groupName: '보드게임',
          ),
        ],
      ),
    ],
    verify: (_) => verifyNever(() => events.upcoming('g3')),
  );

  blocTest<HomeCubit, HomeState>(
    '불은 최대 5개, 불 읽기가 실패한 모닥은 건너뛴다',
    setUp: () {
      when(() => groups.myGroups()).thenAnswer((_) async => Ok([open, other]));
      when(() => events.upcoming('g1')).thenAnswer(
        (_) async => Ok([
          for (var i = 1; i <= 7; i++)
            testEvent(id: 'e$i', startsAt: DateTime.utc(2026, 12, i)),
        ]),
      );
      when(
        () => events.upcoming('g2'),
      ).thenAnswer((_) async => const Err(network));
    },
    build: () => HomeCubit(groups, events),
    act: (cubit) => cubit.load(),
    skip: 1,
    verify: (cubit) {
      final state = cubit.state as HomeLoaded;
      expect(state.events.map((e) => e.event.id), [
        'e1',
        'e2',
        'e3',
        'e4',
        'e5',
      ]);
    },
  );

  blocTest<HomeCubit, HomeState>(
    '내 모닥을 못 읽으면 failed',
    setUp: () => when(
      () => groups.myGroups(),
    ).thenAnswer((_) async => const Err(network)),
    build: () => HomeCubit(groups, events),
    act: (cubit) => cubit.load(),
    expect: () => const [HomeState.loading(), HomeState.failed(network)],
  );

  blocTest<HomeCubit, HomeState>(
    '새로 고침이 실패하면 보이던 목록을 두고 실패를 돌려준다',
    setUp: () => when(
      () => groups.myGroups(),
    ).thenAnswer((_) async => const Err(network)),
    build: () => HomeCubit(groups, events),
    seed: () => HomeState.loaded(groups: [open], events: const []),
    act: (cubit) async => expect(await cubit.refresh(), network),
    expect: () => const <HomeState>[],
  );
}

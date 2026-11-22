import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/presentation/group/cubit/group_detail_cubit.dart';
import 'package:modak/presentation/group/cubit/group_detail_state.dart';

import '../../../support/group_fixtures.dart';
import '../../../support/mocks.dart';

void main() {
  late MockGroupUseCase groups;
  late MockEventUseCase events;
  late MockAuthUseCase auth;
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);
  const full = Failure.validation(failureCode: FailureCode.groupFull);
  const banned = Failure.forbidden(failureCode: FailureCode.groupBanned);
  const ownerCannotLeave = Failure.validation(
    failureCode: FailureCode.groupOwnerCannotLeave,
  );

  final outsider = testGroup();
  final member = testGroup(myRole: GroupRole.member, memberCount: 4);
  final owner = testGroup(myRole: GroupRole.owner);
  final upcoming = [testEvent()];

  setUp(() {
    groups = MockGroupUseCase();
    events = MockEventUseCase();
    auth = MockAuthUseCase();
    when(() => auth.currentUserId).thenReturn('me');
    when(() => events.upcoming('g1')).thenAnswer((_) async => Ok(upcoming));
  });

  GroupDetailCubit build() => GroupDetailCubit(groups, events, auth);

  blocTest<GroupDetailCubit, GroupDetailState>(
    '멤버면 다가오는 불도 읽는다',
    setUp: () =>
        when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(member)),
    build: build,
    act: (cubit) => cubit.load('g1'),
    expect: () => [
      const GroupDetailState.loading(),
      GroupDetailState.loaded(group: member, events: upcoming),
    ],
  );

  blocTest<GroupDetailCubit, GroupDetailState>(
    '손님 · 비멤버는 불을 읽지 않는다',
    setUp: () {
      when(() => auth.currentUserId).thenReturn(null);
      when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(outsider));
    },
    build: build,
    act: (cubit) => cubit.load('g1'),
    expect: () => [
      const GroupDetailState.loading(),
      GroupDetailState.loaded(group: outsider, isGuest: true),
    ],
    verify: (_) => verifyNever(() => events.upcoming(any())),
  );

  blocTest<GroupDetailCubit, GroupDetailState>(
    '모닥을 못 읽으면 failed',
    setUp: () => when(
      () => groups.fetch('g1'),
    ).thenAnswer((_) async => const Err(network)),
    build: build,
    act: (cubit) => cubit.load('g1'),
    expect: () => const [
      GroupDetailState.loading(),
      GroupDetailState.failed(network),
    ],
  );

  group('곁에 앉기', () {
    blocTest<GroupDetailCubit, GroupDetailState>(
      '성공하면 멤버로 다시 읽는다',
      setUp: () {
        when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(outsider));
        when(() => groups.join('g1')).thenAnswer((_) async {
          when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(member));
          return const Ok(null);
        });
      },
      build: build,
      act: (cubit) async {
        await cubit.load('g1');
        expect(await cubit.join(), isNull);
      },
      skip: 2,
      expect: () => [
        GroupDetailState.loaded(group: outsider, busy: GroupDetailAction.join),
        GroupDetailState.loaded(
          group: member,
          events: upcoming,
          busy: GroupDetailAction.join,
        ),
        GroupDetailState.loaded(group: member, events: upcoming),
      ],
    );

    blocTest<GroupDetailCubit, GroupDetailState>(
      '자리가 찼으면 실패를 돌려주고 인원을 다시 읽는다',
      setUp: () {
        when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(outsider));
        when(() => groups.join('g1')).thenAnswer((_) async => const Err(full));
      },
      build: build,
      act: (cubit) async {
        await cubit.load('g1');
        expect(await cubit.join(), full);
      },
      verify: (cubit) {
        verify(() => groups.fetch('g1')).called(2);
        expect(cubit.state, GroupDetailState.loaded(group: outsider));
      },
    );

    blocTest<GroupDetailCubit, GroupDetailState>(
      '내보내진 모닥이면 실패를 돌려주고 그대로 둔다',
      setUp: () {
        when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(outsider));
        when(
          () => groups.join('g1'),
        ).thenAnswer((_) async => const Err(banned));
      },
      build: build,
      act: (cubit) async {
        await cubit.load('g1');
        expect(await cubit.join(), banned);
      },
      verify: (cubit) {
        verify(() => groups.fetch('g1')).called(1);
        expect(cubit.state, GroupDetailState.loaded(group: outsider));
      },
    );

    blocTest<GroupDetailCubit, GroupDetailState>(
      '손님은 보내지 않는다',
      setUp: () =>
          when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(outsider)),
      build: build,
      seed: () => GroupDetailState.loaded(group: outsider, isGuest: true),
      act: (cubit) async => expect(await cubit.join(), isNull),
      expect: () => const <GroupDetailState>[],
      verify: (_) => verifyNever(() => groups.join(any())),
    );
  });

  blocTest<GroupDetailCubit, GroupDetailState>(
    '자리 뜨기가 성공하면 화면이 닫힐 때까지 잠가 둔다',
    setUp: () {
      when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(member));
      when(() => groups.leave('g1')).thenAnswer((_) async => const Ok(null));
    },
    build: build,
    act: (cubit) async {
      await cubit.load('g1');
      expect(await cubit.leave(), isNull);
    },
    skip: 2,
    expect: () => [
      GroupDetailState.loaded(
        group: member,
        events: upcoming,
        busy: GroupDetailAction.leave,
      ),
    ],
  );

  blocTest<GroupDetailCubit, GroupDetailState>(
    '모닥지기 자리 뜨기는 실패를 돌려주고 잠금을 푼다',
    setUp: () {
      when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(owner));
      when(
        () => groups.leave('g1'),
      ).thenAnswer((_) async => const Err(ownerCannotLeave));
    },
    build: build,
    act: (cubit) async {
      await cubit.load('g1');
      expect(await cubit.leave(), ownerCannotLeave);
    },
    verify: (cubit) => expect(
      cubit.state,
      GroupDetailState.loaded(group: owner, events: upcoming),
    ),
  );

  blocTest<GroupDetailCubit, GroupDetailState>(
    '모닥 끄기가 성공하면 꺼진 모닥으로 다시 읽는다',
    setUp: () {
      when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(owner));
      when(() => groups.close('g1')).thenAnswer((_) async {
        when(() => groups.fetch('g1')).thenAnswer(
          (_) async => Ok(testGroup(myRole: GroupRole.owner, isClosed: true)),
        );
        return const Ok(null);
      });
    },
    build: build,
    act: (cubit) async {
      await cubit.load('g1');
      expect(await cubit.closeGroup(), isNull);
    },
    verify: (cubit) {
      final state = cubit.state as GroupDetailLoaded;
      expect(state.group.isClosed, isTrue);
      expect(state.busy, isNull);
    },
  );

  blocTest<GroupDetailCubit, GroupDetailState>(
    '모닥 끄기가 실패하면 실패를 돌려준다',
    setUp: () {
      when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(owner));
      when(
        () => groups.close('g1'),
      ).thenAnswer((_) async => const Err(network));
    },
    build: build,
    act: (cubit) async {
      await cubit.load('g1');
      expect(await cubit.closeGroup(), network);
    },
    verify: (cubit) => expect(
      cubit.state,
      GroupDetailState.loaded(group: owner, events: upcoming),
    ),
  );
}

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/group_member.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/presentation/group/cubit/group_members_cubit.dart';
import 'package:modak/presentation/group/cubit/group_members_state.dart';

import '../../../support/mocks.dart';

void main() {
  late MockGroupUseCase groups;
  late MockSafetyUseCase safety;
  late MockAuthUseCase auth;
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);

  final owner = GroupMember(
    userId: 'me',
    nickname: '모닥지기',
    role: GroupRole.owner,
    joinedAt: DateTime.utc(2026, 11, 3),
  );
  final early = GroupMember(
    userId: 'a',
    nickname: '가람',
    role: GroupRole.member,
    joinedAt: DateTime.utc(2026, 11, 4),
  );
  final late = GroupMember(
    userId: 'b',
    nickname: '나래',
    role: GroupRole.member,
    joinedAt: DateTime.utc(2026, 11, 5),
  );

  setUp(() {
    groups = MockGroupUseCase();
    safety = MockSafetyUseCase();
    auth = MockAuthUseCase();
    when(() => auth.currentUserId).thenReturn('me');
  });

  GroupMembersCubit build() => GroupMembersCubit(groups, safety, auth);

  blocTest<GroupMembersCubit, GroupMembersState>(
    '모닥지기를 먼저, 나머지는 들어온 순서로. 내가 모닥지기면 isOwner',
    setUp: () => when(
      () => groups.members('g1'),
    ).thenAnswer((_) async => Ok([late, owner, early])),
    build: build,
    act: (cubit) => cubit.load('g1'),
    expect: () => [
      const GroupMembersState.loading(),
      GroupMembersState.loaded(
        members: [owner, early, late],
        myUserId: 'me',
        isOwner: true,
      ),
    ],
  );

  blocTest<GroupMembersCubit, GroupMembersState>(
    '멤버 목록을 못 읽으면 failed',
    setUp: () => when(
      () => groups.members('g1'),
    ).thenAnswer((_) async => const Err(network)),
    build: build,
    act: (cubit) => cubit.load('g1'),
    expect: () => const [
      GroupMembersState.loading(),
      GroupMembersState.failed(network),
    ],
  );

  blocTest<GroupMembersCubit, GroupMembersState>(
    '내보내면 그 줄을 지운다',
    setUp: () {
      when(
        () => groups.members('g1'),
      ).thenAnswer((_) async => Ok([owner, early]));
      when(
        () => groups.kick('g1', 'a'),
      ).thenAnswer((_) async => const Ok(null));
    },
    build: build,
    act: (cubit) async {
      await cubit.load('g1');
      expect(await cubit.kick('a'), isNull);
    },
    skip: 2,
    expect: () => [
      GroupMembersState.loaded(
        members: [owner, early],
        myUserId: 'me',
        isOwner: true,
        busyUserId: 'a',
      ),
      GroupMembersState.loaded(members: [owner], myUserId: 'me', isOwner: true),
    ],
  );

  blocTest<GroupMembersCubit, GroupMembersState>(
    '내보내기가 실패하면 줄을 두고 실패를 돌려준다',
    setUp: () {
      when(
        () => groups.members('g1'),
      ).thenAnswer((_) async => Ok([owner, early]));
      when(
        () => groups.kick('g1', 'a'),
      ).thenAnswer((_) async => const Err(network));
    },
    build: build,
    act: (cubit) async {
      await cubit.load('g1');
      expect(await cubit.kick('a'), network);
    },
    verify: (cubit) => expect(
      cubit.state,
      GroupMembersState.loaded(
        members: [owner, early],
        myUserId: 'me',
        isOwner: true,
      ),
    ),
  );

  blocTest<GroupMembersCubit, GroupMembersState>(
    '차단하면 그 줄을 차단함으로 바꾼다',
    setUp: () {
      when(() => auth.currentUserId).thenReturn('a');
      when(
        () => groups.members('g1'),
      ).thenAnswer((_) async => Ok([owner, early, late]));
      when(() => safety.block('b')).thenAnswer((_) async => const Ok(null));
    },
    build: build,
    act: (cubit) async {
      await cubit.load('g1');
      expect(await cubit.block('b'), isNull);
    },
    verify: (cubit) {
      final state = cubit.state as GroupMembersLoaded;
      expect(state.isOwner, isFalse);
      expect(state.members.last.blockedByMe, isTrue);
      expect(state.busyUserId, isNull);
    },
  );

  group('refresh', () {
    blocTest<GroupMembersCubit, GroupMembersState>(
      '로딩을 거치지 않고 목록을 바꾼다',
      setUp: () {
        var calls = 0;
        when(
          () => groups.members('g1'),
        ).thenAnswer((_) async => Ok(++calls == 1 ? [owner] : [owner, early]));
      },
      build: build,
      act: (cubit) async {
        await cubit.load('g1');
        await cubit.refresh();
      },
      expect: () => [
        const GroupMembersState.loading(),
        GroupMembersState.loaded(
          members: [owner],
          myUserId: 'me',
          isOwner: true,
        ),
        GroupMembersState.loaded(
          members: [owner, early],
          myUserId: 'me',
          isOwner: true,
        ),
      ],
    );

    blocTest<GroupMembersCubit, GroupMembersState>(
      '실패하면 보이는 목록을 그대로 둔다',
      setUp: () {
        var calls = 0;
        when(() => groups.members('g1')).thenAnswer(
          (_) async => ++calls == 1 ? Ok([owner]) : const Err(network),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.load('g1');
        await cubit.refresh();
      },
      verify: (cubit) => expect(
        cubit.state,
        GroupMembersState.loaded(
          members: [owner],
          myUserId: 'me',
          isOwner: true,
        ),
      ),
    );

    blocTest<GroupMembersCubit, GroupMembersState>(
      '읽은 목록이 없으면 하지 않는다',
      build: build,
      act: (cubit) => cubit.refresh(),
      verify: (_) => verifyNever(() => groups.members(any())),
    );
  });
}

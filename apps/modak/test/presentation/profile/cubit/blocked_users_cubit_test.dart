import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/presentation/profile/cubit/blocked_users_cubit.dart';
import 'package:modak/presentation/profile/cubit/blocked_users_state.dart';

import '../../../support/mocks.dart';

void main() {
  late MockSafetyUseCase safety;
  late MockAuthUseCase auth;
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);

  setUp(() {
    safety = MockSafetyUseCase();
    auth = MockAuthUseCase();
    when(() => auth.fetchProfile('a')).thenAnswer(
      (_) async => const Ok(ModakProfile(userId: 'a', nickname: '가람')),
    );
    when(() => auth.fetchProfile('b')).thenAnswer(
      (_) async =>
          const Err(Failure.notFound(failureCode: FailureCode.targetNotFound)),
    );
  });

  const loaded = BlockedUsersState.loaded([
    BlockedUser(userId: 'a', nickname: '가람'),
    BlockedUser(userId: 'b'),
  ]);

  blocTest<BlockedUsersCubit, BlockedUsersState>(
    '차단 id 에 닉네임을 붙이고, 못 읽은 사람도 줄은 남긴다',
    setUp: () => when(
      () => safety.blockedUserIds(),
    ).thenAnswer((_) async => const Ok({'b', 'a'})),
    build: () => BlockedUsersCubit(safety, auth),
    act: (cubit) => cubit.load(),
    expect: () => const [BlockedUsersState.loading(), loaded],
  );

  blocTest<BlockedUsersCubit, BlockedUsersState>(
    '차단 목록을 못 읽으면 failed',
    setUp: () => when(
      () => safety.blockedUserIds(),
    ).thenAnswer((_) async => const Err(network)),
    build: () => BlockedUsersCubit(safety, auth),
    act: (cubit) => cubit.load(),
    expect: () => const [
      BlockedUsersState.loading(),
      BlockedUsersState.failed(network),
    ],
  );

  blocTest<BlockedUsersCubit, BlockedUsersState>(
    '차단을 풀면 그 줄을 지운다',
    setUp: () =>
        when(() => safety.unblock('a')).thenAnswer((_) async => const Ok(null)),
    build: () => BlockedUsersCubit(safety, auth),
    seed: () => loaded,
    act: (cubit) async => expect(await cubit.unblock('a'), isNull),
    expect: () => const [
      BlockedUsersState.loaded([
        BlockedUser(userId: 'a', nickname: '가람'),
        BlockedUser(userId: 'b'),
      ], busyUserId: 'a'),
      BlockedUsersState.loaded([BlockedUser(userId: 'b')]),
    ],
  );

  blocTest<BlockedUsersCubit, BlockedUsersState>(
    '차단 풀기가 실패하면 줄을 그대로 두고 실패를 돌려준다',
    setUp: () => when(
      () => safety.unblock('a'),
    ).thenAnswer((_) async => const Err(network)),
    build: () => BlockedUsersCubit(safety, auth),
    seed: () => loaded,
    act: (cubit) async => expect(await cubit.unblock('a'), network),
    skip: 1,
    expect: () => const [loaded],
  );
}

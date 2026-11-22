import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/profile/entity/interest.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/presentation/profile/cubit/user_profile_cubit.dart';
import 'package:modak/presentation/profile/cubit/user_profile_state.dart';

import '../../../support/mocks.dart';

void main() {
  late MockAuthUseCase auth;
  late MockSafetyUseCase safety;
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);
  const profile = ModakProfile(
    userId: 'u2',
    nickname: '가람',
    region: '망원동',
    interests: ['boardgame', 'gone'],
  );

  setUp(() {
    auth = MockAuthUseCase();
    safety = MockSafetyUseCase();
    when(() => auth.currentUserId).thenReturn('me');
    when(
      () => auth.fetchProfile('u2'),
    ).thenAnswer((_) async => const Ok(profile));
    when(() => auth.interests()).thenAnswer(
      (_) async => const Ok([Interest(slug: 'boardgame', label: '보드게임')]),
    );
  });

  UserProfileCubit build() => UserProfileCubit(auth, safety);

  const loaded = UserProfileState.loaded(
    profile: profile,
    interestLabels: ['보드게임'],
  );

  blocTest<UserProfileCubit, UserProfileState>(
    '관심사 slug 를 이름으로 바꾸고 모르는 것은 뺀다',
    build: build,
    act: (cubit) => cubit.load('u2'),
    expect: () => const [UserProfileState.loading(), loaded],
  );

  blocTest<UserProfileCubit, UserProfileState>(
    '내 프로필이면 isMe',
    setUp: () => when(() => auth.currentUserId).thenReturn('u2'),
    build: build,
    act: (cubit) => cubit.load('u2'),
    skip: 1,
    expect: () => const [
      UserProfileState.loaded(
        profile: profile,
        interestLabels: ['보드게임'],
        isMe: true,
      ),
    ],
  );

  blocTest<UserProfileCubit, UserProfileState>(
    '프로필을 못 읽으면 failed',
    setUp: () => when(
      () => auth.fetchProfile('u2'),
    ).thenAnswer((_) async => const Err(network)),
    build: build,
    act: (cubit) => cubit.load('u2'),
    expect: () => const [
      UserProfileState.loading(),
      UserProfileState.failed(network),
    ],
  );

  blocTest<UserProfileCubit, UserProfileState>(
    '차단이 성공하면 화면이 닫힐 때까지 잠가 둔다',
    setUp: () =>
        when(() => safety.block('u2')).thenAnswer((_) async => const Ok(null)),
    build: build,
    act: (cubit) async {
      await cubit.load('u2');
      expect(await cubit.block(), isNull);
    },
    skip: 2,
    expect: () => const [
      UserProfileState.loaded(
        profile: profile,
        interestLabels: ['보드게임'],
        isBlocking: true,
      ),
    ],
  );

  blocTest<UserProfileCubit, UserProfileState>(
    '차단이 실패하면 잠금을 풀고 실패를 돌려준다',
    setUp: () => when(
      () => safety.block('u2'),
    ).thenAnswer((_) async => const Err(network)),
    build: build,
    act: (cubit) async {
      await cubit.load('u2');
      expect(await cubit.block(), network);
    },
    verify: (cubit) => expect(cubit.state, loaded),
  );
}

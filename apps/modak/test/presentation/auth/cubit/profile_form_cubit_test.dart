import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/profile/entity/interest.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/domain/profile/entity/profile_draft.dart';
import 'package:modak/presentation/auth/cubit/profile_form_cubit.dart';
import 'package:modak/presentation/auth/cubit/profile_form_state.dart';

import '../../../support/mocks.dart';

void main() {
  late MockAuthUseCase auth;

  final interests = [
    for (var i = 0; i < 12; i++) Interest(slug: 's$i', label: '관심사$i'),
  ];
  const fresh = ModakProfile(userId: 'u1', nickname: '모닥이');
  const confirmed = ModakProfile(
    userId: 'u1',
    nickname: '모닥이',
    region: '망원동',
    interests: ['s1', 'gone'],
    ageConfirmed: true,
  );
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);

  setUpAll(() => registerFallbackValue(const ProfileDraft()));

  setUp(() {
    auth = MockAuthUseCase();
    when(() => auth.interests()).thenAnswer((_) async => Ok(interests));
    when(() => auth.fetchMyProfile()).thenAnswer((_) async => const Ok(fresh));
  });

  ProfileFormState editing({
    ModakProfile? profile = fresh,
    Set<String> selected = const {},
    bool ageConfirmed = false,
  }) => ProfileFormState(
    status: ProfileFormStatus.editing,
    interests: interests,
    profile: profile,
    selected: selected,
    ageConfirmed: ageConfirmed,
  );

  blocTest<ProfileFormCubit, ProfileFormState>(
    '불러오면 관심사 · 내 정보를 담고, 목록에 없는 관심사는 고른 칸에서 뺀다',
    setUp: () => when(
      () => auth.fetchMyProfile(),
    ).thenAnswer((_) async => const Ok(confirmed)),
    build: () => ProfileFormCubit(auth),
    act: (cubit) => cubit.load(),
    expect: () => [
      const ProfileFormState(),
      editing(profile: confirmed, selected: {'s1'}),
    ],
  );

  blocTest<ProfileFormCubit, ProfileFormState>(
    '관심사를 못 읽으면 loadFailed',
    setUp: () => when(
      () => auth.interests(),
    ).thenAnswer((_) async => const Err(network)),
    build: () => ProfileFormCubit(auth),
    act: (cubit) => cubit.load(),
    expect: () => const [
      ProfileFormState(),
      ProfileFormState(status: ProfileFormStatus.loadFailed, failure: network),
    ],
  );

  blocTest<ProfileFormCubit, ProfileFormState>(
    '관심사는 10개까지만 고른다',
    build: () => ProfileFormCubit(auth),
    seed: () => editing(selected: {for (var i = 0; i < 10; i++) 's$i'}),
    act: (cubit) => cubit
      ..toggleInterest('s11')
      ..toggleInterest('s0'),
    expect: () => [
      editing(selected: {for (var i = 1; i < 10; i++) 's$i'}),
    ],
  );

  test('14세 확인이 없으면 저장할 수 없다', () {
    expect(editing().canSave, isFalse);
    expect(editing(ageConfirmed: true).canSave, isTrue);
    expect(editing(profile: confirmed).canSave, isTrue);
  });

  blocTest<ProfileFormCubit, ProfileFormState>(
    '14세 확인 없이 저장하면 아무것도 하지 않는다',
    build: () => ProfileFormCubit(auth),
    seed: editing,
    act: (cubit) => cubit.save(region: '망원동', bio: ''),
    expect: () => const <ProfileFormState>[],
    verify: (_) => verifyNever(() => auth.saveProfile(any())),
  );

  blocTest<ProfileFormCubit, ProfileFormState>(
    '소개가 150자를 넘으면 서버에 묻지 않고 bio 칸 실패',
    build: () => ProfileFormCubit(auth),
    seed: () => editing(ageConfirmed: true),
    act: (cubit) => cubit.save(region: '', bio: '가' * 151),
    expect: () => [
      isA<ProfileFormState>()
          .having((s) => s.status, 'status', ProfileFormStatus.editing)
          .having(
            (s) => s.failure?.failureCode,
            'code',
            FailureCode.modakBioTooLong,
          ),
    ],
    verify: (_) => verifyNever(() => auth.saveProfile(any())),
  );

  blocTest<ProfileFormCubit, ProfileFormState>(
    '저장하면 saving 뒤 saved, 14세 확인을 함께 보낸다',
    setUp: () => when(
      () => auth.saveProfile(any()),
    ).thenAnswer((_) async => const Ok(null)),
    build: () => ProfileFormCubit(auth),
    seed: () => editing(selected: {'s2'}, ageConfirmed: true),
    act: (cubit) => cubit.save(region: ' 망원동 ', bio: '산책 좋아해요'),
    expect: () => [
      editing(
        selected: {'s2'},
        ageConfirmed: true,
      ).copyWith(status: ProfileFormStatus.saving),
      editing(
        selected: {'s2'},
        ageConfirmed: true,
      ).copyWith(status: ProfileFormStatus.saved),
    ],
    verify: (_) => verify(
      () => auth.saveProfile(
        const ProfileDraft(
          region: ' 망원동 ',
          bio: '산책 좋아해요',
          interests: ['s2'],
          ageConfirmed: true,
        ),
      ),
    ).called(1),
  );

  blocTest<ProfileFormCubit, ProfileFormState>(
    '저장이 실패하면 editing 으로 돌아와 실패를 담는다',
    setUp: () => when(
      () => auth.saveProfile(any()),
    ).thenAnswer((_) async => const Err(network)),
    build: () => ProfileFormCubit(auth),
    seed: () => editing(profile: confirmed),
    act: (cubit) => cubit.save(region: '', bio: ''),
    skip: 1,
    expect: () => [editing(profile: confirmed).copyWith(failure: network)],
  );
}

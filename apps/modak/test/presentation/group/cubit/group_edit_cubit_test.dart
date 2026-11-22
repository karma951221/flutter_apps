import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/core/media/modak_image_picker.dart';
import 'package:modak/domain/group/entity/cover_change.dart';
import 'package:modak/domain/group/entity/created_group.dart';
import 'package:modak/domain/group/entity/group_draft.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/domain/profile/entity/interest.dart';
import 'package:modak/presentation/group/cubit/group_edit_cubit.dart';
import 'package:modak/presentation/group/cubit/group_edit_state.dart';

import '../../../support/fakes.dart';
import '../../../support/group_fixtures.dart';
import '../../../support/mocks.dart';

void main() {
  late MockGroupUseCase groups;
  late MockAuthUseCase auth;
  late MockImagePicker picker;
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);
  const interests = [Interest(slug: 'boardgame', label: '보드게임')];
  final existing = testGroup(
    myRole: GroupRole.owner,
    memberLimit: 12,
    coverPath: 'g1/cover.webp',
  );

  setUpAll(
    () => registerFallbackValue(
      const GroupDraft(name: '', interestSlug: '', region: ''),
    ),
  );
  setUpAll(() {
    registerFallbackValue(const CoverChange.keep());
    registerFallbackValue(ImageBudget.cover);
  });

  setUp(() {
    groups = MockGroupUseCase();
    auth = MockAuthUseCase();
    picker = MockImagePicker();
    when(() => auth.interests()).thenAnswer((_) async => const Ok(interests));
  });

  GroupEditCubit build() => GroupEditCubit(groups, auth, picker);

  const editing = GroupEditState(
    status: GroupEditStatus.editing,
    interests: interests,
    interestSlug: 'boardgame',
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '만들기는 관심사만 읽고 정원 기본 30',
    build: build,
    act: (cubit) => cubit.load(null),
    expect: () => const [
      GroupEditState(),
      GroupEditState(status: GroupEditStatus.editing, interests: interests),
    ],
    verify: (_) => verifyNever(() => groups.fetch(any())),
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '고치기는 모닥을 읽어 관심사 · 정원을 채운다',
    setUp: () =>
        when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(existing)),
    build: build,
    act: (cubit) => cubit.load('g1'),
    skip: 1,
    expect: () => [
      GroupEditState(
        status: GroupEditStatus.editing,
        interests: interests,
        group: existing,
        interestSlug: 'boardgame',
        memberLimit: 12,
      ),
    ],
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '읽기가 실패하면 loadFailed',
    setUp: () => when(
      () => groups.fetch('g1'),
    ).thenAnswer((_) async => const Err(network)),
    build: build,
    act: (cubit) => cubit.load('g1'),
    skip: 1,
    expect: () => const [
      GroupEditState(status: GroupEditStatus.loadFailed, failure: network),
    ],
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '정원은 3~100 안으로 맞춘다',
    build: build,
    seed: () => editing,
    act: (cubit) {
      cubit.setMemberLimit(1);
      cubit.setMemberLimit(150);
    },
    expect: () => [
      editing.copyWith(memberLimit: 3),
      editing.copyWith(memberLimit: 100),
    ],
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '이름이 짧으면 서버에 묻지 않고 name 칸 실패',
    build: build,
    seed: () => editing,
    act: (cubit) => cubit.save(name: '가', description: '', region: '망원동'),
    verify: (cubit) {
      expect(cubit.state.failure, isA<ValidationFailure>());
      expect((cubit.state.failure! as ValidationFailure).field, 'name');
      verifyNever(() => groups.create(any(), cover: any(named: 'cover')));
    },
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '관심사를 안 고르면 interestSlug 칸 실패',
    build: build,
    seed: () => editing.copyWith(interestSlug: null),
    act: (cubit) => cubit.save(name: '보드게임', description: '', region: '망원동'),
    verify: (cubit) => expect(
      (cubit.state.failure! as ValidationFailure).field,
      'interestSlug',
    ),
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '만들기가 성공하면 새 id 로 saved',
    setUp: () => when(
      () => groups.create(any(), cover: any(named: 'cover')),
    ).thenAnswer((_) async => const Ok(CreatedGroup(groupId: 'new'))),
    build: build,
    seed: () => editing,
    act: (cubit) => cubit.save(name: '보드게임', description: '', region: '망원동'),
    expect: () => [
      editing.copyWith(status: GroupEditStatus.saving),
      editing.copyWith(status: GroupEditStatus.saved, savedId: 'new'),
    ],
    verify: (_) => verify(
      () => groups.create(
        const GroupDraft(
          name: '보드게임',
          description: '',
          interestSlug: 'boardgame',
          region: '망원동',
        ),
        cover: any(named: 'cover'),
      ),
    ).called(1),
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '고치기는 대표사진 경로를 그대로 넘긴다',
    setUp: () => when(
      () => groups.update(
        any(),
        any(),
        coverPath: any(named: 'coverPath'),
        cover: any(named: 'cover'),
      ),
    ).thenAnswer((_) async => const Ok(null)),
    build: build,
    seed: () => editing.copyWith(group: existing),
    act: (cubit) => cubit.save(name: '보드게임', description: '소개', region: '망원동'),
    verify: (cubit) {
      expect(cubit.state.savedId, 'g1');
      verify(
        () => groups.update(
          'g1',
          any(),
          coverPath: 'g1/cover.webp',
          cover: any(named: 'cover'),
        ),
      ).called(1);
    },
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '정원을 지금 인원보다 줄이면 서버 실패를 memberLimit 칸에 둔다',
    setUp: () =>
        when(
          () => groups.update(
            any(),
            any(),
            coverPath: any(named: 'coverPath'),
            cover: any(named: 'cover'),
          ),
        ).thenAnswer(
          (_) async => const Err(
            Failure.validation(
              field: 'memberLimit',
              failureCode: FailureCode.groupLimitBelowMembers,
            ),
          ),
        ),
    build: build,
    seed: () => editing.copyWith(group: existing),
    act: (cubit) => cubit.save(name: '보드게임', description: '', region: '망원동'),
    verify: (cubit) {
      expect(cubit.state.status, GroupEditStatus.editing);
      expect(
        cubit.state.failure?.failureCode,
        FailureCode.groupLimitBelowMembers,
      );
    },
  );

  group('대표사진', () {
    final image = testImage();

    blocTest<GroupEditCubit, GroupEditState>(
      '고르면 replace 로 들고 있다',
      setUp: () => when(
        () => picker.pickFromGallery(ImageBudget.cover),
      ).thenAnswer((_) async => Ok(image)),
      build: build,
      seed: () => editing,
      act: (cubit) => cubit.pickCover(),
      expect: () => [
        editing.copyWith(pickingCover: true),
        editing.copyWith(cover: CoverChange.replace(image)),
      ],
    );

    blocTest<GroupEditCubit, GroupEditState>(
      '고르기를 닫으면 그대로',
      setUp: () => when(
        () => picker.pickFromGallery(any()),
      ).thenAnswer((_) async => const Ok(null)),
      build: build,
      seed: () => editing,
      act: (cubit) => cubit.pickCover(),
      expect: () => [editing.copyWith(pickingCover: true), editing],
    );

    blocTest<GroupEditCubit, GroupEditState>(
      '준비하지 못하면 실패를 둔다',
      setUp: () => when(() => picker.pickFromGallery(any())).thenAnswer(
        (_) async => const Err(
          Failure.unknown(failureCode: FailureCode.imagePrepareFailed),
        ),
      ),
      build: build,
      seed: () => editing,
      act: (cubit) => cubit.pickCover(),
      verify: (cubit) => expect(
        cubit.state.failure?.failureCode,
        FailureCode.imagePrepareFailed,
      ),
    );

    blocTest<GroupEditCubit, GroupEditState>(
      '지금 사진이 있으면 지우기는 remove, 방금 고른 사진이면 keep 으로 무른다',
      build: build,
      seed: () => editing.copyWith(group: existing),
      act: (cubit) => cubit.removeCover(),
      verify: (cubit) {
        expect(cubit.state.cover, const CoverChange.remove());
        expect(cubit.state.hasCover, isFalse);
      },
    );

    blocTest<GroupEditCubit, GroupEditState>(
      '새 모닥에서 고른 사진을 지우면 keep',
      build: build,
      seed: () => editing.copyWith(cover: CoverChange.replace(image)),
      act: (cubit) => cubit.removeCover(),
      verify: (cubit) => expect(cubit.state.cover, const CoverChange.keep()),
    );

    blocTest<GroupEditCubit, GroupEditState>(
      '만들기는 고른 사진을 함께 넘기고, 사진만 실패하면 coverFailure 와 함께 saved',
      setUp: () => when(() => groups.create(any(), cover: any(named: 'cover')))
          .thenAnswer(
            (_) async => const Ok(
              CreatedGroup(
                groupId: 'new',
                coverFailure: Failure.unknown(
                  failureCode: FailureCode.groupCoverUploadFailed,
                ),
              ),
            ),
          ),
      build: build,
      seed: () => editing.copyWith(cover: CoverChange.replace(image)),
      act: (cubit) => cubit.save(name: '보드게임', description: '', region: '망원동'),
      verify: (cubit) {
        expect(cubit.state.status, GroupEditStatus.saved);
        expect(cubit.state.savedId, 'new');
        expect(
          cubit.state.coverFailure?.failureCode,
          FailureCode.groupCoverUploadFailed,
        );
        verify(() => groups.create(any(), cover: image)).called(1);
      },
    );

    blocTest<GroupEditCubit, GroupEditState>(
      '고치기는 지금 경로와 바꿀 방법을 함께 넘긴다',
      setUp: () => when(
        () => groups.update(
          any(),
          any(),
          coverPath: any(named: 'coverPath'),
          cover: any(named: 'cover'),
        ),
      ).thenAnswer((_) async => const Ok(null)),
      build: build,
      seed: () =>
          editing.copyWith(group: existing, cover: const CoverChange.remove()),
      act: (cubit) => cubit.save(name: '보드게임', description: '', region: '망원동'),
      verify: (_) => verify(
        () => groups.update(
          'g1',
          any(),
          coverPath: 'g1/cover.webp',
          cover: const CoverChange.remove(),
        ),
      ).called(1),
    );
  });
}

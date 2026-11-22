import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/group_draft.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/domain/profile/entity/interest.dart';
import 'package:modak/presentation/group/cubit/group_edit_cubit.dart';
import 'package:modak/presentation/group/cubit/group_edit_state.dart';

import '../../../support/group_fixtures.dart';
import '../../../support/mocks.dart';

void main() {
  late MockGroupUseCase groups;
  late MockAuthUseCase auth;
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

  setUp(() {
    groups = MockGroupUseCase();
    auth = MockAuthUseCase();
    when(() => auth.interests()).thenAnswer((_) async => const Ok(interests));
  });

  GroupEditCubit build() => GroupEditCubit(groups, auth);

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
      verifyNever(() => groups.create(any()));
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
      () => groups.create(any()),
    ).thenAnswer((_) async => const Ok('new')),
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
      ),
    ).called(1),
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '고치기는 대표사진 경로를 그대로 넘긴다',
    setUp: () => when(
      () => groups.update(any(), any(), coverPath: any(named: 'coverPath')),
    ).thenAnswer((_) async => const Ok(null)),
    build: build,
    seed: () => editing.copyWith(group: existing),
    act: (cubit) => cubit.save(name: '보드게임', description: '소개', region: '망원동'),
    verify: (cubit) {
      expect(cubit.state.savedId, 'g1');
      verify(
        () => groups.update('g1', any(), coverPath: 'g1/cover.webp'),
      ).called(1);
    },
  );

  blocTest<GroupEditCubit, GroupEditState>(
    '정원을 지금 인원보다 줄이면 서버 실패를 memberLimit 칸에 둔다',
    setUp: () =>
        when(
          () => groups.update(any(), any(), coverPath: any(named: 'coverPath')),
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
}

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/group_search_query.dart';
import 'package:modak/domain/profile/entity/interest.dart';
import 'package:modak/presentation/explore/cubit/explore_cubit.dart';
import 'package:modak/presentation/explore/cubit/explore_state.dart';

import '../../../support/group_fixtures.dart';
import '../../../support/mocks.dart';

void main() {
  late MockGroupUseCase groups;
  late MockAuthUseCase auth;
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);
  const interests = [Interest(slug: 'boardgame', label: '보드게임')];
  final first = testGroup(id: 'g1');
  final second = testGroup(id: 'g2');

  setUpAll(() => registerFallbackValue(const GroupSearchQuery()));

  setUp(() {
    groups = MockGroupUseCase();
    auth = MockAuthUseCase();
    when(() => auth.interests()).thenAnswer((_) async => const Ok(interests));
  });

  blocTest<ExploreCubit, ExploreState>(
    '처음에 관심사와 첫 페이지를 읽는다',
    setUp: () => when(
      () => groups.search(const GroupSearchQuery()),
    ).thenAnswer((_) async => Ok(CursorPage(items: [first], nextCursor: 'c1'))),
    build: () => ExploreCubit(groups, auth),
    act: (cubit) => cubit.start(),
    verify: (cubit) {
      expect(cubit.state.status, ExploreStatus.loaded);
      expect(cubit.state.interests, interests);
      expect(cubit.state.groups, [first]);
      expect(cubit.state.canLoadMore, isTrue);
    },
  );

  blocTest<ExploreCubit, ExploreState>(
    '첫 페이지를 못 읽으면 failed',
    setUp: () => when(
      () => groups.search(any()),
    ).thenAnswer((_) async => const Err(network)),
    build: () => ExploreCubit(groups, auth),
    act: (cubit) => cubit.start(),
    verify: (cubit) {
      expect(cubit.state.status, ExploreStatus.failed);
      expect(cubit.state.failure, network);
    },
  );

  blocTest<ExploreCubit, ExploreState>(
    '끝까지 내리면 다음 페이지를 붙이고, 커서가 없으면 멈춘다',
    setUp: () => when(
      () => groups.search(any(), cursor: 'c1'),
    ).thenAnswer((_) async => Ok(CursorPage(items: [second]))),
    build: () => ExploreCubit(groups, auth),
    seed: () => ExploreState(
      status: ExploreStatus.loaded,
      groups: [first],
      nextCursor: 'c1',
    ),
    act: (cubit) async {
      await cubit.loadMore();
      await cubit.loadMore();
    },
    expect: () => [
      ExploreState(
        status: ExploreStatus.loaded,
        groups: [first],
        nextCursor: 'c1',
        isLoadingMore: true,
      ),
      ExploreState(status: ExploreStatus.loaded, groups: [first, second]),
    ],
    verify: (_) => verify(() => groups.search(any(), cursor: 'c1')).called(1),
  );

  blocTest<ExploreCubit, ExploreState>(
    '다음 페이지가 실패하면 목록을 두고 다시 시도를 기다린다',
    setUp: () => when(
      () => groups.search(any(), cursor: 'c1'),
    ).thenAnswer((_) async => const Err(network)),
    build: () => ExploreCubit(groups, auth),
    seed: () => ExploreState(
      status: ExploreStatus.loaded,
      groups: [first],
      nextCursor: 'c1',
    ),
    act: (cubit) async {
      await cubit.loadMore();
      await cubit.loadMore(); // 실패 뒤에는 저절로 다시 부르지 않는다.
    },
    verify: (cubit) {
      expect(cubit.state.groups, [first]);
      expect(cubit.state.loadMoreFailure, network);
      expect(cubit.state.canLoadMore, isFalse);
      verify(() => groups.search(any(), cursor: 'c1')).called(1);
    },
  );

  blocTest<ExploreCubit, ExploreState>(
    '관심사 칩은 하나만 — 같은 칩을 다시 누르면 푼다',
    setUp: () => when(
      () => groups.search(any()),
    ).thenAnswer((_) async => const Ok(CursorPage(items: []))),
    build: () => ExploreCubit(groups, auth),
    act: (cubit) async {
      await cubit.selectInterest('boardgame');
      await cubit.selectInterest('boardgame');
    },
    verify: (cubit) {
      verify(
        () => groups.search(const GroupSearchQuery(interestSlug: 'boardgame')),
      ).called(1);
      verify(() => groups.search(const GroupSearchQuery())).called(1);
      expect(cubit.state.query.interestSlug, isNull);
    },
  );

  blocTest<ExploreCubit, ExploreState>(
    '이름 · 동네는 앞뒤 공백을 지우고 빈 칸은 조건에서 뺀다',
    setUp: () => when(
      () => groups.search(any()),
    ).thenAnswer((_) async => const Ok(CursorPage(items: []))),
    build: () => ExploreCubit(groups, auth),
    act: (cubit) => cubit.submitText(keyword: ' 보드 ', region: '  '),
    verify: (_) => verify(
      () => groups.search(const GroupSearchQuery(keyword: '보드')),
    ).called(1),
  );

  group('refresh', () {
    final seeded = ExploreState(
      status: ExploreStatus.loaded,
      groups: [first],
      nextCursor: 'c1',
    );

    blocTest<ExploreCubit, ExploreState>(
      '목록을 지우지 않고 첫 페이지로 바꾼다',
      setUp: () => when(
        () => groups.search(const GroupSearchQuery()),
      ).thenAnswer((_) async => Ok(CursorPage(items: [second, first]))),
      build: () => ExploreCubit(groups, auth),
      seed: () => seeded,
      act: (cubit) => cubit.refresh(),
      expect: () => [
        seeded.copyWith(groups: [second, first], nextCursor: null),
      ],
    );

    blocTest<ExploreCubit, ExploreState>(
      '실패하면 보이는 목록을 그대로 둔다',
      setUp: () => when(
        () => groups.search(any()),
      ).thenAnswer((_) async => const Err(network)),
      build: () => ExploreCubit(groups, auth),
      seed: () => seeded,
      act: (cubit) => cubit.refresh(),
      expect: () => const <ExploreState>[],
    );

    blocTest<ExploreCubit, ExploreState>(
      '첫 읽기 중이면 묻지 않는다',
      build: () => ExploreCubit(groups, auth),
      act: (cubit) => cubit.refresh(),
      verify: (_) => verifyNever(() => groups.search(any())),
    );
  });
}

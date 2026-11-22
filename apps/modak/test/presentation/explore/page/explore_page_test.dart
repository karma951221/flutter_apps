import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/group_search_query.dart';
import 'package:modak/domain/profile/entity/interest.dart';
import 'package:modak/presentation/explore/cubit/explore_cubit.dart';
import 'package:modak/presentation/explore/page/explore_page.dart';

import '../../../support/group_fixtures.dart';
import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockGroupUseCase groups;
  late MockAuthUseCase auth;
  late int creates;
  late List<String> opened;

  setUpAll(() => registerFallbackValue(const GroupSearchQuery()));

  setUp(() {
    groups = MockGroupUseCase();
    auth = MockAuthUseCase();
    creates = 0;
    opened = [];
    when(() => auth.interests()).thenAnswer(
      (_) async => const Ok([Interest(slug: 'boardgame', label: '보드게임')]),
    );
    getIt.registerFactory<ExploreCubit>(() => ExploreCubit(groups, auth));
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester tester) => pumpApp(
    tester,
    ExplorePage(onOpenGroup: opened.add, onCreateGroup: () => creates++),
  );

  testWidgets('맞는 모닥이 없으면 빈 상태와 만들기를 보인다', (tester) async {
    when(
      () => groups.search(any()),
    ).thenAnswer((_) async => const Ok(CursorPage(items: [])));
    await pump(tester);

    expect(find.text(ExplorePage.emptyMessage), findsOneWidget);
    await tester.tap(find.byKey(const Key('explore-empty-create')));
    expect(creates, 1);
  });

  testWidgets('목록을 보이고, 줄을 누르면 모닥을 연다 · 칩을 누르면 다시 찾는다', (tester) async {
    when(
      () => groups.search(any()),
    ).thenAnswer((_) async => Ok(CursorPage(items: [testGroup(id: 'g1')])));
    await pump(tester);

    expect(find.text('망원 보드게임'), findsOneWidget);
    await tester.tap(find.byKey(const Key('explore-group-g1')));
    expect(opened, ['g1']);

    await tester.tap(find.byKey(const Key('interest-boardgame')));
    await tester.pumpAndSettle();
    verify(
      () => groups.search(const GroupSearchQuery(interestSlug: 'boardgame')),
    ).called(1);
  });
}

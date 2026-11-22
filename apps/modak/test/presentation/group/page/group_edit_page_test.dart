import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/group_draft.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/domain/profile/entity/interest.dart';
import 'package:modak/presentation/group/cubit/group_edit_cubit.dart';
import 'package:modak/presentation/group/page/group_edit_page.dart';

import '../../../support/group_fixtures.dart';
import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockGroupUseCase groups;
  late MockAuthUseCase auth;
  late List<String> saved;

  setUpAll(
    () => registerFallbackValue(
      const GroupDraft(name: '', interestSlug: '', region: ''),
    ),
  );

  setUp(() {
    groups = MockGroupUseCase();
    auth = MockAuthUseCase();
    saved = [];
    when(() => auth.interests()).thenAnswer(
      (_) async => const Ok([
        Interest(slug: 'boardgame', label: '보드게임'),
        Interest(slug: 'running', label: '러닝'),
      ]),
    );
    getIt.registerFactory<GroupEditCubit>(() => GroupEditCubit(groups, auth));
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester tester, {String? groupId}) =>
      pumpApp(tester, GroupEditPage(groupId: groupId, onSaved: saved.add));

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('group-save')));
    await tester.tap(find.byKey(const Key('group-save')));
    await tester.pumpAndSettle();
  }

  testWidgets('이름이 짧으면 이름 칸 아래에 문구, 서버에 묻지 않는다', (tester) async {
    await pump(tester);

    await tester.enterText(find.byKey(const Key('group-name')), '가');
    await tester.enterText(find.byKey(const Key('group-region')), '망원동');
    await tester.tap(find.byKey(const Key('interest-boardgame')));
    await save(tester);

    final field = tester.widget<TextField>(find.byKey(const Key('group-name')));
    expect(field.decoration?.errorText, isNotNull);
    verifyNever(() => groups.create(any()));
    expect(saved, isEmpty);
  });

  testWidgets('관심사를 안 고르면 관심사 아래에 문구', (tester) async {
    await pump(tester);

    await tester.enterText(find.byKey(const Key('group-name')), '보드게임 모닥');
    await tester.enterText(find.byKey(const Key('group-region')), '망원동');
    await save(tester);

    expect(find.byKey(const Key('group-interest-error')), findsOneWidget);
    verifyNever(() => groups.create(any()));
  });

  testWidgets('기본 정원 30 에서 한 명 늘려 만들면 31 로 보내고 onSaved', (tester) async {
    when(() => groups.create(any())).thenAnswer((_) async => const Ok('new'));
    // 폼 전체가 한 화면에 들어오게 키운다(정원 버튼이 주 버튼에 가리지 않게).
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester);

    expect(find.text('30명'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('group-name')), '보드게임 모닥');
    await tester.enterText(find.byKey(const Key('group-region')), '망원동');
    await tester.tap(find.byKey(const Key('interest-running')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('member-limit-plus')));
    await tester.pump();
    await save(tester);

    verify(
      () => groups.create(
        const GroupDraft(
          name: '보드게임 모닥',
          description: '',
          interestSlug: 'running',
          region: '망원동',
          memberLimit: 31,
        ),
      ),
    ).called(1);
    expect(saved, ['new']);
  });

  testWidgets('고치기는 지금 값을 채워 두고 대표사진 경로를 그대로 넘긴다', (tester) async {
    when(() => groups.fetch('g1')).thenAnswer(
      (_) async =>
          Ok(testGroup(myRole: GroupRole.owner, coverPath: 'g1/cover.webp')),
    );
    when(
      () => groups.update(any(), any(), coverPath: any(named: 'coverPath')),
    ).thenAnswer((_) async => const Ok(null));
    await pump(tester, groupId: 'g1');

    expect(find.text('모닥 고치기'), findsOneWidget);
    expect(find.text('망원 보드게임'), findsOneWidget);
    await save(tester);

    verify(
      () => groups.update('g1', any(), coverPath: 'g1/cover.webp'),
    ).called(1);
    expect(saved, ['g1']);
  });
}

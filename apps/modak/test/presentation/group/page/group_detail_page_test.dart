import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/group.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/presentation/group/cubit/group_detail_cubit.dart';
import 'package:modak/presentation/group/page/group_detail_page.dart';

import '../../../support/group_fixtures.dart';
import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockGroupUseCase groups;
  late MockEventUseCase events;
  late MockAuthUseCase auth;
  late List<String> calls;

  setUp(() {
    groups = MockGroupUseCase();
    events = MockEventUseCase();
    auth = MockAuthUseCase();
    calls = [];
    when(() => auth.currentUserId).thenReturn('me');
    when(
      () => events.upcoming('g1'),
    ).thenAnswer((_) async => Ok([testEvent()]));
    getIt.registerFactory<GroupDetailCubit>(
      () => GroupDetailCubit(groups, events, auth),
    );
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester tester, Group group) async {
    when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(group));
    await pumpApp(
      tester,
      GroupDetailPage(
        groupId: 'g1',
        onOpenChat: () => calls.add('chat'),
        onEdit: () => calls.add('edit'),
        onOpenMembers: () => calls.add('members'),
        onCreateEvent: () => calls.add('newEvent'),
        onOpenEvent: (id) => calls.add('event:$id'),
        onOpenUser: (id) => calls.add('user:$id'),
        onSignIn: () => calls.add('signIn'),
        onLeft: () => calls.add('left'),
      ),
    );
  }

  Finder button(String key) => find.byKey(Key(key));

  Future<List<String>> menuLabels(WidgetTester tester) async {
    await tester.tap(button('group-menu'));
    await tester.pumpAndSettle();
    final labels = [
      for (final label in ['고치기', '모닥 끄기', '자리 뜨기', '신고'])
        if (find.text(label).evaluate().isNotEmpty) label,
    ];
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();
    return labels;
  }

  testWidgets('손님: 곁에 앉기를 누르면 로그인으로, 메뉴 없음', (tester) async {
    when(() => auth.currentUserId).thenReturn(null);
    await pump(tester, testGroup());

    expect(find.text(GroupDetailPage.joinLabel), findsOneWidget);
    expect(find.text('다가오는 불'), findsNothing);
    await tester.tap(button('group-join'));
    expect(calls, ['signIn']);
    verifyNever(() => groups.join(any()));
    expect(find.byKey(const Key('group-menu')), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsNothing);
  });

  testWidgets('비멤버: 곁에 앉으면 이야기하러 가기로 바뀐다', (tester) async {
    await pump(tester, testGroup());
    when(() => groups.join('g1')).thenAnswer((_) async {
      when(
        () => groups.fetch('g1'),
      ).thenAnswer((_) async => Ok(testGroup(myRole: GroupRole.member)));
      return const Ok(null);
    });

    expect(await menuLabels(tester), ['신고']);
    await tester.tap(button('group-join'));
    await tester.pumpAndSettle();

    expect(find.text(GroupDetailPage.chatLabel), findsOneWidget);
    expect(find.text('곁에 앉았어요'), findsOneWidget);
  });

  testWidgets('정원이 차면 잠긴 "자리가 다 찼어요"', (tester) async {
    await pump(tester, testGroup(memberCount: 30, memberLimit: 30));

    expect(find.text(GroupDetailPage.fullLabel), findsOneWidget);
    final filled = tester.widget<FilledButton>(
      find.descendant(
        of: button('group-join'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(filled.onPressed, isNull);
  });

  testWidgets('멤버: 이야기하러 가기 · 다가오는 불 · 불 지피기 · 자리 뜨기', (tester) async {
    await pump(tester, testGroup(myRole: GroupRole.member));

    await tester.tap(button('group-open-chat'));
    await tester.tap(button('group-create-event'));
    await tester.tap(button('group-event-e1'));
    await tester.tap(button('group-members'));
    expect(calls, ['chat', 'newEvent', 'event:e1', 'members']);
    expect(await menuLabels(tester), ['자리 뜨기', '신고']);
  });

  testWidgets('멤버: 자리 뜨기는 확인을 받은 뒤 보내고 화면을 닫는다', (tester) async {
    when(() => groups.leave('g1')).thenAnswer((_) async => const Ok(null));
    await pump(tester, testGroup(myRole: GroupRole.member));

    await tester.tap(button('group-menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('자리 뜨기'));
    await tester.pumpAndSettle();
    expect(find.text('자리를 뜰까요?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '자리 뜨기'));
    await tester.pumpAndSettle();

    verify(() => groups.leave('g1')).called(1);
    expect(calls, ['left']);
  });

  testWidgets('모닥지기: 고치기 · 모닥 끄기(자리 뜨기 없음)', (tester) async {
    await pump(tester, testGroup(myRole: GroupRole.owner));

    expect(find.text(GroupDetailPage.chatLabel), findsOneWidget);
    expect(await menuLabels(tester), ['고치기', '모닥 끄기']);
  });

  testWidgets('모닥지기: 모닥을 끄면 꺼진 모닥 띠가 보인다', (tester) async {
    await pump(tester, testGroup(myRole: GroupRole.owner));
    when(() => groups.close('g1')).thenAnswer((_) async {
      when(() => groups.fetch('g1')).thenAnswer(
        (_) async => Ok(testGroup(myRole: GroupRole.owner, isClosed: true)),
      );
      return const Ok(null);
    });

    await tester.tap(button('group-menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('모닥 끄기'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '모닥 끄기'));
    await tester.pumpAndSettle();

    expect(button('group-closed-banner'), findsOneWidget);
    expect(button('group-create-event'), findsNothing);
  });

  testWidgets('꺼진 모닥: 안내 띠, 불 지피기 없음, 채팅은 읽으러 들어간다', (tester) async {
    await pump(tester, testGroup(myRole: GroupRole.member, isClosed: true));

    expect(find.text(GroupDetailPage.closedMessage), findsOneWidget);
    expect(button('group-create-event'), findsNothing);
    expect(button('group-join'), findsNothing);
    expect(button('group-open-chat'), findsOneWidget);
  });
}

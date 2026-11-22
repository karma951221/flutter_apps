import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/presentation/profile/page/me_page.dart';
import 'package:modak/presentation/session/cubit/session_cubit.dart';

import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockAuthUseCase auth;
  late StreamController<String?> users;
  late int edits, blocked, signOuts;

  const profile = ModakProfile(
    userId: 'u1',
    nickname: '모닥이',
    region: '망원동',
    bio: '보드게임 좋아해요',
    ageConfirmed: true,
  );

  setUp(() {
    auth = MockAuthUseCase();
    users = StreamController<String?>();
    edits = blocked = signOuts = 0;
    when(() => auth.authStateChanges()).thenAnswer((_) => users.stream);
    when(
      () => auth.fetchMyProfile(),
    ).thenAnswer((_) async => const Ok(profile));
  });
  // 듣는 쪽이 없으면 close 가 끝나지 않아 기다리지 않는다.
  tearDown(() => unawaited(users.close()));

  Future<void> pump(WidgetTester tester) async {
    final session = SessionCubit(auth);
    addTearDown(session.close);
    users.add('u1');
    await pumpApp(
      tester,
      MePage(
        onEditProfile: () => edits++,
        onOpenBlocked: () => blocked++,
        onSignOut: () => signOuts++,
      ),
      session: session,
    );
  }

  testWidgets('내 프로필 요약과 메뉴를 보인다', (tester) async {
    await pump(tester);

    expect(find.text('모닥이'), findsOneWidget);
    expect(find.text('망원동'), findsOneWidget);
    expect(find.text('보드게임 좋아해요'), findsOneWidget);

    await tester.tap(find.byKey(const Key('me-edit-profile')));
    await tester.tap(find.byKey(const Key('me-blocked')));
    expect(edits, 1);
    expect(blocked, 1);
  });

  testWidgets('로그아웃은 확인을 받은 뒤에만 부른다', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('me-sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('로그아웃할까요?'), findsOneWidget);

    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(signOuts, 0);

    await tester.tap(find.byKey(const Key('me-sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '로그아웃'));
    await tester.pumpAndSettle();
    expect(signOuts, 1);
  });
}

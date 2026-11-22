import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/presentation/profile/cubit/blocked_users_cubit.dart';
import 'package:modak/presentation/profile/page/blocked_users_page.dart';

import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockSafetyUseCase safety;
  late MockAuthUseCase auth;

  setUp(() {
    safety = MockSafetyUseCase();
    auth = MockAuthUseCase();
    getIt.registerFactory<BlockedUsersCubit>(
      () => BlockedUsersCubit(safety, auth),
    );
  });
  tearDown(getIt.reset);

  // Scaffold body 는 느슨한 제약이라 AppPlaceholder 를 그대로 두면 왼쪽 위에
  // 붙는다(2026-11-22 에뮬레이터 스모크).
  testWidgets('빈 목록 안내는 화면 가운데에 놓인다', (tester) async {
    when(() => safety.blockedUserIds()).thenAnswer((_) async => const Ok({}));

    await pumpApp(tester, const BlockedUsersPage());

    expect(find.text('차단한 사람이 없어요'), findsOneWidget);
    final body = tester.getRect(find.byType(Scaffold));
    final placeholder = tester.getCenter(find.byType(AppPlaceholder));
    expect(placeholder.dx, closeTo(body.center.dx, 1));
    expect(placeholder.dy, greaterThan(body.height / 3));
  });
}

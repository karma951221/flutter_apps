import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/core/splash/splash_seen_store.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/presentation/session/cubit/session_cubit.dart';
import 'package:modak/presentation/splash/page/splash_page.dart';
import 'package:modak/presentation/splash/widget/campfire_scene.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockAuthUseCase auth;
  late StreamController<String?> users;
  late MemorySplashSeenStore store;
  late int finished;

  const ready = ModakProfile(userId: 'u1', nickname: '모닥이', ageConfirmed: true);

  setUp(() {
    auth = MockAuthUseCase();
    users = StreamController<String?>();
    store = MemorySplashSeenStore();
    finished = 0;
    when(() => auth.authStateChanges()).thenAnswer((_) => users.stream);
    when(() => auth.currentUserId).thenReturn('u1');
    when(() => auth.fetchMyProfile()).thenAnswer((_) async => const Ok(ready));
    getIt.registerSingleton<SplashSeenStore>(store);
  });
  tearDown(() async {
    unawaited(users.close());
    await getIt.reset();
  });

  Future<SessionCubit> pump(
    WidgetTester tester, {
    bool disableAnimations = false,
  }) async {
    final session = SessionCubit(auth);
    addTearDown(session.close);
    await pumpApp(
      tester,
      SplashPage(onFinished: () => finished++),
      session: session,
      disableAnimations: disableAnimations,
      settle: false,
    );
    return session;
  }

  double textOpacity(WidgetTester tester) => tester
      .widget<Opacity>(
        find.ancestor(
          of: find.text(SplashPage.tagline),
          matching: find.byType(Opacity),
        ),
      )
      .opacity;

  testWidgets('애니메이션 줄이기면 완성된 장면을 바로 그리고 세션을 알면 끝낸다', (tester) async {
    await pump(tester, disableAnimations: true);
    await tester.pump();

    expect(textOpacity(tester), 1);
    final painter =
        tester
                .widget<CustomPaint>(find.byKey(const Key('splash-scene')))
                .painter
            as CampfirePainter;
    expect(painter.progress, 1);
    expect(painter.flicker, 0);
    // 세션을 아직 모른다 — 기다린다.
    expect(finished, 0);

    users.add(null);
    await tester.pump();

    expect(finished, 1);
    expect(store.seen, isTrue);
  });

  testWidgets('첫 실행은 2.5초를 끝까지 보여준다(세션을 먼저 알아도)', (tester) async {
    await pump(tester);
    users.add('u1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));

    expect(finished, 0);
    expect(textOpacity(tester), lessThan(1));

    await tester.pump(const Duration(milliseconds: 1100));

    expect(finished, 1);
    expect(store.seen, isTrue);
  });

  testWidgets('두 번째 실행부터는 약 1초로 줄인다', (tester) async {
    store.seen = true;
    await pump(tester);
    users.add(null);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));

    expect(finished, 1);
  });

  testWidgets('첫 프로필 읽기가 실패하면 다시 시도를 띄우고, 성공하면 끝낸다', (tester) async {
    var calls = 0;
    when(() => auth.fetchMyProfile()).thenAnswer(
      (_) async => calls++ == 0
          ? const Err(
              Failure.network(failureCode: FailureCode.networkUnavailable),
            )
          : const Ok(ready),
    );
    await pump(tester, disableAnimations: true);
    users.add('u1');
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('splash-retry')), findsOneWidget);
    expect(finished, 0);

    await tester.tap(find.byKey(const Key('splash-retry')));
    await tester.pump();
    await tester.pump();

    expect(finished, 1);
  });

  test('시간표 — 앞 둘이 먼저, 넷이 다 앉으면 불빛 원이 가장 크다', () {
    expect(CampfireTimeline.person(0, 0), 0);
    expect(CampfireTimeline.person(1, 3), 1);
    expect(CampfireTimeline.person(0.2, 0), greaterThan(0));
    expect(CampfireTimeline.person(0.2, 2), 0);
    expect(CampfireTimeline.glow(0), closeTo(0.55, 1e-9));
    expect(CampfireTimeline.glow(1), closeTo(1, 1e-9));
    expect(CampfireTimeline.text(0.5), 0);
    expect(CampfireTimeline.text(1), 1);
  });
}

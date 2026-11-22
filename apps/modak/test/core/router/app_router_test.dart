import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/core/router/app_router.dart';
import 'package:modak/core/splash/splash_seen_store.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/presentation/auth/cubit/auth_form_cubit.dart';
import 'package:modak/presentation/auth/page/sign_in_page.dart';
import 'package:modak/domain/group/entity/group_search_query.dart';
import 'package:modak/presentation/explore/cubit/explore_cubit.dart';
import 'package:modak/presentation/explore/page/explore_page.dart';
import 'package:modak/presentation/group/cubit/group_detail_cubit.dart';
import 'package:modak/presentation/group/cubit/group_edit_cubit.dart';
import 'package:modak/presentation/group/page/group_detail_page.dart';
import 'package:modak/presentation/group/page/group_edit_page.dart';
import 'package:modak/presentation/home/cubit/home_cubit.dart';
import 'package:modak/presentation/home/page/home_page.dart';
import 'package:modak/presentation/profile/page/me_page.dart';
import 'package:modak/presentation/session/cubit/session_cubit.dart';
import 'package:modak/presentation/theme/modak_theme.dart';

import '../../support/fakes.dart';
import '../../support/group_fixtures.dart';
import '../../support/mocks.dart';

void main() {
  late MockAuthUseCase auth;
  late MockGroupUseCase groups;
  late StreamController<String?> users;
  String? currentUser;

  const ready = ModakProfile(userId: 'u1', nickname: '모닥이', ageConfirmed: true);

  setUp(() {
    auth = MockAuthUseCase();
    users = StreamController<String?>();
    when(() => auth.authStateChanges()).thenAnswer((_) => users.stream);
    currentUser = 'u1';
    when(() => auth.currentUserId).thenAnswer((_) => currentUser);
    when(() => auth.fetchMyProfile()).thenAnswer((_) async => const Ok(ready));
    getIt
      ..registerSingleton<SplashSeenStore>(MemorySplashSeenStore())
      ..registerFactory<AuthFormCubit>(() => AuthFormCubit(auth));
    // 탭 화면(내 모닥 · 찾기)은 빈 목록으로 띄운다.
    groups = MockGroupUseCase();
    final events = MockEventUseCase();
    when(() => groups.myGroups()).thenAnswer((_) async => const Ok([]));
    when(
      () => groups.search(const GroupSearchQuery()),
    ).thenAnswer((_) async => const Ok(CursorPage(items: [])));
    when(() => auth.interests()).thenAnswer((_) async => const Ok([]));
    getIt
      ..registerFactory<HomeCubit>(() => HomeCubit(groups, events))
      ..registerFactory<ExploreCubit>(() => ExploreCubit(groups, auth))
      ..registerFactory<GroupDetailCubit>(
        () => GroupDetailCubit(groups, events, auth),
      );
  });
  tearDown(() async {
    unawaited(users.close());
    await getIt.reset();
  });

  Future<GoRouter> pump(WidgetTester tester, String? user) async {
    final session = SessionCubit(auth);
    addTearDown(session.close);
    final router = createRouter(session: session);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider.value(
        value: session,
        child: MaterialApp.router(
          theme: ModakTheme.light(),
          locale: const Locale('ko'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    users.add(user);
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('로그인 안 했으면 스플래시 뒤 찾기 탭', (tester) async {
    await pump(tester, null);

    expect(find.byType(ExplorePage), findsOneWidget);
  });

  testWidgets('준비된 사람은 스플래시 뒤 내 모닥 탭, 나 탭으로 옮길 수 있다', (tester) async {
    await pump(tester, 'u1');

    expect(find.byType(HomePage), findsOneWidget);

    await tester.tap(find.text('나'));
    await tester.pumpAndSettle();

    expect(find.byType(MePage), findsOneWidget);
  });

  testWidgets('손님이 나 탭을 누르면 로그인을 올린다', (tester) async {
    await pump(tester, null);

    await tester.tap(find.text('나'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInPage), findsOneWidget);
  });

  testWidgets('손님이 막힌 경로로 가면 from 을 단 로그인으로', (tester) async {
    final router = await pump(tester, null);

    router.go(ModakPaths.groupChat('g1'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInPage), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      ModakPaths.signInFrom(ModakPaths.groupChat('g1')),
    );
  });

  testWidgets('내 모닥 탭은 다시 보일 때 목록을 다시 읽는다', (tester) async {
    await pump(tester, 'u1');
    verify(() => groups.myGroups()).called(1);

    await tester.tap(find.text('찾기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('내 모닥'));
    await tester.pumpAndSettle();

    verify(() => groups.myGroups()).called(1);
  });

  testWidgets('위 화면을 닫고 내 모닥으로 돌아오면 다시 읽는다', (tester) async {
    when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(testGroup()));
    final router = await pump(tester, 'u1');
    verify(() => groups.myGroups()).called(1);

    unawaited(router.push(ModakPaths.group('g1')));
    await tester.pumpAndSettle();
    expect(find.byType(GroupDetailPage), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    verify(() => groups.myGroups()).called(1);
  });

  testWidgets('모닥 상세를 닫고 찾기로 돌아오면 목록을 둔 채 다시 읽는다', (tester) async {
    currentUser = null;
    when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(testGroup()));
    final router = await pump(tester, null);
    verify(() => groups.search(const GroupSearchQuery())).called(1);

    unawaited(router.push(ModakPaths.group('g1')));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    verify(() => groups.search(const GroupSearchQuery())).called(1);
  });

  testWidgets('손님이 모닥 상세에서 로그인하고 돌아오면 곁에 앉기가 된다', (tester) async {
    currentUser = null;
    when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(testGroup()));
    when(() => groups.join('g1')).thenAnswer((_) async => const Ok(null));
    final router = await pump(tester, null);

    unawaited(router.push(ModakPaths.group('g1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('group-join')));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);

    // 로그인 화면이 하는 일: 로그인 → 세션 준비 → 닫기.
    currentUser = 'u1';
    users.add('u1');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('group-join')));
    await tester.pumpAndSettle();

    verify(() => groups.join('g1')).called(1);
  });

  group('손님이 올린 로그인 뒤 from 으로', () {
    Future<void> signIn(WidgetTester tester) async {
      when(() => auth.signIn(any(), any())).thenAnswer((_) async {
        currentUser = 'u1';
        return const Ok(null);
      });
      await tester.enterText(find.byKey(const Key('sign-in-email')), 'a@b.co');
      await tester.enterText(
        find.byKey(const Key('sign-in-password')),
        'password1',
      );
      await tester.tap(find.byKey(const Key('sign-in-submit')));
      await tester.pumpAndSettle();
    }

    testWidgets('찾기에서 모닥 만들기 → 로그인 → 모닥 만들기 화면', (tester) async {
      currentUser = null;
      getIt.registerFactory<GroupEditCubit>(
        () => GroupEditCubit(groups, auth, MockImagePicker()),
      );
      final router = await pump(tester, null);

      await tester.tap(find.byKey(const Key('explore-create-group')));
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);

      await signIn(tester);

      expect(find.byType(GroupEditPage), findsOneWidget);
      expect(router.state.uri.path, ModakPaths.newGroup);
      // 뒤로 가면 찾기로 돌아온다(로그인 화면은 남지 않는다).
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ExplorePage), findsOneWidget);
    });

    testWidgets('모닥 상세에서 곁에 앉기 → 로그인 → 같은 상세(다시 올리지 않는다)', (tester) async {
      currentUser = null;
      when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(testGroup()));
      final router = await pump(tester, null);
      unawaited(router.push(ModakPaths.group('g1')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('group-join')));
      await tester.pumpAndSettle();
      await signIn(tester);

      expect(router.state.uri.path, ModakPaths.group('g1'));
      expect(
        router.routerDelegate.currentConfiguration.matches.length,
        2,
        reason: '찾기 위에 상세 하나만',
      );
    });

    testWidgets('나 탭 → 로그인 → 나 탭', (tester) async {
      currentUser = null;
      final router = await pump(tester, null);

      await tester.tap(find.text('나'));
      await tester.pumpAndSettle();
      await signIn(tester);

      expect(find.byType(MePage), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        ModakPaths.me,
      );
    });
  });
}

import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/auth/page/onboarding_page.dart';
import '../../presentation/auth/page/sign_in_page.dart';
import '../../presentation/auth/page/sign_up_page.dart';
import '../../presentation/chat/page/chat_page.dart';
import '../../presentation/common/widget/modak_home_shell.dart';
import '../../presentation/event/page/event_detail_page.dart';
import '../../presentation/event/page/event_new_page.dart';
import '../../presentation/explore/page/explore_page.dart';
import '../../presentation/group/page/group_detail_page.dart';
import '../../presentation/group/page/group_edit_page.dart';
import '../../presentation/group/page/group_members_page.dart';
import '../../presentation/home/page/home_page.dart';
import '../../presentation/profile/page/blocked_users_page.dart';
import '../../presentation/profile/page/me_page.dart';
import '../../presentation/profile/page/user_profile_page.dart';
import '../../presentation/session/cubit/session_cubit.dart';
import '../../presentation/session/cubit/session_state.dart';
import '../../presentation/splash/page/splash_page.dart';
import 'auth_gate.dart';
import 'modak_paths.dart';
import 'path_signals.dart';
import 'session_refresh.dart';

export 'modak_paths.dart';

/// 모닥 라우터(design.md §2). 홈 셸은 탭 3개(`StatefulShellRoute.indexedStack`), 셸 밖
/// 화면은 탭 위로 push 한다. 페이지는 콜백만 받고 `context.push` · `go` 는 여기서만 부른다.
///
/// [session] 은 앱 전역 세션이다. 상태가 바뀔 때마다 [AuthGate] 가 다시 돈다.
GoRouter createRouter({
  required SessionCubit session,
  String initialLocation = ModakPaths.splash,
}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final refresh = SessionRefresh(session);
  final userChange = SessionUserChange(session);
  // 화면이 다시 보일 때(탭 다시 고름 · 위 화면을 닫고 돌아옴) 다시 읽게 하는 경로별 신호.
  final shown = PathSignals();

  late final GoRouter router;

  bool isGuest() => session.state is SessionSignedOut;

  /// 셸 밖 화면을 닫는다. 바로 열려 아래가 없으면 [fallback] 으로 간다.
  void close(BuildContext context, {String fallback = ModakPaths.home}) {
    if (!context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallback);
    }
  }

  /// 로그인 뒤: 세션을 다시 읽고 `from`(앱 안 경로만)으로 보낸다. 프로필이 준비 안 됐으면
  /// 게이트가 시작하기로 돌린다.
  ///
  /// - 바로 열렸으면(게이트가 돌린 경우) `from` 또는 내 모닥으로 `go`
  /// - 손님이 탭 위로 올렸으면 로그인을 닫고, 아래 화면이 `from` 이 아니면 그리로 간다 —
  ///   탭(내 모닥 · 나)은 탭을 바꾸고, 그 밖(모닥 만들기 · 불 상세 …)은 위로 올린다.
  ///   아래 화면이 곧 `from`(모닥 상세에서 곁에 앉기)이면 닫기만 한다
  Future<void> finishSignIn(BuildContext context, String? from) async {
    await session.refresh();
    if (!context.mounted) return;
    if (session.state is! SessionReady) return;
    final target = ModakPaths.safeFrom(from);
    if (!context.canPop()) {
      context.go(target ?? ModakPaths.home);
      return;
    }
    context.pop();
    if (target == null) return;
    // push 로 올린 화면까지 본 맨 위 경로(currentConfiguration.uri 는 밑 경로만 준다).
    final below = router.state.uri.path;
    if (Uri.parse(target).path == below) return;
    if (ModakPaths.isTab(target)) {
      router.go(target);
    } else {
      unawaited(router.push(target));
    }
  }

  /// 가입 뒤: 세션을 다시 읽고 시작하기(동네 · 관심사)에 들른다.
  Future<void> finishSignUp(BuildContext context) async {
    await session.refresh();
    if (!context.mounted) return;
    context.go(ModakPaths.onboarding);
  }

  /// 로그아웃 뒤 찾기로. 준비된 사람은 찾기로 먼저 옮기고 세션을 내린다 — 반대 순서면
  /// 게이트가 지금 탭(나)을 로그인으로 돌려 버린다. 시작하기 중인 사람은 찾기로 갈 수 없어
  /// (게이트가 시작하기로 되돌린다) 세션을 먼저 내리고 옮긴다.
  Future<void> signOut(BuildContext context) async {
    if (session.state is SessionReady) {
      context.go(ModakPaths.explore);
      await session.signOut();
      return;
    }
    if (await session.signOut() case Ok()) router.go(ModakPaths.explore);
  }

  /// 로그인이 필요한 곳으로 가려는 손님은 로그인을 탭 위로 올린다.
  void pushOrSignIn(BuildContext context, String location) {
    if (isGuest() && !AuthGate.isOpenToGuests(Uri.parse(location).path)) {
      context.push(ModakPaths.signInFrom(location));
    } else {
      context.push(location);
    }
  }

  router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (_, state) => AuthGate.resolve(session.state, state.uri),
    routes: [
      GoRoute(
        path: ModakPaths.splash,
        builder: (context, _) => SplashPage(
          onFinished: () => context.go(AuthGate.firstLocation(session.state)),
        ),
      ),
      GoRoute(
        path: ModakPaths.signIn,
        builder: (context, state) {
          final from = state.uri.queryParameters['from'];
          return SignInPage(
            onSignedIn: () => finishSignIn(context, from),
            onOpenSignUp: () =>
                context.pushReplacement(ModakPaths.signUpFrom(from)),
          );
        },
      ),
      GoRoute(
        path: ModakPaths.signUp,
        builder: (context, state) {
          final from = ModakPaths.safeFrom(state.uri.queryParameters['from']);
          return SignUpPage(
            onSignedUp: () => finishSignUp(context),
            onOpenSignIn: () => context.pushReplacement(
              from == null ? ModakPaths.signIn : ModakPaths.signInFrom(from),
            ),
          );
        },
      ),
      GoRoute(
        path: ModakPaths.onboarding,
        builder: (context, _) {
          // 이미 준비된 사람(가입 직후 들른 경우)은 건너뛸 수 있고, 아직이면 로그아웃만 열어 둔다.
          final ready = session.state is SessionReady;
          return OnboardingPage(
            onDone: () async {
              await session.refresh();
              if (context.mounted) context.go(ModakPaths.home);
            },
            onSkip: ready ? () => context.go(ModakPaths.home) : null,
            onSignOut: ready ? null : () => signOut(context),
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ModakHomeShell(
          currentIndex: shell.currentIndex,
          onSelect: (index) {
            // 손님이 내 모닥 · 나를 누르면 탭을 바꾸지 않고 로그인을 올린다.
            if (isGuest() && index != ModakHomeShell.exploreIndex) {
              context.push(
                ModakPaths.signInFrom(
                  index == ModakHomeShell.homeIndex
                      ? ModakPaths.home
                      : ModakPaths.me,
                ),
              );
              return;
            }
            shell.goBranch(index, initialLocation: index == shell.currentIndex);
          },
          child: shell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ModakPaths.home,
                builder: (context, _) => HomePage(
                  refreshOn: shown.of(ModakPaths.home),
                  reloadOn: userChange,
                  onOpenGroup: (id) => context.push(ModakPaths.group(id)),
                  onOpenEvent: (id) => context.push(ModakPaths.event(id)),
                  onOpenExplore: () => context.go(ModakPaths.explore),
                  onCreateGroup: () => context.push(ModakPaths.newGroup),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ModakPaths.explore,
                builder: (context, _) => ExplorePage(
                  refreshOn: shown.of(ModakPaths.explore),
                  onOpenGroup: (id) => context.push(ModakPaths.group(id)),
                  onCreateGroup: () =>
                      pushOrSignIn(context, ModakPaths.newGroup),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ModakPaths.me,
                builder: (context, _) => MePage(
                  // 프로필 사진은 고르는 즉시 저장되므로, 저장 없이 돌아와도 세션을 다시 읽는다.
                  onEditProfile: () => context
                      .push<void>(ModakPaths.profileEdit)
                      .then((_) => session.refresh()),
                  onOpenBlocked: () => context.push(ModakPaths.blockedUsers),
                  onSignOut: () => signOut(context),
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootKey,
                    builder: (context, _) => OnboardingPage(
                      isEdit: true,
                      onDone: () async {
                        await session.refresh();
                        // close 가 mounted 를 본다.
                        // ignore: use_build_context_synchronously
                        close(context, fallback: ModakPaths.me);
                      },
                    ),
                  ),
                  GoRoute(
                    path: 'blocked',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const BlockedUsersPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // `/groups/new` 는 반드시 `/groups/:id` 보다 먼저 선언한다.
      GoRoute(
        path: ModakPaths.newGroup,
        builder: (context, _) => GroupEditPage(
          onSaved: (id) => context.pushReplacement(ModakPaths.group(id)),
        ),
      ),
      GoRoute(
        path: '${ModakPaths.groups}/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return GroupDetailPage(
            groupId: id,
            refreshOn: shown.of(ModakPaths.group(id)),
            onOpenChat: () => context.push(ModakPaths.groupChat(id)),
            onEdit: () => context.push(ModakPaths.groupEdit(id)),
            onOpenMembers: () =>
                pushOrSignIn(context, ModakPaths.groupMembers(id)),
            onCreateEvent: () => context.push(ModakPaths.newEvent(id)),
            onOpenEvent: (eventId) =>
                pushOrSignIn(context, ModakPaths.event(eventId)),
            onOpenUser: (userId) =>
                pushOrSignIn(context, ModakPaths.user(userId)),
            onSignIn: () =>
                context.push(ModakPaths.signInFrom(ModakPaths.group(id))),
            onLeft: () => close(context),
          );
        },
        routes: [
          GoRoute(
            path: 'edit',
            builder: (context, state) => GroupEditPage(
              groupId: state.pathParameters['id'],
              onSaved: (_) => close(context),
            ),
          ),
          GoRoute(
            path: 'members',
            builder: (context, state) => GroupMembersPage(
              groupId: state.pathParameters['id']!,
              refreshOn: shown.of(
                ModakPaths.groupMembers(state.pathParameters['id']!),
              ),
              onOpenUser: (userId) => context.push(ModakPaths.user(userId)),
            ),
          ),
          GoRoute(
            path: 'chat',
            builder: (context, state) => ChatPage(
              groupId: state.pathParameters['id']!,
              refreshOn: shown.of(
                ModakPaths.groupChat(state.pathParameters['id']!),
              ),
              onOpenUser: (userId) => context.push(ModakPaths.user(userId)),
            ),
          ),
          GoRoute(
            path: 'events/new',
            builder: (context, state) => EventNewPage(
              groupId: state.pathParameters['id']!,
              onCreated: (eventId) =>
                  context.pushReplacement(ModakPaths.event(eventId)),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '${ModakPaths.events}/:id',
        builder: (context, state) => EventDetailPage(
          eventId: state.pathParameters['id']!,
          onOpenUser: (userId) => context.push(ModakPaths.user(userId)),
          onCancelled: () => close(context),
        ),
      ),
      GoRoute(
        path: '${ModakPaths.users}/:id',
        builder: (context, state) => UserProfilePage(
          userId: state.pathParameters['id']!,
          onBlocked: () => close(context),
        ),
      ),
    ],
  );
  router.routerDelegate.addListener(() {
    if (router.routerDelegate.currentConfiguration.isEmpty) return;
    shown.onLocationChanged(router.state.uri.path);
  });
  return router;
}

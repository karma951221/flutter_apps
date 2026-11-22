import 'package:flutter_test/flutter_test.dart';
import 'package:modak/core/router/auth_gate.dart';
import 'package:modak/core/router/modak_paths.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/presentation/session/cubit/session_state.dart';
import 'package:core/core.dart';

void main() {
  const profile = ModakProfile(
    userId: 'u1',
    nickname: '모닥이',
    ageConfirmed: true,
  );
  const signedOut = SessionState.signedOut();
  const onboarding = SessionState.needsOnboarding(null);
  const ready = SessionState.ready(profile);

  String? resolve(SessionState s, String location) =>
      AuthGate.resolve(s, Uri.parse(location));

  group('스플래시', () {
    test('어떤 상태든 스플래시는 통과한다', () {
      for (final s in [
        const SessionState.unknown(),
        signedOut,
        onboarding,
        ready,
      ]) {
        expect(resolve(s, ModakPaths.splash), isNull);
      }
    });

    test('세션을 모르거나 첫 읽기가 실패했으면 스플래시로', () {
      expect(
        resolve(const SessionState.unknown(), ModakPaths.home),
        ModakPaths.splash,
      );
      expect(
        resolve(const SessionState.loadFailed(Failure.network()), '/me'),
        ModakPaths.splash,
      );
    });
  });

  group('로그인 안 함', () {
    test('찾기 · 모닥 상세 · 로그인 · 가입은 열려 있다', () {
      for (final path in [
        ModakPaths.explore,
        ModakPaths.group('g1'),
        ModakPaths.signIn,
        ModakPaths.signUp,
        '${ModakPaths.signIn}?from=%2Fhome',
      ]) {
        expect(resolve(signedOut, path), isNull, reason: path);
      }
    });

    test('나머지는 from 을 달고 로그인으로', () {
      expect(
        resolve(signedOut, ModakPaths.home),
        ModakPaths.signInFrom(ModakPaths.home),
      );
      expect(
        resolve(signedOut, ModakPaths.newGroup),
        ModakPaths.signInFrom(ModakPaths.newGroup),
      );
      expect(
        resolve(signedOut, ModakPaths.groupChat('g1')),
        ModakPaths.signInFrom(ModakPaths.groupChat('g1')),
      );
    });

    test('시작하기는 찾기로(시작하기 중 로그아웃)', () {
      expect(resolve(signedOut, ModakPaths.onboarding), ModakPaths.explore);
    });
  });

  group('로그인했지만 준비 안 됨', () {
    test('시작하기만 열려 있다', () {
      expect(resolve(onboarding, ModakPaths.onboarding), isNull);
      expect(resolve(onboarding, ModakPaths.home), ModakPaths.onboarding);
      expect(resolve(onboarding, ModakPaths.explore), ModakPaths.onboarding);
      expect(resolve(onboarding, ModakPaths.signIn), ModakPaths.onboarding);
    });
  });

  group('준비됨', () {
    test('어디든 간다(시작하기 포함)', () {
      for (final path in [
        ModakPaths.home,
        ModakPaths.me,
        ModakPaths.newGroup,
        ModakPaths.groupChat('g1'),
        ModakPaths.event('e1'),
        ModakPaths.onboarding,
      ]) {
        expect(resolve(ready, path), isNull, reason: path);
      }
    });
  });

  test('/ 는 세션의 첫 화면으로', () {
    expect(resolve(ready, '/'), ModakPaths.home);
    expect(resolve(signedOut, '/'), ModakPaths.explore);
    expect(resolve(onboarding, '/'), ModakPaths.onboarding);
  });

  test('firstLocation', () {
    expect(AuthGate.firstLocation(ready), ModakPaths.home);
    expect(AuthGate.firstLocation(signedOut), ModakPaths.explore);
    expect(AuthGate.firstLocation(onboarding), ModakPaths.onboarding);
    expect(
      AuthGate.firstLocation(const SessionState.unknown()),
      ModakPaths.splash,
    );
  });

  group('ModakPaths', () {
    test('safeFrom 은 앱 안 경로만 믿는다', () {
      expect(ModakPaths.safeFrom('/groups/g1'), '/groups/g1');
      expect(ModakPaths.safeFrom('//evil.example'), isNull);
      expect(ModakPaths.safeFrom('https://evil.example'), isNull);
      expect(ModakPaths.safeFrom(null), isNull);
    });

    test('경로 빌더', () {
      expect(ModakPaths.group('g1'), '/groups/g1');
      expect(ModakPaths.groupEdit('g1'), '/groups/g1/edit');
      expect(ModakPaths.groupMembers('g1'), '/groups/g1/members');
      expect(ModakPaths.groupChat('g1'), '/groups/g1/chat');
      expect(ModakPaths.newEvent('g1'), '/groups/g1/events/new');
      expect(ModakPaths.event('e1'), '/events/e1');
      expect(ModakPaths.user('u1'), '/users/u1');
      expect(ModakPaths.signInFrom('/home'), '/sign-in?from=%2Fhome');
      expect(ModakPaths.signUpFrom(null), '/sign-up');
    });
  });
}

import '../../presentation/session/cubit/session_state.dart';
import 'modak_paths.dart';

/// 인증 게이트 — 라우터 `redirect` 하나가 세션 상태만 보고 갈 곳을 정한다(design.md §2).
///
/// - 스플래시는 늘 통과한다. 스플래시가 끝나면 [firstLocation] 으로 간다
/// - 세션을 아직 모르면(앱 첫 순간 · 첫 읽기 실패) 스플래시로
/// - 로그인 안 함: 찾기 · 모닥 상세(읽기) · 로그인 · 가입만. 나머지는 `/sign-in?from=…`
///   (시작하기만은 찾기로)
/// - 로그인했지만 준비 안 됨: 시작하기로만
/// - 준비됨: 어디든. 시작하기도 열어 둔다(가입 직후 동네 · 관심사를 고르러 들른다)
abstract final class AuthGate {
  static final _groupDetail = RegExp(r'^/groups/[^/]+$');

  static String? resolve(SessionState session, Uri uri) {
    final path = uri.path;
    if (path == ModakPaths.splash) return null;
    if (path == '/' || path.isEmpty) return firstLocation(session);
    return switch (session) {
      SessionUnknown() || SessionLoadFailed() => ModakPaths.splash,
      // 시작하기는 손님에게 뜻이 없다(시작하기 중 로그아웃) — 찾기로.
      SessionSignedOut() when path == ModakPaths.onboarding =>
        ModakPaths.explore,
      SessionSignedOut() =>
        isOpenToGuests(path) ? null : ModakPaths.signInFrom(uri.toString()),
      SessionNeedsOnboarding() =>
        path == ModakPaths.onboarding ? null : ModakPaths.onboarding,
      SessionReady() => null,
    };
  }

  /// 로그인 없이 볼 수 있는 경로.
  static bool isOpenToGuests(String path) =>
      path == ModakPaths.explore ||
      path == ModakPaths.signIn ||
      path == ModakPaths.signUp ||
      (path != ModakPaths.newGroup && _groupDetail.hasMatch(path));

  /// 스플래시가 끝났을 때(또는 `/` 로 들어왔을 때) 첫 화면.
  static String firstLocation(SessionState session) => switch (session) {
    SessionReady() => ModakPaths.home,
    SessionNeedsOnboarding() => ModakPaths.onboarding,
    SessionSignedOut() => ModakPaths.explore,
    SessionUnknown() || SessionLoadFailed() => ModakPaths.splash,
  };
}

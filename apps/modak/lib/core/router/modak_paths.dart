/// 모닥 경로 — design.md §2 화면 지도. 경로 문자열은 여기서만 만든다.
abstract final class ModakPaths {
  static const splash = '/splash';

  // 홈 셸 탭 3개.
  static const home = '/home';
  static const explore = '/explore';
  static const me = '/me';

  /// 나 탭에서 올리는 화면(탭 위로 push).
  static const profileEdit = '/me/edit';
  static const blockedUsers = '/me/blocked';

  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const onboarding = '/onboarding';

  static const groups = '/groups';
  static const newGroup = '/groups/new';
  static const events = '/events';
  static const users = '/users';

  static String group(String id) => '$groups/$id';
  static String groupEdit(String id) => '$groups/$id/edit';
  static String groupMembers(String id) => '$groups/$id/members';
  static String groupChat(String id) => '$groups/$id/chat';
  static String newEvent(String groupId) => '$groups/$groupId/events/new';
  static String event(String id) => '$events/$id';
  static String user(String id) => '$users/$id';

  /// 홈 셸 탭 경로인지 — 로그인 뒤 돌아갈 때 탭은 `go`, 그 밖은 `push` 한다.
  static bool isTab(String location) {
    final path = Uri.parse(location).path;
    return path == home || path == explore || path == me;
  }

  /// 로그인 뒤 [from] 으로 돌아온다.
  static String signInFrom(String from) =>
      Uri(path: signIn, queryParameters: {'from': from}).toString();

  /// 가입 뒤 [from] 으로 돌아온다(로그인 화면의 `from` 을 이어받는다).
  static String signUpFrom(String? from) => from == null
      ? signUp
      : Uri(path: signUp, queryParameters: {'from': from}).toString();

  /// `from` 은 앱 안 경로(`/` 로 시작, `//` 아님)만 믿는다(pawlog 와 같은 규칙).
  static String? safeFrom(String? from) =>
      from != null && from.startsWith('/') && !from.startsWith('//')
      ? from
      : null;
}

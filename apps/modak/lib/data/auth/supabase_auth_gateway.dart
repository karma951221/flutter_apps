import 'package:core/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase 인증 SDK 를 감싼 얇은 경계. [SupabaseAuthRepository] 는 이 계약만 알아
/// 모의 객체로 바꿔 시험할 수 있다. Supabase 예외는 그대로 던진다 — 변환은 저장소의 몫이다.
abstract interface class SupabaseAuthGateway {
  String? get currentUserId;

  /// 로그인 · 로그아웃 · 사용자 갱신 때의 사용자 id(로그아웃은 null).
  /// 구독하면 지금 상태(initialSession)를 먼저 낸다.
  Stream<String?> get userIdChanges;

  Future<void> signIn({required String email, required String password});

  /// [nickname] 은 user metadata(`data: {nickname}`)로 넘긴다.
  Future<void> signUp({
    required String email,
    required String password,
    required String nickname,
  });

  Future<void> signOut();

  /// 대소문자를 무시하고 같은 닉네임이 이미 있는지(`profiles_nickname_lower_idx` 기준).
  Future<bool> isNicknameTaken(String nickname);
}

/// 읽기는 다시 시도하지 않는다 — 사용자가 화면 앞에서 기다리는 읽기다(pawlog 와 같은 판단).
class SupabaseClientAuthGateway implements SupabaseAuthGateway {
  SupabaseClientAuthGateway(this._client);

  final SupabaseClient _client;

  /// 사용자 자체가 바뀌는 사건만. 토큰 갱신 · 비밀번호 복구 · MFA 는 뺀다.
  static const _userEvents = {
    AuthChangeEvent.initialSession,
    AuthChangeEvent.signedIn,
    AuthChangeEvent.signedOut,
    AuthChangeEvent.userUpdated,
  };

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Stream<String?> get userIdChanges => _client.auth.onAuthStateChange
      .where((state) => _userEvents.contains(state.event))
      .map((state) => state.session?.user.id);

  @override
  Future<void> signIn({required String email, required String password}) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    if (response.user == null) {
      throw const Failure.auth(
        message: '로그인에 실패했습니다',
        code: 'empty_user',
        failureCode: FailureCode.signInFailed,
      );
    }
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String nickname,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'nickname': nickname.trim()},
    );
    // 이메일 확인이 켜진 프로젝트면 사용자는 생기지만 세션이 없다 — 로그인된 게 아니다.
    if (response.user == null || response.session == null) {
      throw const Failure.auth(
        message: '가입에 실패했습니다',
        code: 'no_session',
        failureCode: FailureCode.signUpFailed,
      );
    }
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<bool> isNicknameTaken(String nickname) async {
    final candidate = nickname.trim();
    // `ilike` 로 좁히고 최종 판정은 Dart 가 한다 — 이유는 core [NicknameMatch].
    final rows = await _client
        .from('profiles')
        .select('nickname')
        .ilike('nickname', NicknameMatch.escapeLikePattern(candidate))
        .limit(NicknameMatch.candidateLimit)
        .retry(enabled: false);
    return rows.any(
      (row) =>
          NicknameMatch.isSameNickname(row['nickname'] as String, candidate),
    );
  }
}

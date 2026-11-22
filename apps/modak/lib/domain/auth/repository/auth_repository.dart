import 'package:core/core.dart';

/// 모닥의 로그인 — 트레이더 · pawlog 와 같은 계정(auth 결정 1).
abstract interface class AuthRepository {
  /// 지금 로그인한 사용자 id. 동기로 읽는다.
  String? get currentUserId;

  /// 로그인 · 로그아웃 때의 사용자 id(로그아웃은 null). 구독하면 지금 상태를 먼저 낸다.
  Stream<String?> authStateChanges();

  Future<Result<void>> signIn(String email, String password);

  /// [nickname] 은 user metadata 로 넘기고 DB 트리거(`handle_new_user`)가 프로필을 만든다.
  /// 겹치면 [FailureCode.nicknameTaken].
  Future<Result<void>> signUp(String email, String password, String nickname);

  Future<Result<void>> signOut();
}

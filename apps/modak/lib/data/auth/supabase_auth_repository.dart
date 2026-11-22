import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../../domain/auth/repository/auth_repository.dart';
import '../common/modak_error_handler.dart';
import '../common/modak_error_mapper.dart';
import 'supabase_auth_gateway.dart';

/// [AuthRepository] 의 Supabase 구현.
///
/// 닉네임 중복은 가입 전에 `profiles` 를 먼저 본다 — GoTrue 는 대소문자만 다른 중복을
/// "Database error saving new user" 로 뭉개기 때문이다(pawlog 기록 2026-10-17). 동시 가입
/// 경합으로 트리거가 23505 를 내면 [ModakErrorMapper] 가 [FailureCode.nicknameTaken] 으로 바꾼다.
@LazySingleton(as: AuthRepository)
class SupabaseAuthRepository with ModakErrorHandler implements AuthRepository {
  SupabaseAuthRepository(this._gateway);

  final SupabaseAuthGateway _gateway;

  @override
  String? get currentUserId => _gateway.currentUserId;

  @override
  Stream<String?> authStateChanges() => _gateway.userIdChanges.distinct();

  @override
  Future<Result<void>> signIn(String email, String password) =>
      guard(() => _gateway.signIn(email: email, password: password));

  @override
  Future<Result<void>> signUp(String email, String password, String nickname) =>
      guard(() async {
        if (await _isNicknameTaken(nickname)) {
          throw ModakErrorMapper.nicknameTaken;
        }
        await _gateway.signUp(
          email: email,
          password: password,
          nickname: nickname,
        );
      });

  @override
  Future<Result<void>> signOut() => guard(_gateway.signOut);

  /// 사전 확인이 실패하면 가입을 그대로 시도한다 — 최종 판정은 DB 유일 인덱스다.
  Future<bool> _isNicknameTaken(String nickname) async {
    try {
      return await _gateway.isNicknameTaken(nickname);
    } catch (error) {
      debugPrint('modak nickname check failed: $error');
      return false;
    }
  }
}

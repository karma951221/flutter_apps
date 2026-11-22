import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import 'auth_form_state.dart';

/// 로그인 · 가입 보내기. 성공 뒤 어디로 갈지는 라우터가 정한다.
@injectable
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(this._auth) : super(const AuthFormState.idle());

  final AuthUseCase _auth;

  Future<void> signIn({required String email, required String password}) =>
      _submit(() => _auth.signIn(email.trim(), password));

  /// [ageConfirmed] 가 false 면 서버에 묻지 않고 실패한다(가입 시나리오가 막는다).
  Future<void> signUp({
    required String email,
    required String password,
    required String nickname,
    required bool ageConfirmed,
  }) => _submit(
    () => _auth.signUp(
      email: email.trim(),
      password: password,
      nickname: nickname.trim(),
      ageConfirmed: ageConfirmed,
    ),
  );

  /// 입력을 고치면 지난 실패(닉네임 칸 오류)를 지운다.
  void clearFailure() {
    if (state is AuthFormFailed) emit(const AuthFormState.idle());
  }

  Future<void> _submit(Future<Result<void>> Function() action) async {
    // 두 번 눌러도 요청은 한 번.
    if (state is AuthFormSubmitting || state is AuthFormSucceeded) return;
    emit(const AuthFormState.submitting());
    final result = await action();
    if (isClosed) return;
    emit(switch (result) {
      Ok() => const AuthFormState.succeeded(),
      Err(:final failure) => AuthFormState.failed(failure),
    });
  }
}

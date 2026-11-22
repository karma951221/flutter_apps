import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/presentation/auth/cubit/auth_form_cubit.dart';
import 'package:modak/presentation/auth/cubit/auth_form_state.dart';

import '../../../support/mocks.dart';

void main() {
  late MockAuthUseCase auth;

  const badCredentials = Failure.auth(
    failureCode: FailureCode.invalidCredentials,
  );
  const nicknameTaken = Failure.validation(
    field: 'nickname',
    failureCode: FailureCode.nicknameTaken,
  );

  setUp(() => auth = MockAuthUseCase());

  blocTest<AuthFormCubit, AuthFormState>(
    '로그인이 성공하면 submitting 뒤 succeeded(이메일 앞뒤 공백은 지운다)',
    setUp: () => when(
      () => auth.signIn('a@b.com', 'password1'),
    ).thenAnswer((_) async => const Ok(null)),
    build: () => AuthFormCubit(auth),
    act: (cubit) => cubit.signIn(email: ' a@b.com ', password: 'password1'),
    expect: () => const [AuthFormState.submitting(), AuthFormState.succeeded()],
  );

  blocTest<AuthFormCubit, AuthFormState>(
    '로그인이 실패하면 failed',
    setUp: () => when(
      () => auth.signIn(any(), any()),
    ).thenAnswer((_) async => const Err(badCredentials)),
    build: () => AuthFormCubit(auth),
    act: (cubit) => cubit.signIn(email: 'a@b.com', password: 'nope1234'),
    expect: () => const [
      AuthFormState.submitting(),
      AuthFormState.failed(badCredentials),
    ],
  );

  blocTest<AuthFormCubit, AuthFormState>(
    '가입은 14세 확인을 넘긴다',
    setUp: () => when(
      () => auth.signUp(
        email: 'a@b.com',
        password: 'password1',
        nickname: '모닥이',
        ageConfirmed: true,
      ),
    ).thenAnswer((_) async => const Ok(null)),
    build: () => AuthFormCubit(auth),
    act: (cubit) => cubit.signUp(
      email: 'a@b.com',
      password: 'password1',
      nickname: ' 모닥이 ',
      ageConfirmed: true,
    ),
    expect: () => const [AuthFormState.submitting(), AuthFormState.succeeded()],
  );

  blocTest<AuthFormCubit, AuthFormState>(
    '닉네임이 겹치면 failed, 입력을 고치면 idle',
    setUp: () => when(
      () => auth.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
        nickname: any(named: 'nickname'),
        ageConfirmed: any(named: 'ageConfirmed'),
      ),
    ).thenAnswer((_) async => const Err(nicknameTaken)),
    build: () => AuthFormCubit(auth),
    act: (cubit) async {
      await cubit.signUp(
        email: 'a@b.com',
        password: 'password1',
        nickname: '모닥이',
        ageConfirmed: true,
      );
      cubit.clearFailure();
    },
    expect: () => const [
      AuthFormState.submitting(),
      AuthFormState.failed(nicknameTaken),
      AuthFormState.idle(),
    ],
  );

  blocTest<AuthFormCubit, AuthFormState>(
    '보내는 중에는 두 번째 요청을 무시한다',
    build: () => AuthFormCubit(auth),
    seed: () => const AuthFormState.submitting(),
    act: (cubit) => cubit.signIn(email: 'a@b.com', password: 'password1'),
    expect: () => const <AuthFormState>[],
    verify: (_) => verifyNever(() => auth.signIn(any(), any())),
  );
}

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/data/auth/supabase_auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/fakes.dart';
import '../../support/mocks.dart';

void main() {
  late MockAuthGateway gateway;
  late SupabaseAuthRepository repository;

  setUp(() {
    gateway = MockAuthGateway();
    repository = SupabaseAuthRepository(gateway);
  });

  test('currentUserId · authStateChanges 는 게이트웨이를 따른다(겹친 값은 한 번)', () async {
    when(() => gateway.currentUserId).thenReturn('u1');
    when(
      () => gateway.userIdChanges,
    ).thenAnswer((_) => Stream.fromIterable([null, 'u1', 'u1', null]));

    expect(repository.currentUserId, 'u1');
    expect(await repository.authStateChanges().toList(), [null, 'u1', null]);
  });

  group('signIn', () {
    test('성공하면 Ok', () async {
      when(
        () => gateway.signIn(email: 'a@b.c', password: 'pw'),
      ).thenAnswer((_) async {});

      expect(await repository.signIn('a@b.c', 'pw'), isA<Ok<void>>());
    });

    test('틀린 자격은 invalidCredentials', () async {
      when(
        () => gateway.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        const AuthException(
          'Invalid login credentials',
          statusCode: '400',
          code: 'invalid_credentials',
        ),
      );

      expect(
        codeOf(await repository.signIn('a@b.c', 'x')),
        FailureCode.invalidCredentials,
      );
    });
  });

  group('signUp', () {
    void stubSignUp() => when(
      () => gateway.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
        nickname: any(named: 'nickname'),
      ),
    ).thenAnswer((_) async {});

    test('닉네임을 넘겨 가입한다', () async {
      when(() => gateway.isNicknameTaken('모닥이')).thenAnswer((_) async => false);
      stubSignUp();

      expect(
        await repository.signUp('a@b.c', 'pw123456', '모닥이'),
        isA<Ok<void>>(),
      );
      verify(
        () => gateway.signUp(
          email: 'a@b.c',
          password: 'pw123456',
          nickname: '모닥이',
        ),
      ).called(1);
    });

    test('사전 확인에서 겹치면 가입하지 않고 nicknameTaken', () async {
      when(() => gateway.isNicknameTaken(any())).thenAnswer((_) async => true);

      expect(
        codeOf(await repository.signUp('a@b.c', 'pw', '모닥이')),
        FailureCode.nicknameTaken,
      );
      verifyNever(
        () => gateway.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
          nickname: any(named: 'nickname'),
        ),
      );
    });

    test('사전 확인이 실패해도 가입을 시도한다', () async {
      when(() => gateway.isNicknameTaken(any())).thenThrow(Exception('down'));
      stubSignUp();

      expect(await repository.signUp('a@b.c', 'pw', '모닥이'), isA<Ok<void>>());
    });

    test('동시 가입 경합의 23505(nickname) 는 nicknameTaken', () async {
      when(() => gateway.isNicknameTaken(any())).thenAnswer((_) async => false);
      when(
        () => gateway.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
          nickname: any(named: 'nickname'),
        ),
      ).thenThrow(
        const PostgrestException(
          message:
              'duplicate key value violates unique constraint '
              '"profiles_nickname_lower_idx"',
          code: '23505',
        ),
      );

      expect(
        codeOf(await repository.signUp('a@b.c', 'pw', '모닥이')),
        FailureCode.nicknameTaken,
      );
    });
  });

  test('signOut', () async {
    when(() => gateway.signOut()).thenAnswer((_) async {});

    expect(await repository.signOut(), isA<Ok<void>>());
    verify(() => gateway.signOut()).called(1);
  });
}

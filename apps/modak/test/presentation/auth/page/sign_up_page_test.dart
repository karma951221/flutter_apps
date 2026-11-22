import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/presentation/auth/cubit/auth_form_cubit.dart';
import 'package:modak/presentation/auth/page/sign_up_page.dart';

import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockAuthUseCase auth;
  late int signedUp;

  setUp(() {
    auth = MockAuthUseCase();
    signedUp = 0;
    getIt.registerFactory<AuthFormCubit>(() => AuthFormCubit(auth));
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester tester) => pumpApp(
    tester,
    SignUpPage(onSignedUp: () => signedUp++, onOpenSignIn: () {}),
  );

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('sign-up-email')), 'a@b.com');
    await tester.enterText(
      find.byKey(const Key('sign-up-password')),
      'password1',
    );
    await tester.enterText(find.byKey(const Key('sign-up-nickname')), '모닥이');
  }

  FilledButton submitButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.descendant(
      of: find.byKey(const Key('sign-up-submit')),
      matching: find.byType(FilledButton),
    ),
  );

  void stubSignUp(Result<void> result) => when(
    () => auth.signUp(
      email: any(named: 'email'),
      password: any(named: 'password'),
      nickname: any(named: 'nickname'),
      ageConfirmed: any(named: 'ageConfirmed'),
    ),
  ).thenAnswer((_) async => result);

  testWidgets('14세 확인을 체크하기 전에는 가입 버튼이 잠겨 있다', (tester) async {
    await pump(tester);
    await fill(tester);

    expect(find.text('만 14세 이상이에요'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNull);

    await tester.tap(find.byKey(const Key('age-confirm')));
    await tester.pump();

    expect(submitButton(tester).onPressed, isNotNull);
  });

  testWidgets('체크하고 가입하면 14세 확인을 넘기고 onSignedUp 을 부른다', (tester) async {
    stubSignUp(const Ok(null));
    await pump(tester);
    await fill(tester);
    await tester.tap(find.byKey(const Key('age-confirm')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('sign-up-submit')));
    await tester.pump();
    await tester.pump();

    expect(signedUp, 1);
    verify(
      () => auth.signUp(
        email: 'a@b.com',
        password: 'password1',
        nickname: '모닥이',
        ageConfirmed: true,
      ),
    ).called(1);
  });

  testWidgets('닉네임이 겹치면 닉네임 칸 아래에 l10n 문구로 알린다', (tester) async {
    stubSignUp(
      const Err(
        Failure.validation(
          field: 'nickname',
          failureCode: FailureCode.nicknameTaken,
        ),
      ),
    );
    await pump(tester);
    await fill(tester);
    await tester.tap(find.byKey(const Key('age-confirm')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('sign-up-submit')));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('sign-up-nickname')),
        matching: find.byType(TextField),
      ),
    );
    expect(field.decoration?.errorText, isNotNull);
    expect(signedUp, 0);
  });
}

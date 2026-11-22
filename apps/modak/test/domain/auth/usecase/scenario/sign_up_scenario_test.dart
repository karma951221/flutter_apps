import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/auth/usecase/scenario/sign_up_scenario.dart';
import 'package:modak/domain/profile/entity/profile_draft.dart';

import '../../../../support/fakes.dart';
import '../../../../support/mocks.dart';

void main() {
  late MockAuthRepository auth;
  late MockProfileRepository profiles;
  late SignUpScenario signUp;

  setUpAll(() => registerFallbackValue(const ProfileDraft()));

  setUp(() {
    auth = MockAuthRepository();
    profiles = MockProfileRepository();
    signUp = SignUpScenario(auth, profiles);
  });

  Future<Result<void>> run({bool ageConfirmed = true}) => signUp(
    email: 'a@b.c',
    password: 'pw123456',
    nickname: '모닥이',
    ageConfirmed: ageConfirmed,
  );

  test('14세 확인이 없으면 서버에 묻지 않고 ageConfirmationRequired', () async {
    expect(
      codeOf(await run(ageConfirmed: false)),
      FailureCode.ageConfirmationRequired,
    );
    verifyNever(() => auth.signUp(any(), any(), any()));
  });

  test('가입 뒤 age_confirmed 로 내 정보를 저장한다', () async {
    when(
      () => auth.signUp(any(), any(), any()),
    ).thenAnswer((_) async => const Ok(null));
    when(() => profiles.save(any())).thenAnswer((_) async => const Ok(null));

    expect(await run(), isA<Ok<void>>());
    verify(() => auth.signUp('a@b.c', 'pw123456', '모닥이')).called(1);
    verify(
      () => profiles.save(const ProfileDraft(ageConfirmed: true)),
    ).called(1);
  });

  test('가입이 실패하면 내 정보를 저장하지 않는다', () async {
    when(() => auth.signUp(any(), any(), any())).thenAnswer(
      (_) async =>
          const Err(Failure.validation(failureCode: FailureCode.nicknameTaken)),
    );

    expect(codeOf(await run()), FailureCode.nicknameTaken);
    verifyNever(() => profiles.save(any()));
  });
}

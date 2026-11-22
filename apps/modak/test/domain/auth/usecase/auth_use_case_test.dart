import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/auth/usecase/auth_use_case.dart';
import 'package:modak/domain/profile/entity/profile_draft.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';

void main() {
  setUpAll(() => registerFallbackValue(const ProfileDraft()));

  test('saveProfile 은 규칙을 먼저 보고, 어긋나면 저장하지 않는다', () async {
    final profiles = MockProfileRepository();
    final useCase = DefaultAuthUseCase(MockAuthRepository(), profiles);
    when(() => profiles.save(any())).thenAnswer((_) async => const Ok(null));

    expect(
      codeOf(await useCase.saveProfile(ProfileDraft(bio: 'a' * 151))),
      FailureCode.modakBioTooLong,
    );
    verifyNever(() => profiles.save(any()));

    await useCase.saveProfile(const ProfileDraft(bio: ' 안녕 '));
    verify(() => profiles.save(const ProfileDraft(bio: '안녕'))).called(1);
  });
}

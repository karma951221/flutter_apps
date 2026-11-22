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

  group('changeAvatar', () {
    late MockProfileRepository profiles;
    late DefaultAuthUseCase useCase;

    setUpAll(() => registerFallbackValue(testImage()));

    setUp(() {
      profiles = MockProfileRepository();
      useCase = DefaultAuthUseCase(MockAuthRepository(), profiles);
      when(() => profiles.removeAvatar(any())).thenAnswer((_) async {});
      when(
        () => profiles.setAvatar(any()),
      ).thenAnswer((_) async => const Ok(null));
      when(
        () => profiles.uploadAvatar(any()),
      ).thenAnswer((_) async => const Ok('new'));
    });

    test('올리고 저장한 뒤 이전 사진을 지운다', () async {
      final image = testImage();

      final result = await useCase.changeAvatar(
        currentUrl: 'old',
        image: image,
      );

      expect(valueOf(result), 'new');
      verifyInOrder([
        () => profiles.uploadAvatar(image),
        () => profiles.setAvatar('new'),
        () => profiles.removeAvatar('old'),
      ]);
    });

    test('올리기가 실패하면 저장하지 않고 avatarUploadFailed', () async {
      when(
        () => profiles.uploadAvatar(any()),
      ).thenAnswer((_) async => const Err(Failure.network()));

      final result = await useCase.changeAvatar(
        currentUrl: 'old',
        image: testImage(),
      );

      expect(codeOf(result), FailureCode.avatarUploadFailed);
      verifyNever(() => profiles.setAvatar(any()));
      verifyNever(() => profiles.removeAvatar(any()));
    });

    test('저장이 실패하면 새 사진을 지우고 이전 사진은 둔다', () async {
      when(
        () => profiles.setAvatar(any()),
      ).thenAnswer((_) async => const Err(Failure.network()));

      final result = await useCase.changeAvatar(
        currentUrl: 'old',
        image: testImage(),
      );

      expect(result, isA<Err<String?>>());
      verify(() => profiles.removeAvatar('new')).called(1);
      verifyNever(() => profiles.removeAvatar('old'));
    });

    test('image 가 없으면 지우기 — null 로 저장하고 이전 사진을 지운다', () async {
      final result = await useCase.changeAvatar(currentUrl: 'old');

      expect(valueOf(result), isNull);
      verify(() => profiles.setAvatar(null)).called(1);
      verify(() => profiles.removeAvatar('old')).called(1);
      verifyNever(() => profiles.uploadAvatar(any()));
    });
  });
}

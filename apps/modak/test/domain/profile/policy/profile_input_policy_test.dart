import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/domain/profile/entity/profile_draft.dart';
import 'package:modak/domain/profile/policy/profile_input_policy.dart';

import '../../../support/fakes.dart';

void main() {
  test('앞뒤 공백을 지우고 빈 값은 null, 겹친 관심사는 한 번만', () {
    final draft = valueOf(
      ProfileInputPolicy.normalize(
        const ProfileDraft(
          bio: '  안녕하세요  ',
          region: '   ',
          interests: ['running', 'hiking', 'running'],
          ageConfirmed: true,
        ),
      ),
    );

    expect(
      draft,
      const ProfileDraft(
        bio: '안녕하세요',
        interests: ['running', 'hiking'],
        ageConfirmed: true,
      ),
    );
  });

  test('소개 150자는 되고 151자는 modakBioTooLong', () {
    expect(
      codeOf(ProfileInputPolicy.normalize(ProfileDraft(bio: 'a' * 150))),
      isNull,
    );
    expect(
      codeOf(ProfileInputPolicy.normalize(ProfileDraft(bio: 'a' * 151))),
      FailureCode.modakBioTooLong,
    );
  });

  test('길이는 코드 포인트로 센다 — 이모지 150개는 된다', () {
    expect(
      codeOf(ProfileInputPolicy.normalize(ProfileDraft(bio: '🔥' * 150))),
      isNull,
    );
  });

  test('동네 31자는 regionTooLong', () {
    expect(
      codeOf(ProfileInputPolicy.normalize(ProfileDraft(region: '가' * 31))),
      FailureCode.regionTooLong,
    );
  });

  test('관심사 11개는 interestLimitExceeded', () {
    expect(
      codeOf(
        ProfileInputPolicy.normalize(
          ProfileDraft(interests: [for (var i = 0; i < 11; i++) 'i$i']),
        ),
      ),
      FailureCode.interestLimitExceeded,
    );
  });
}

import 'package:core/core.dart';

import '../entity/profile_draft.dart';

/// 내 정보 입력 규칙 — 서버 check 와 같은 값(auth 결정 3). 저장 전에 앱이 먼저 본다.
///
/// 길이는 Postgres `char_length` 와 같은 코드 포인트(`runes`) 수로 센다.
/// 앞뒤 공백을 지우고, 빈 소개 · 동네는 null 로 보낸다. 관심사는 겹친 것을 한 번만 남긴다.
abstract final class ProfileInputPolicy {
  static const bioMax = 150;
  static const regionMax = 30;
  static const interestsMax = 10;

  static Result<ProfileDraft> normalize(ProfileDraft draft) {
    final bio = _blankToNull(draft.bio);
    final region = _blankToNull(draft.region);
    final interests = draft.interests.toSet().toList();
    if (bio != null && bio.runes.length > bioMax) {
      return _err('소개는 $bioMax자 이하여야 합니다', 'bio', FailureCode.modakBioTooLong);
    }
    if (region != null && region.runes.length > regionMax) {
      return _err(
        '동네는 $regionMax자 이하여야 합니다',
        'region',
        FailureCode.regionTooLong,
      );
    }
    if (interests.length > interestsMax) {
      return _err(
        '관심사는 $interestsMax개까지 고를 수 있습니다',
        'interests',
        FailureCode.interestLimitExceeded,
      );
    }
    return Ok(
      ProfileDraft(
        bio: bio,
        region: region,
        interests: interests,
        ageConfirmed: draft.ageConfirmed,
      ),
    );
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static Result<ProfileDraft> _err(
    String message,
    String field,
    FailureCode code,
  ) => Err(
    Failure.validation(message: message, field: field, failureCode: code),
  );
}

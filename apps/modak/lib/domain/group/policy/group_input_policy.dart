import 'package:core/core.dart';

import '../entity/group_draft.dart';

/// 모닥 입력 규칙 — 서버 check 와 같은 값(groups 결정 1). 앱이 먼저 확인한다.
///
/// 길이는 Postgres `char_length` 와 같은 코드 포인트(`runes`) 수로 센다. 앞뒤 공백을
/// 지우고, 빈 소개는 null 로 보낸다.
abstract final class GroupInputPolicy {
  static const nameMin = 2;
  static const nameMax = 30;
  static const descriptionMax = 500;
  static const regionMax = 30;
  static const memberLimitMin = 3;
  static const memberLimitMax = 100;

  static Result<GroupDraft> normalize(GroupDraft draft) {
    final name = draft.name.trim();
    final description = draft.description?.trim();
    final region = draft.region.trim();
    final interest = draft.interestSlug.trim();

    final nameLength = name.runes.length;
    if (nameLength < nameMin || nameLength > nameMax) {
      return _err(
        '모닥 이름은 $nameMin자 이상 $nameMax자 이하여야 합니다',
        'name',
        FailureCode.groupNameLength,
      );
    }
    if (description != null && description.runes.length > descriptionMax) {
      return _err(
        '모닥 소개는 $descriptionMax자 이하여야 합니다',
        'description',
        FailureCode.groupDescriptionTooLong,
      );
    }
    if (interest.isEmpty) {
      return _err(
        '관심사를 골라 주세요',
        'interestSlug',
        FailureCode.groupInterestRequired,
      );
    }
    if (region.isEmpty || region.runes.length > regionMax) {
      return _err(
        '모닥 동네는 1자 이상 $regionMax자 이하여야 합니다',
        'region',
        FailureCode.groupRegionLength,
      );
    }
    if (draft.memberLimit < memberLimitMin ||
        draft.memberLimit > memberLimitMax) {
      return _err(
        '정원은 $memberLimitMin명에서 $memberLimitMax명 사이여야 합니다',
        'memberLimit',
        FailureCode.groupMemberLimitInvalid,
      );
    }
    return Ok(
      GroupDraft(
        name: name,
        description: description == null || description.isEmpty
            ? null
            : description,
        interestSlug: interest,
        region: region,
        memberLimit: draft.memberLimit,
      ),
    );
  }

  static Result<GroupDraft> _err(
    String message,
    String field,
    FailureCode code,
  ) => Err(
    Failure.validation(message: message, field: field, failureCode: code),
  );
}

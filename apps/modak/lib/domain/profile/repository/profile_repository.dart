import 'package:core/core.dart';

import '../../common/entity/image_draft.dart';
import '../entity/interest.dart';
import '../entity/modak_profile.dart';
import '../entity/profile_draft.dart';

/// 모닥 내 정보(auth plan "도메인").
abstract interface class ProfileRepository {
  /// 내 정보. 로그인하지 않았으면 null. `modak_profiles` 가 없으면 `ageConfirmed=false`.
  Future<Result<ModakProfile?>> fetchMine();

  /// 다른 사람의 정보(로그인한 사람끼리만 보인다). 없으면 [FailureCode.targetNotFound].
  Future<Result<ModakProfile>> fetch(String userId);

  /// `modak_upsert_profile`. 없는 관심사면 [FailureCode.interestInvalid].
  Future<Result<void>> save(ProfileDraft draft);

  /// 프로필 사진을 공용 `avatars` 버킷의 `{내 id}/{임의 이름}.{확장자}` 에 올리고 공개 URL 을
  /// 돌려준다(트레이더와 같은 버킷 · 규칙). 저장(`setAvatar`)은 하지 않는다.
  Future<Result<String>> uploadAvatar(ImageDraft image);

  /// 공용 `profiles.avatar_url` 을 [url] 로 바꾼다. null 이면 지운다.
  Future<Result<void>> setAvatar(String? url);

  /// 올린 프로필 사진을 지운다(우리 버킷의 공개 URL 일 때만). 실패는 삼킨다.
  Future<void> removeAvatar(String publicUrl);

  /// 관심사 목록(정렬 순서대로). 로그인 없이 된다.
  Future<Result<List<Interest>>> interests();
}

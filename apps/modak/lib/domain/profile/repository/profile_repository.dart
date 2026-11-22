import 'package:core/core.dart';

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

  /// 관심사 목록(정렬 순서대로). 로그인 없이 된다.
  Future<Result<List<Interest>>> interests();
}

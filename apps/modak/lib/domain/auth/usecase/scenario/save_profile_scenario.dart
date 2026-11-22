import 'package:core/core.dart';

import '../../../profile/entity/profile_draft.dart';
import '../../../profile/policy/profile_input_policy.dart';
import '../../../profile/repository/profile_repository.dart';

/// 내 정보 저장 — [ProfileInputPolicy] 로 다듬은 뒤 저장한다.
class SaveProfileScenario {
  const SaveProfileScenario(this._profiles);

  final ProfileRepository _profiles;

  Future<Result<void>> call(ProfileDraft draft) async =>
      switch (ProfileInputPolicy.normalize(draft)) {
        Ok(:final value) => await _profiles.save(value),
        Err(:final failure) => Err(failure),
      };
}

import 'package:core/core.dart';

import '../../../profile/repository/profile_repository.dart';
import '../../../profile/entity/profile_draft.dart';
import '../../repository/auth_repository.dart';

/// 가입 — 만 14세 이상 확인 → 계정 만들기 → `modak_upsert_profile(age_confirmed => true)`
/// (auth 결정 4). 확인하지 않았으면 서버에 묻지 않는다.
///
/// 계정은 만들어졌는데 내 정보 저장이 실패하면 그 실패를 돌려준다. 로그인은 된 상태라
/// 화면은 `fetchMine` 의 `ageConfirmed=false` 를 보고 확인을 다시 받는다.
class SignUpScenario {
  const SignUpScenario(this._auth, this._profiles);

  final AuthRepository _auth;
  final ProfileRepository _profiles;

  Future<Result<void>> call({
    required String email,
    required String password,
    required String nickname,
    required bool ageConfirmed,
  }) async {
    if (!ageConfirmed) {
      return const Err(
        Failure.validation(
          message: '만 14세 이상만 가입할 수 있습니다',
          field: 'ageConfirmed',
          failureCode: FailureCode.ageConfirmationRequired,
        ),
      );
    }
    final signedUp = await _auth.signUp(email, password, nickname);
    if (signedUp is Err<void>) return signedUp;
    return _profiles.save(const ProfileDraft(ageConfirmed: true));
  }
}

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../common/entity/image_draft.dart';
import '../../profile/entity/interest.dart';
import '../../profile/entity/modak_profile.dart';
import '../../profile/entity/profile_draft.dart';
import '../../profile/repository/profile_repository.dart';
import '../repository/auth_repository.dart';
import 'scenario/change_avatar_scenario.dart';
import 'scenario/save_profile_scenario.dart';
import 'scenario/sign_up_scenario.dart';

/// M1 auth · 내 정보 facade(아키텍처 규칙 ③). 로그인과 모닥 내 정보를 함께 다룬다.
abstract interface class AuthUseCase {
  String? get currentUserId;

  Stream<String?> authStateChanges();

  Future<Result<void>> signIn(String email, String password);

  /// [ageConfirmed] 가 false 면 [FailureCode.ageConfirmationRequired].
  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String nickname,
    required bool ageConfirmed,
  });

  Future<Result<void>> signOut();

  Future<Result<ModakProfile?>> fetchMyProfile();

  Future<Result<ModakProfile>> fetchProfile(String userId);

  Future<Result<void>> saveProfile(ProfileDraft draft);

  /// 프로필 사진 바꾸기([image]) · 지우기(null). 새 사진 URL(지웠으면 null)을 돌려준다.
  /// [currentUrl] 은 지금 사진 — 성공하면 그 파일을 지운다.
  Future<Result<String?>> changeAvatar({
    required String? currentUrl,
    ImageDraft? image,
  });

  Future<Result<List<Interest>>> interests();
}

@LazySingleton(as: AuthUseCase)
class DefaultAuthUseCase implements AuthUseCase {
  DefaultAuthUseCase(this._auth, this._profiles);

  final AuthRepository _auth;
  final ProfileRepository _profiles;

  @override
  String? get currentUserId => _auth.currentUserId;

  @override
  Stream<String?> authStateChanges() => _auth.authStateChanges();

  @override
  Future<Result<void>> signIn(String email, String password) =>
      _auth.signIn(email, password);

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String nickname,
    required bool ageConfirmed,
  }) => SignUpScenario(_auth, _profiles)(
    email: email,
    password: password,
    nickname: nickname,
    ageConfirmed: ageConfirmed,
  );

  @override
  Future<Result<void>> signOut() => _auth.signOut();

  @override
  Future<Result<ModakProfile?>> fetchMyProfile() => _profiles.fetchMine();

  @override
  Future<Result<ModakProfile>> fetchProfile(String userId) =>
      _profiles.fetch(userId);

  @override
  Future<Result<void>> saveProfile(ProfileDraft draft) =>
      SaveProfileScenario(_profiles)(draft);

  @override
  Future<Result<String?>> changeAvatar({
    required String? currentUrl,
    ImageDraft? image,
  }) => ChangeAvatarScenario(_profiles)(currentUrl: currentUrl, image: image);

  @override
  Future<Result<List<Interest>>> interests() => _profiles.interests();
}

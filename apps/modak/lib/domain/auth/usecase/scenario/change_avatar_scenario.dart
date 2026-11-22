import 'package:core/core.dart';

import '../../../common/entity/image_draft.dart';
import '../../../profile/repository/profile_repository.dart';

/// 프로필 사진 바꾸기 · 지우기 — 올리기 → `profiles.avatar_url` 저장 → 정리 순서
/// (트레이더 `UpdateAvatarScenario` 와 같은 보상 처리). 저장이 실패하면 방금 올린 파일을,
/// 성공하면 이전 파일을 지운다.
class ChangeAvatarScenario {
  const ChangeAvatarScenario(this._profiles);

  final ProfileRepository _profiles;

  /// 업로드 실패는 원인을 가리지 않고 한 문구로 알린다.
  static const uploadFailure = Failure.unknown(
    message: '프로필 사진을 업로드하지 못했습니다.',
    failureCode: FailureCode.avatarUploadFailed,
  );

  /// [image] 가 null 이면 지운다. 새 사진 URL(지웠으면 null)을 돌려준다.
  /// [currentUrl] 은 지금 사진 URL — 성공하면 지울 대상이다.
  Future<Result<String?>> call({
    required String? currentUrl,
    ImageDraft? image,
  }) async {
    String? next;
    if (image != null) {
      switch (await _profiles.uploadAvatar(image)) {
        case Ok(:final value):
          next = value;
        case Err():
          return const Err(uploadFailure);
      }
    }
    final saved = await _profiles.setAvatar(next);
    switch (saved) {
      case Ok():
        if (currentUrl != null && currentUrl != next) {
          await _profiles.removeAvatar(currentUrl);
        }
        return Ok(next);
      case Err(:final failure):
        if (next != null) await _profiles.removeAvatar(next);
        return Err(failure);
    }
  }
}

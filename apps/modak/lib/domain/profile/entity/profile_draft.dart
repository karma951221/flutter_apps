import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_draft.freezed.dart';

/// 내 정보 저장 입력(`modak_upsert_profile`). [ageConfirmed] 가 false 여도 이미 확인한
/// 시각은 서버가 지우지 않는다.
@freezed
class ProfileDraft with _$ProfileDraft {
  @override
  final String? bio;
  @override
  final String? region;
  @override
  final List<String> interests;
  @override
  final bool ageConfirmed;

  const ProfileDraft({
    this.bio,
    this.region,
    this.interests = const [],
    this.ageConfirmed = false,
  });
}

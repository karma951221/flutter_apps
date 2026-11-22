import 'package:freezed_annotation/freezed_annotation.dart';

part 'modak_profile.freezed.dart';

/// 모닥에서 보이는 내 정보 — 공용 `profiles`(닉네임 · 아바타) + `modak_profiles`(소개 · 동네 ·
/// 관심사 · 14세 확인). `modak_profiles` 행이 아직 없으면 [ageConfirmed] 가 false 다.
@freezed
class ModakProfile with _$ModakProfile {
  @override
  final String userId;
  @override
  final String nickname;
  @override
  final String? avatarUrl;
  @override
  final String? bio;
  @override
  final String? region;

  /// 관심사 slug.
  @override
  final List<String> interests;
  @override
  final bool ageConfirmed;

  const ModakProfile({
    required this.userId,
    required this.nickname,
    this.avatarUrl,
    this.bio,
    this.region,
    this.interests = const [],
    this.ageConfirmed = false,
  });
}

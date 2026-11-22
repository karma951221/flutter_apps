import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/profile/entity/interest.dart';
import '../../../domain/profile/entity/modak_profile.dart';

part 'profile_form_state.freezed.dart';

enum ProfileFormStatus {
  /// 관심사 · 내 정보를 읽는 중.
  loading,

  /// 읽기 실패 — 다시 시도.
  loadFailed,

  /// 고치는 중.
  editing,

  /// 저장 중.
  saving,

  /// 저장했다 — 화면이 떠난다.
  saved,
}

/// 시작하기 · 프로필 고치기 폼. 동네 · 소개 글자는 화면의 입력칸이 들고, 저장할 때 넘긴다.
@freezed
class ProfileFormState with _$ProfileFormState {
  @override
  final ProfileFormStatus status;

  /// 고를 수 있는 관심사(서버 정렬 순서).
  @override
  final List<Interest> interests;

  /// 고른 관심사 slug.
  @override
  final Set<String> selected;

  /// 읽어 온 내 정보 — 입력칸 처음 값.
  @override
  final ModakProfile? profile;

  /// 이번에 14세 확인을 체크했는지.
  @override
  final bool ageConfirmed;

  /// 지금 프로필 사진 URL. 사진은 고르거나 지우는 즉시 저장한다(저장 버튼과 따로).
  @override
  final String? avatarUrl;

  /// 프로필 사진을 고르거나 올리거나 지우는 중.
  @override
  final bool avatarBusy;

  /// 읽기 · 저장 실패. 저장 실패의 `field`(bio · region)는 입력칸 아래에 보인다.
  @override
  final Failure? failure;

  const ProfileFormState({
    this.status = ProfileFormStatus.loading,
    this.interests = const [],
    this.selected = const {},
    this.profile,
    this.ageConfirmed = false,
    this.avatarUrl,
    this.avatarBusy = false,
    this.failure,
  });

  /// 예전에 이미 14세 확인을 했다 — 체크 줄을 숨긴다.
  bool get ageAlreadyConfirmed => profile?.ageConfirmed ?? false;

  /// 저장 버튼을 누를 수 있는지 — 14세 확인이 있어야 한다.
  bool get canSave =>
      status == ProfileFormStatus.editing &&
      (ageAlreadyConfirmed || ageConfirmed);
}

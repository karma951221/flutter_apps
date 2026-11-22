import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/profile/entity/modak_profile.dart';

part 'user_profile_state.freezed.dart';

/// 사람 프로필.
@freezed
sealed class UserProfileState with _$UserProfileState {
  const factory UserProfileState.loading() = UserProfileLoading;

  /// [interestLabels] 는 관심사 slug 를 이름으로 바꾼 것(모르는 slug 는 뺀다).
  /// [isMe] 면 신고 · 차단을 숨긴다. [isBlocking] 은 차단을 보내는 중.
  const factory UserProfileState.loaded({
    required ModakProfile profile,
    @Default([]) List<String> interestLabels,
    @Default(false) bool isMe,
    @Default(false) bool isBlocking,
  }) = UserProfileLoaded;

  const factory UserProfileState.failed(Failure failure) = UserProfileFailed;
}

import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/profile/entity/modak_profile.dart';

part 'session_state.freezed.dart';

/// 앱 전역 세션 — 로그인 여부와 모닥 프로필 준비 여부(design.md §2 인증 게이트).
@freezed
sealed class SessionState with _$SessionState {
  /// 앱을 막 켰다. 첫 로그인 상태 · 프로필을 아직 모른다(스플래시가 기다린다).
  const factory SessionState.unknown() = SessionUnknown;

  /// 로그인하지 않았다 — 찾기 · 모닥 상세(읽기)만 다닌다.
  const factory SessionState.signedOut() = SessionSignedOut;

  /// 로그인했지만 14세 확인 · 모닥 프로필이 없다 → 시작하기.
  const factory SessionState.needsOnboarding(ModakProfile? profile) =
      SessionNeedsOnboarding;

  /// 로그인했고 프로필이 준비됐다.
  const factory SessionState.ready(ModakProfile profile) = SessionReady;

  /// 로그인은 됐는데 첫 프로필 읽기가 실패했다. 스플래시가 다시 시도를 띄운다.
  const factory SessionState.loadFailed(Failure failure) = SessionLoadFailed;
}

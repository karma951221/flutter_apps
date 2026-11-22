/// 모닥 크기 토큰 — 여백(`AppSpacing`)이 아닌 크기. 화면에 숫자를 직접 적지 않는다.
abstract final class ModakSize {
  /// 목록 행 아바타 반지름(멤버 · 차단 목록).
  static const avatarList = 20.0;

  /// 나 탭 · 사람 프로필 아바타 반지름.
  static const avatarProfile = 36.0;

  /// 모닥 목록 행의 대표사진(없으면 관심사 첫 글자) 한 변.
  static const groupThumb = 44.0;

  /// 모닥 만들기 · 고치기의 대표사진 미리보기 한 변.
  static const coverPreview = 88.0;

  /// 다가오는 불 앞의 불씨 점 지름(design.md §5).
  static const emberDot = 10.0;

  /// 날짜 · 시간 고르기 다이얼로그 버튼의 최소 폭 · 높이(AppButton compact 와 같다).
  static const dialogActionMinWidth = 64.0;
  static const dialogActionHeight = 40.0;

  /// 스플래시 장면(아이콘 viewBox 160)의 한 변.
  static const splashScene = 220.0;
}

/// 모닥 불투명도 토큰.
abstract final class ModakOpacity {
  /// 차단한 사람 줄처럼 흐리게 보일 때.
  static const muted = 0.5;
}

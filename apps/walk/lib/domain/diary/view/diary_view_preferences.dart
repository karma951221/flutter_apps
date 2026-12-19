import 'diary_view_mode.dart';

/// 일기 탭 보기 설정. 마지막으로 고른 것을 기억한다. 읽기는 동기, 깨진 값이면 기본값.
abstract interface class DiaryViewPreferences {
  /// 기본 [DiaryViewMode.feed].
  DiaryViewMode get mode;
  Future<void> setMode(DiaryViewMode mode);

  /// 기본 [DiaryFolderGroup.month].
  DiaryFolderGroup get folderGroup;
  Future<void> setFolderGroup(DiaryFolderGroup group);
}

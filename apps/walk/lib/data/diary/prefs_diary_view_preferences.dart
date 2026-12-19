import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/diary/view/diary_view_mode.dart';
import '../../domain/diary/view/diary_view_preferences.dart';

@LazySingleton(as: DiaryViewPreferences)
class PrefsDiaryViewPreferences implements DiaryViewPreferences {
  PrefsDiaryViewPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const modeKey = 'walk.diary.viewMode';
  static const groupKey = 'walk.diary.folderGroup';

  static T _of<T extends Enum>(List<T> values, String? name, T fallback) =>
      values.where((v) => v.name == name).firstOrNull ?? fallback;

  @override
  DiaryViewMode get mode =>
      _of(DiaryViewMode.values, _prefs.getString(modeKey), DiaryViewMode.feed);

  @override
  Future<void> setMode(DiaryViewMode mode) =>
      _prefs.setString(modeKey, mode.name);

  @override
  DiaryFolderGroup get folderGroup => _of(
    DiaryFolderGroup.values,
    _prefs.getString(groupKey),
    DiaryFolderGroup.month,
  );

  @override
  Future<void> setFolderGroup(DiaryFolderGroup group) =>
      _prefs.setString(groupKey, group.name);
}

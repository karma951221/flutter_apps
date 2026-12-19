import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/diary/prefs_diary_view_preferences.dart';
import 'package:walk/domain/diary/view/diary_view_mode.dart';

void main() {
  test('기본은 피드 · 달, 고른 것을 기억하고 깨진 값은 기본값', () async {
    SharedPreferences.setMockInitialValues({
      PrefsDiaryViewPreferences.groupKey: 'nope',
    });
    final prefs = PrefsDiaryViewPreferences(
      await SharedPreferences.getInstance(),
    );
    expect(prefs.mode, DiaryViewMode.feed);
    expect(prefs.folderGroup, DiaryFolderGroup.month);
    await prefs.setMode(DiaryViewMode.calendar);
    await prefs.setFolderGroup(DiaryFolderGroup.tag);
    expect(prefs.mode, DiaryViewMode.calendar);
    expect(prefs.folderGroup, DiaryFolderGroup.tag);
  });
}

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/chat/memory/chat_memory_settings.dart';

/// 스위치들은 bool, 지운 제목은 문자열 목록. 타입이 다르면 기본값(켬 · 빈 목록).
@LazySingleton(as: ChatMemorySettings)
class PrefsChatMemorySettings implements ChatMemorySettings {
  PrefsChatMemorySettings(this._prefs);

  final SharedPreferences _prefs;

  static const autoMemoryKey = 'walk.chat.autoMemory';
  static const forgottenKey = 'walk.chat.memoryForgotten';
  static const diaryMemoryKey = 'walk.chat.diaryMemory';
  static const tasteProfileKey = 'walk.chat.tasteProfile';

  bool _bool(String key) => switch (_prefs.get(key)) {
    final bool value => value,
    _ => true,
  };

  @override
  bool get autoMemory => _bool(autoMemoryKey);

  @override
  Future<void> setAutoMemory(bool value) =>
      _prefs.setBool(autoMemoryKey, value);

  @override
  bool get diaryMemory => _bool(diaryMemoryKey);

  @override
  Future<void> setDiaryMemory(bool value) =>
      _prefs.setBool(diaryMemoryKey, value);

  @override
  bool get tasteProfile => _bool(tasteProfileKey);

  @override
  Future<void> setTasteProfile(bool value) =>
      _prefs.setBool(tasteProfileKey, value);

  @override
  List<String> get forgottenTitles {
    try {
      return _prefs.getStringList(forgottenKey) ?? const [];
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> forget(String title) {
    final key = memoryTitleKey(title);
    final list = [
      for (final t in forgottenTitles)
        if (t != key) t,
      if (key.isNotEmpty) key,
    ];
    final kept = list.length > maxForgotten
        ? list.sublist(list.length - maxForgotten)
        : list;
    return _prefs.setStringList(forgottenKey, kept);
  }

  @override
  Future<void> clearForgotten() => _prefs.remove(forgottenKey);
}

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/chat/memory/memory_schedule.dart';

/// 시각은 마이크로초(int)로 둔다 — 일기 updatedAt 과 그대로 비교하려고. 타입이 다르면 null.
@LazySingleton(as: MemorySchedule)
class PrefsMemorySchedule implements MemorySchedule {
  PrefsMemorySchedule(this._prefs);

  final SharedPreferences _prefs;

  static const diaryTriedAtKey = 'walk.memory.diaryTriedAt';
  static const diaryWatermarkKey = 'walk.memory.diaryWatermark';
  static const tasteTriedAtKey = 'walk.memory.tasteTriedAt';

  DateTime? _read(String key) => switch (_prefs.get(key)) {
    final int us => DateTime.fromMicrosecondsSinceEpoch(us),
    _ => null,
  };

  Future<void> _write(String key, DateTime? at) => at == null
      ? _prefs.remove(key)
      : _prefs.setInt(key, at.microsecondsSinceEpoch);

  @override
  DateTime? get diaryTriedAt => _read(diaryTriedAtKey);

  @override
  Future<void> setDiaryTriedAt(DateTime at) => _write(diaryTriedAtKey, at);

  @override
  DateTime? get diaryWatermark => _read(diaryWatermarkKey);

  @override
  Future<void> setDiaryWatermark(DateTime at) => _write(diaryWatermarkKey, at);

  @override
  DateTime? get tasteTriedAt => _read(tasteTriedAtKey);

  @override
  Future<void> setTasteTriedAt(DateTime? at) => _write(tasteTriedAtKey, at);
}

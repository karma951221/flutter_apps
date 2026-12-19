import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/schedule/repository/schedule_preferences.dart';

/// 타입이 다르거나 범위 밖이면 기본값. "알림 없음"(null)은 [noneValue] 로 저장한다.
@LazySingleton(as: SchedulePreferences)
class PrefsSchedulePreferences implements SchedulePreferences {
  PrefsSchedulePreferences(this._prefs);

  final SharedPreferences _prefs;

  static const weekStartKey = 'walk.schedule.weekStart';
  static const timedReminderKey = 'walk.schedule.timedReminder';
  static const allDayReminderKey = 'walk.schedule.allDayReminder';
  static const allDayMinuteKey = 'walk.schedule.allDayMinuteOfDay';
  static const lastViewKey = 'walk.schedule.lastView';

  /// 알림 없음을 뜻하는 저장값(기본값과 구별하려고 키를 비우지 않는다).
  static const noneValue = -1;

  int? _int(String key) => switch (_prefs.get(key)) {
    final int v => v,
    _ => null,
  };

  int? _reminder(String key, int fallback) {
    final v = _int(key);
    if (v == null) return fallback;
    if (v == noneValue) return null;
    return v >= 0 ? v : fallback;
  }

  Future<void> _setReminder(String key, int? minutes) =>
      _prefs.setInt(key, minutes ?? noneValue);

  @override
  int get weekStart {
    final v = _int(weekStartKey);
    return v == DateTime.monday ? DateTime.monday : DateTime.sunday;
  }

  @override
  Future<void> setWeekStart(int v) => _prefs.setInt(weekStartKey, v);

  @override
  int? get defaultTimedReminder => _reminder(timedReminderKey, 10);

  @override
  Future<void> setDefaultTimedReminder(int? minutes) =>
      _setReminder(timedReminderKey, minutes);

  @override
  int? get defaultAllDayReminder => _reminder(allDayReminderKey, 0);

  @override
  Future<void> setDefaultAllDayReminder(int? minutes) =>
      _setReminder(allDayReminderKey, minutes);

  @override
  int get allDayReminderMinuteOfDay {
    final v = _int(allDayMinuteKey);
    return v != null && v >= 0 && v < 1440 ? v : 540;
  }

  @override
  Future<void> setAllDayReminderMinuteOfDay(int v) =>
      _prefs.setInt(allDayMinuteKey, v);

  @override
  ScheduleView get lastView {
    final raw = _prefs.get(lastViewKey);
    // 할 일 보기는 2026-12-19 에 없어졌다 — 할 일이 가장 많이 보이는 목록으로.
    if (raw == 'todo') return ScheduleView.list;
    return ScheduleView.values.asNameMap()[raw is String ? raw : null] ??
        ScheduleView.month;
  }

  @override
  Future<void> setLastView(ScheduleView v) =>
      _prefs.setString(lastViewKey, v.name);
}

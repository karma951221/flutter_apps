import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/schedule/prefs_schedule_preferences.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';

Future<PrefsSchedulePreferences> make([
  Map<String, Object> init = const {},
]) async {
  SharedPreferences.setMockInitialValues(init);
  return PrefsSchedulePreferences(await SharedPreferences.getInstance());
}

void main() {
  test('기본값', () async {
    final p = await make();
    expect(p.weekStart, DateTime.sunday);
    expect(p.defaultTimedReminder, 10);
    expect(p.defaultAllDayReminder, 0);
    expect(p.allDayReminderMinuteOfDay, 540);
    expect(p.lastView, ScheduleView.month);
  });

  test('저장하면 다시 읽는다 — 알림 없음(null) 포함', () async {
    final p = await make();
    await p.setWeekStart(DateTime.monday);
    await p.setDefaultTimedReminder(null);
    await p.setDefaultAllDayReminder(1440);
    await p.setAllDayReminderMinuteOfDay(480);
    await p.setLastView(ScheduleView.list);
    expect(p.weekStart, DateTime.monday);
    expect(p.defaultTimedReminder, isNull);
    expect(p.defaultAllDayReminder, 1440);
    expect(p.allDayReminderMinuteOfDay, 480);
    expect(p.lastView, ScheduleView.list);
  });

  test('없어진 할 일 보기(todo)는 목록으로 읽는다', () async {
    final p = await make({PrefsSchedulePreferences.lastViewKey: 'todo'});
    expect(p.lastView, ScheduleView.list);
  });

  test('깨진 값은 기본값', () async {
    final p = await make({
      PrefsSchedulePreferences.weekStartKey: 3,
      PrefsSchedulePreferences.timedReminderKey: 'x',
      PrefsSchedulePreferences.allDayReminderKey: -5,
      PrefsSchedulePreferences.allDayMinuteKey: 5000,
      PrefsSchedulePreferences.lastViewKey: 'nope',
    });
    expect(p.weekStart, DateTime.sunday);
    expect(p.defaultTimedReminder, 10);
    expect(p.defaultAllDayReminder, 0);
    expect(p.allDayReminderMinuteOfDay, 540);
    expect(p.lastView, ScheduleView.month);
  });
}

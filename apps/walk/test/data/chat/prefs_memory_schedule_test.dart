import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/chat/prefs_memory_schedule.dart';

void main() {
  Future<PrefsMemorySchedule> scheduleOf(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return PrefsMemorySchedule(await SharedPreferences.getInstance());
  }

  test('처음엔 모두 null, 타입이 다르면 null', () async {
    final s = await scheduleOf({PrefsMemorySchedule.diaryTriedAtKey: 'x'});
    expect(s.diaryTriedAt, isNull);
    expect(s.diaryWatermark, isNull);
    expect(s.tasteTriedAt, isNull);
  });

  test('마이크로초까지 저장하고 다시 읽는다, 취향 시도는 지울 수 있다', () async {
    final s = await scheduleOf({});
    final at = DateTime(2026, 12, 16, 9, 30, 15, 123, 456);

    await s.setDiaryTriedAt(at);
    await s.setDiaryWatermark(at);
    await s.setTasteTriedAt(at);

    expect(s.diaryTriedAt, at);
    expect(s.diaryWatermark, at);
    expect(s.tasteTriedAt, at);

    await s.setTasteTriedAt(null);
    expect(s.tasteTriedAt, isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/chat/prefs_chat_memory_settings.dart';
import 'package:walk/domain/chat/memory/chat_memory_settings.dart';

void main() {
  Future<PrefsChatMemorySettings> settingsOf(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return PrefsChatMemorySettings(await SharedPreferences.getInstance());
  }

  test('처음엔 자동 기억 켬 · 지운 제목 없음, 타입이 다르면 기본값', () async {
    expect((await settingsOf({})).autoMemory, isTrue);
    final wrong = await settingsOf({
      PrefsChatMemorySettings.autoMemoryKey: 'no',
      PrefsChatMemorySettings.forgottenKey: 3,
    });
    expect(wrong.autoMemory, isTrue);
    expect(wrong.forgottenTitles, isEmpty);
  });

  test('스위치를 저장한다', () async {
    final s = await settingsOf({});
    await s.setAutoMemory(false);
    expect(s.autoMemory, isFalse);
  });

  test('일기 자동 기억 · 취향 프로필은 처음 켬, 따로 저장한다', () async {
    final s = await settingsOf({PrefsChatMemorySettings.diaryMemoryKey: 'x'});
    expect(s.diaryMemory, isTrue);
    expect(s.tasteProfile, isTrue);

    await s.setDiaryMemory(false);
    expect(s.diaryMemory, isFalse);
    expect(s.tasteProfile, isTrue);
    expect(s.autoMemory, isTrue);

    await s.setTasteProfile(false);
    expect(s.tasteProfile, isFalse);
  });

  test('지운 제목은 맞춘 키로, 겹치면 뒤로, 최대 50개', () async {
    final s = await settingsOf({});
    await s.forget(' 커피  취향 ');
    await s.forget('Coffee');
    await s.forget('커피 취향');
    expect(s.forgottenTitles, ['coffee', '커피 취향']);

    for (var i = 0; i < maxForgotten; i++) {
      await s.forget('t$i');
    }
    expect(s.forgottenTitles, hasLength(maxForgotten));
    expect(s.forgottenTitles.first, 't0');

    await s.clearForgotten();
    expect(s.forgottenTitles, isEmpty);
  });
}

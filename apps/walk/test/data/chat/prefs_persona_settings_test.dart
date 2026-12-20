import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/chat/prefs_persona_settings.dart';
import 'package:walk/domain/chat/persona/persona_settings.dart';

void main() {
  test('처음엔 켬 · 지운 글 없음, 타입이 다르면 기본값', () async {
    SharedPreferences.setMockInitialValues({
      PrefsPersonaSettings.learnKey: 'yes',
    });
    final s = PrefsPersonaSettings(await SharedPreferences.getInstance());
    expect(s.learn, isTrue);
    expect(s.forgotten, isEmpty);
    await s.setLearn(false);
    expect(s.learn, isFalse);
  });

  test('forget 은 키로 맞춰 최근 것을 뒤에, unforget 은 뺀다, 상한', () async {
    SharedPreferences.setMockInitialValues({});
    final s = PrefsPersonaSettings(await SharedPreferences.getInstance());
    await s.forget('장황한 서론.');
    await s.forget('표 ');
    await s.forget('장황한  서론');
    expect(s.forgotten, ['표', '장황한 서론']);
    await s.unforget('표');
    expect(s.forgotten, ['장황한 서론']);
    for (var i = 0; i < maxForgottenTraits + 5; i++) {
      await s.forget('t$i');
    }
    expect(s.forgotten, hasLength(maxForgottenTraits));
    expect(s.forgotten.last, 't${maxForgottenTraits + 4}');
  });

  test('가져오기 확인은 처음 false, 받으면 true, 다른 타입이면 false', () async {
    SharedPreferences.setMockInitialValues({
      PrefsPersonaSettings.importConsentKey: 'yes',
    });
    final s = PrefsPersonaSettings(await SharedPreferences.getInstance());
    expect(s.importConsented, isFalse);
    await s.setImportConsented();
    expect(s.importConsented, isTrue);
  });
}

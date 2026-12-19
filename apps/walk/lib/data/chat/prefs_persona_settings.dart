import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/chat/persona/persona_settings.dart';
import '../../domain/chat/persona/persona_trait.dart';

/// 배우기는 bool, 지운 글은 문자열 목록. 타입이 다르면 기본값(켬 · 빈 목록).
@LazySingleton(as: PersonaSettings)
class PrefsPersonaSettings implements PersonaSettings {
  PrefsPersonaSettings(this._prefs);

  final SharedPreferences _prefs;

  static const learnKey = 'walk.chat.personaLearn';
  static const forgottenKey = 'walk.chat.personaForgotten';
  static const importConsentKey = 'walk.chat.personaImportConsent';

  @override
  bool get importConsented => _prefs.get(importConsentKey) == true;

  @override
  Future<void> setImportConsented() => _prefs.setBool(importConsentKey, true);

  @override
  bool get learn => switch (_prefs.get(learnKey)) {
    final bool value => value,
    _ => true,
  };

  @override
  Future<void> setLearn(bool value) => _prefs.setBool(learnKey, value);

  @override
  List<String> get forgotten {
    try {
      return _prefs.getStringList(forgottenKey) ?? const [];
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> forget(String text) {
    final key = personaTextKey(text);
    final list = [
      for (final t in forgotten)
        if (t != key) t,
      if (key.isNotEmpty) key,
    ];
    final kept = list.length > maxForgottenTraits
        ? list.sublist(list.length - maxForgottenTraits)
        : list;
    return _prefs.setStringList(forgottenKey, kept);
  }

  @override
  Future<void> unforget(String text) {
    final key = personaTextKey(text);
    return _prefs.setStringList(forgottenKey, [
      for (final t in forgotten)
        if (t != key) t,
    ]);
  }
}

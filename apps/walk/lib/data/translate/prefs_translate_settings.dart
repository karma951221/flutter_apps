import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/chat/chat_vendor.dart';
import '../../domain/translate/translate_language.dart';
import '../../domain/translate/translate_settings.dart';

/// 번역 설정. 타입이 다르거나 모르는 값이면 기본값(한국어 · 빠르게 · 읽는 법 켬 · 절약 끔 · 동의 없음).
@LazySingleton(as: TranslateSettings)
class PrefsTranslateSettings implements TranslateSettings {
  PrefsTranslateSettings(this._prefs);

  final SharedPreferences _prefs;

  static const targetKey = 'walk.translate.target';
  static const accurateKey = 'walk.translate.accurate';
  static const readingKey = 'walk.translate.reading';
  static const dataSaverKey = 'walk.translate.dataSaver';
  static const vendorKey = 'walk.translate.vendor';

  bool _bool(String key, bool fallback) => switch (_prefs.get(key)) {
    final bool value => value,
    _ => fallback,
  };

  @override
  TranslateLanguage get target => switch (_prefs.get(targetKey)) {
    final String code =>
      TranslateLanguage.ofCode(code) ?? TranslateLanguage.fallback,
    _ => TranslateLanguage.fallback,
  };

  @override
  Future<void> setTarget(TranslateLanguage language) =>
      _prefs.setString(targetKey, language.code);

  @override
  bool get accurate => _bool(accurateKey, false);

  @override
  Future<void> setAccurate(bool on) => _prefs.setBool(accurateKey, on);

  @override
  bool get reading => _bool(readingKey, true);

  @override
  Future<void> setReading(bool on) => _prefs.setBool(readingKey, on);

  @override
  bool get dataSaver => _bool(dataSaverKey, false);

  @override
  Future<void> setDataSaver(bool on) => _prefs.setBool(dataSaverKey, on);

  @override
  ChatVendor? get consentedVendor => switch (_prefs.get(vendorKey)) {
    final String name => ChatVendor.values.asNameMap()[name],
    _ => null,
  };

  @override
  Future<void> setConsentedVendor(ChatVendor vendor) =>
      _prefs.setString(vendorKey, vendor.name);
}

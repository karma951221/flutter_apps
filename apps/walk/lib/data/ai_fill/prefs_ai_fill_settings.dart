import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/ai_fill/ai_fill_settings.dart';
import '../../domain/chat/chat_vendor.dart';

/// 켬은 bool, 동의 벤더는 enum 이름. 타입이 다르거나 모르는 값이면 기본값(켬 · 동의 없음).
@LazySingleton(as: AiFillSettings)
class PrefsAiFillSettings implements AiFillSettings {
  PrefsAiFillSettings(this._prefs);

  final SharedPreferences _prefs;

  static const enabledKey = 'walk.aiFill.enabled';
  static const vendorKey = 'walk.aiFill.vendor';

  @override
  bool get enabled => switch (_prefs.get(enabledKey)) {
    final bool value => value,
    _ => true,
  };

  @override
  Future<void> setEnabled(bool on) => _prefs.setBool(enabledKey, on);

  @override
  ChatVendor? get consentedVendor => switch (_prefs.get(vendorKey)) {
    final String name => ChatVendor.values.asNameMap()[name],
    _ => null,
  };

  @override
  Future<void> setConsentedVendor(ChatVendor vendor) =>
      _prefs.setString(vendorKey, vendor.name);
}

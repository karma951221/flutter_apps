import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/gift/ledger/repository/last_event_type_store.dart';

@LazySingleton(as: LastEventTypeStore)
class PrefsLastEventTypeStore implements LastEventTypeStore {
  PrefsLastEventTypeStore(this._prefs);

  final SharedPreferences _prefs;

  static const key = 'gift_last_event_type';

  @override
  String? get lastTypeId => switch (_prefs.get(key)) {
    final String id => id,
    _ => null,
  };

  @override
  Future<void> setLastTypeId(String typeId) => _prefs.setString(key, typeId);
}

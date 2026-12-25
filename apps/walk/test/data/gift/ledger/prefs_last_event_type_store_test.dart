import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/gift/ledger/prefs_last_event_type_store.dart';

void main() {
  test('마지막 유형을 gift_last_event_type 에 두고, 없거나 깨졌으면 null', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = PrefsLastEventTypeStore(prefs);
    expect(store.lastTypeId, isNull);

    await store.setLastTypeId('builtin.funeral');
    expect(prefs.getString('gift_last_event_type'), 'builtin.funeral');
    expect(store.lastTypeId, 'builtin.funeral');

    await prefs.setInt('gift_last_event_type', 3);
    expect(store.lastTypeId, isNull);
  });
}

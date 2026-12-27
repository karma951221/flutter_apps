import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/gift/ledger/prefs_event_type_store.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';

void main() {
  test('gift_event_types 에 순서대로 두고 알린다. 없거나 깨졌으면 기본 유형', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = PrefsEventTypeStore(prefs);
    expect(store.load(), EventType.presets);

    final changed = expectLater(store.changes, emits(null));
    await store.save(const [
      EventType(id: 'mine', name: '집들이', sortOrder: 0),
      EventType(id: BuiltinEventTypes.wedding, name: '결혼', sortOrder: 1),
    ]);
    await changed;
    expect(
      prefs.getString('gift_event_types'),
      '[{"id":"mine","name":"집들이"},{"id":"builtin.wedding","name":"결혼"}]',
    );
    final types = store.load();
    expect(types.map((t) => t.name), ['집들이', '결혼']);
    expect(types.map((t) => t.isBuiltin), [false, true]);

    for (final broken in ['{', '[]', '{"a":1}', '[1]']) {
      await prefs.setString('gift_event_types', broken);
      expect(store.load(), EventType.presets, reason: broken);
    }
    await prefs.setInt('gift_event_types', 3);
    expect(store.load(), EventType.presets);
  });
}

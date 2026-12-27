import 'dart:async';
import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/repository/event_type_store.dart';

/// `[{"id": …, "name": …}]` JSON 하나로 둔다. 순서가 보이는 순서다.
@LazySingleton(as: EventTypeStore)
class PrefsEventTypeStore implements EventTypeStore {
  PrefsEventTypeStore(this._prefs);

  final SharedPreferences _prefs;

  /// 앱과 함께 산다 — 닫지 않는다.
  final _changes = StreamController<void>.broadcast();

  static const key = 'gift_event_types';

  @override
  Stream<void> get changes => _changes.stream;

  /// 없거나 깨졌으면 기본 유형.
  @override
  List<EventType> load() {
    final raw = _prefs.get(key);
    if (raw is! String) return EventType.presets;
    try {
      final types = [
        for (final (index, item) in (jsonDecode(raw) as List).indexed)
          if (item case {'id': final String id, 'name': final String name})
            EventType(id: id, name: name, sortOrder: index),
      ];
      return types.isEmpty ? EventType.presets : types;
    } on Object {
      return EventType.presets;
    }
  }

  @override
  Future<void> save(List<EventType> types) async {
    final saved = await _prefs.setString(
      key,
      jsonEncode([
        for (final t in types) {'id': t.id, 'name': t.name},
      ]),
    );
    if (!saved) throw StateError('행사 유형을 저장하지 못했다');
    _changes.add(null);
  }
}

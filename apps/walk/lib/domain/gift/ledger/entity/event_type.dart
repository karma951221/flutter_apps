import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_type.freezed.dart';

/// 행사를 묶는 이름(결혼 · 장례 …).
@freezed
class EventType with _$EventType {
  @override
  final String id;
  @override
  final String name;
  @override
  final int sortOrder;

  const EventType({
    required this.id,
    required this.name,
    required this.sortOrder,
  });

  /// 처음에 있는 유형. 지웠다가 다시 더할 수 있다.
  static final List<EventType> presets = List.unmodifiable([
    for (final (index, seed) in BuiltinEventTypes.seeds.indexed)
      EventType(id: seed.id, name: seed.name, sortOrder: index),
  ]);

  bool get isBuiltin => BuiltinEventTypes.contains(id);
}

/// [types] 에 없는데 행사가 쓰는([usedIds]) 유형을 끝에 되살린 목록. 키-값만 지워지거나 깨진 때다.
///
/// 만든 유형의 이름은 알 수 없어 "?" 로 두고, 관리에서 바꾸면 저장된다.
List<EventType> typesCovering(List<EventType> types, Iterable<String> usedIds) {
  final covered = [...types];
  final known = {for (final t in types) t.id};
  for (final id in usedIds) {
    if (!known.add(id)) continue;
    final preset = EventType.presets.where((t) => t.id == id).firstOrNull;
    covered.add(
      EventType(id: id, name: preset?.name ?? '?', sortOrder: covered.length),
    );
  }
  return covered;
}

/// 기본 행사 유형. 해마다 오는지, 주인이 없는지는 이름이 아니라 이 id 로 안다.
abstract final class BuiltinEventTypes {
  static const wedding = 'builtin.wedding';
  static const funeral = 'builtin.funeral';
  static const birthday = 'builtin.birthday';
  static const firstBirthday = 'builtin.first_birthday';
  static const holiday = 'builtin.holiday';
  static const other = 'builtin.other';

  /// 보이는 순서대로 (id, 이름).
  static const seeds = [
    (id: wedding, name: '결혼'),
    (id: funeral, name: '장례'),
    (id: birthday, name: '생일'),
    (id: firstBirthday, name: '돌잔치'),
    (id: holiday, name: '명절'),
    (id: other, name: '기타'),
  ];

  static bool contains(String typeId) => seeds.any((s) => s.id == typeId);

  /// 비교할 때 연도로 줄을 나눈다.
  static bool isYearly(String typeId) =>
      typeId == birthday || typeId == holiday;

  /// 누구의 것도 아닌 행사.
  static bool isOwnerless(String typeId) => typeId == holiday;
}

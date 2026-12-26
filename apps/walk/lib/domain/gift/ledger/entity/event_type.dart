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
  final bool isBuiltin;
  @override
  final int sortOrder;

  const EventType({
    required this.id,
    required this.name,
    this.isBuiltin = false,
    required this.sortOrder,
  });
}

/// 처음부터 있는 행사 유형. 해마다 오는지, 주인이 없는지는 이름이 아니라 이 id 로 안다.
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

  /// 비교할 때 연도로 줄을 나눈다.
  static bool isYearly(String typeId) =>
      typeId == birthday || typeId == holiday;

  /// 누구의 것도 아닌 행사.
  static bool isOwnerless(String typeId) => typeId == holiday;
}

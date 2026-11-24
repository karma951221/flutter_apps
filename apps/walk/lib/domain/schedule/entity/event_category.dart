import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_category.freezed.dart';

/// 기본 분류("내 일정")의 id. 지울 수 없다.
const kDefaultCategoryId = 'default';

/// 분류 이름의 글자 제한.
const kCategoryNameMax = 20;

/// 일정 분류. [color] 는 미리 정한 8색의 번호(0~7).
@freezed
class EventCategory with _$EventCategory {
  @override
  final String id;
  @override
  final String name;
  @override
  final int color;
  @override
  final bool visible;
  @override
  final int sort;
  @override
  final bool isDefault;

  const EventCategory({
    required this.id,
    required this.name,
    required this.color,
    required this.visible,
    required this.sort,
    required this.isDefault,
  });

  /// 기본 분류는 지울 수 없다.
  bool get deletable => !isDefault && id != kDefaultCategoryId;
}

/// 분류를 id 로 찾는다.
extension EventCategoryLookup on Map<String, EventCategory> {
  /// 없어진 분류의 일정은 기본 분류로 본다(스펙 §11).
  EventCategory of(String id) =>
      this[id] ?? this[kDefaultCategoryId] ?? _fallback;
}

const _fallback = EventCategory(
  id: kDefaultCategoryId,
  name: '',
  color: 0,
  visible: true,
  sort: 0,
  isDefault: true,
);

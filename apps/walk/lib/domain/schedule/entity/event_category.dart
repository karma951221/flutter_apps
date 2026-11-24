import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_category.freezed.dart';

/// 기본 분류("내 일정")의 id. 지울 수 없다.
const kDefaultCategoryId = 'default';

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
}

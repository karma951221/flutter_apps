import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/schedule/entity/event_category.dart';

part 'categories_state.freezed.dart';

/// 분류 관리 화면의 상태.
@freezed
class CategoriesState with _$CategoriesState {
  @override
  final List<EventCategory> categories;

  /// 아직 한 번도 읽지 못했다.
  @override
  final bool loading;

  /// 마지막 읽기가 실패했다.
  @override
  final bool failed;

  const CategoriesState({
    this.categories = const [],
    this.loading = true,
    this.failed = false,
  });
}

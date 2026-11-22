import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_search_query.freezed.dart';

/// 모닥 찾기 조건(groups 결정 7). 비어 있는 조건은 걸지 않는다.
@freezed
class GroupSearchQuery with _$GroupSearchQuery {
  /// 관심사 slug — 정확히 같은 것만.
  @override
  final String? interestSlug;

  /// 동네 — 일부만 맞아도 된다(`ilike '%…%'`).
  @override
  final String? region;

  /// 이름 — 일부만 맞아도 된다.
  @override
  final String? keyword;

  const GroupSearchQuery({this.interestSlug, this.region, this.keyword});
}

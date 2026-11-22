import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'created_group.freezed.dart';

/// 모닥 만들기 결과. 모닥은 만들어졌지만 대표사진을 붙이지 못했으면 [coverFailure] 가 있다 —
/// 모닥 id 는 만든 뒤에야 알 수 있어(Storage 경로 `{group_id}/…`) 만들기 → 올리기 → 고치기
/// 순서라, 사진 실패로 이미 만든 모닥을 되돌리지 않는다.
@freezed
class CreatedGroup with _$CreatedGroup {
  @override
  final String groupId;
  @override
  final Failure? coverFailure;

  const CreatedGroup({required this.groupId, this.coverFailure});
}

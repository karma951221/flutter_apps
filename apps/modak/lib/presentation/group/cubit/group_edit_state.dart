import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/group/entity/group.dart';
import '../../../domain/group/entity/group_draft.dart';
import '../../../domain/profile/entity/interest.dart';

part 'group_edit_state.freezed.dart';

enum GroupEditStatus {
  /// 관심사 · (고치기면) 모닥을 읽는 중.
  loading,

  /// 읽기 실패 — 다시 시도.
  loadFailed,

  /// 고치는 중.
  editing,

  /// 저장 중.
  saving,

  /// 저장했다 — [GroupEditState.savedId] 로 화면이 떠난다.
  saved,
}

/// 모닥 만들기 · 고치기 폼. 이름 · 소개 · 동네 글자는 화면의 입력칸이 들고 저장할 때 넘긴다.
@freezed
class GroupEditState with _$GroupEditState {
  @override
  final GroupEditStatus status;
  @override
  final List<Interest> interests;

  /// 고른 관심사 slug(하나).
  @override
  final String? interestSlug;
  @override
  final int memberLimit;

  /// 고치기면 읽어 온 모닥 — 입력칸 처음 값 · 대표사진 경로를 그대로 돌려보낸다.
  @override
  final Group? group;

  /// 읽기 · 저장 실패. 검증 실패의 `field`(name · description · interestSlug · region ·
  /// memberLimit)는 그 입력 아래에 보인다.
  @override
  final Failure? failure;
  @override
  final String? savedId;

  const GroupEditState({
    this.status = GroupEditStatus.loading,
    this.interests = const [],
    this.interestSlug,
    this.memberLimit = GroupDraft.defaultMemberLimit,
    this.group,
    this.failure,
    this.savedId,
  });

  bool get isEdit => group != null;
}

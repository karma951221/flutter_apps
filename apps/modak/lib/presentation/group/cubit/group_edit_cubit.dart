import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/group/entity/group.dart';
import '../../../domain/group/entity/group_draft.dart';
import '../../../domain/group/policy/group_input_policy.dart';
import '../../../domain/group/usecase/group_use_case.dart';
import 'group_edit_state.dart';

/// 모닥 만들기 · 고치기 — [GroupInputPolicy] 로 먼저 확인한 뒤 저장한다. 고치기는 대표사진
/// 경로를 바꾸지 않고 그대로 넘긴다(사진 올리기는 3단계).
@injectable
class GroupEditCubit extends Cubit<GroupEditState> {
  GroupEditCubit(this._groups, this._auth) : super(const GroupEditState());

  final GroupUseCase _groups;
  final AuthUseCase _auth;

  /// [groupId] 가 null 이면 만들기.
  Future<void> load(String? groupId) async {
    emit(state.copyWith(status: GroupEditStatus.loading, failure: null));
    final (interests, group) = await (
      _auth.interests(),
      groupId == null
          ? Future<Result<Group?>>.value(const Ok(null))
          : _groups.fetch(groupId),
    ).wait;
    if (isClosed) return;
    switch ((interests, group)) {
      case (Ok(value: final list), Ok(value: final existing)):
        emit(
          GroupEditState(
            status: GroupEditStatus.editing,
            interests: list,
            group: existing,
            interestSlug: existing?.interestSlug,
            memberLimit: existing?.memberLimit ?? GroupDraft.defaultMemberLimit,
          ),
        );
      case (Err(:final failure), _) || (_, Err(:final failure)):
        emit(
          state.copyWith(status: GroupEditStatus.loadFailed, failure: failure),
        );
    }
  }

  /// 관심사 칩(하나만). 같은 칩을 다시 눌러도 풀지 않는다 — 관심사는 꼭 있어야 한다.
  void selectInterest(String slug) {
    if (state.status != GroupEditStatus.editing) return;
    emit(state.copyWith(interestSlug: slug, failure: null));
  }

  /// 정원 — 정책 범위 안으로 맞춘다.
  void setMemberLimit(int value) {
    if (state.status != GroupEditStatus.editing) return;
    final clamped = value.clamp(
      GroupInputPolicy.memberLimitMin,
      GroupInputPolicy.memberLimitMax,
    );
    emit(state.copyWith(memberLimit: clamped, failure: null));
  }

  void clearFailure() {
    if (state.failure != null && state.status == GroupEditStatus.editing) {
      emit(state.copyWith(failure: null));
    }
  }

  Future<void> save({
    required String name,
    required String description,
    required String region,
  }) async {
    if (state.status != GroupEditStatus.editing) return;
    final draft = GroupDraft(
      name: name,
      description: description,
      interestSlug: state.interestSlug ?? '',
      region: region,
      memberLimit: state.memberLimit,
    );
    if (GroupInputPolicy.normalize(draft) case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
      return;
    }
    emit(state.copyWith(status: GroupEditStatus.saving, failure: null));
    final result = await _submit(draft);
    if (isClosed) return;
    emit(switch (result) {
      Ok(value: final id) => state.copyWith(
        status: GroupEditStatus.saved,
        savedId: id,
      ),
      Err(:final failure) => state.copyWith(
        status: GroupEditStatus.editing,
        failure: failure,
      ),
    });
  }

  Future<Result<String>> _submit(GroupDraft draft) async {
    final existing = state.group;
    if (existing == null) return _groups.create(draft);
    final result = await _groups.update(
      existing.id,
      draft,
      coverPath: existing.coverPath,
    );
    return switch (result) {
      Ok() => Ok(existing.id),
      Err(:final failure) => Err(failure),
    };
  }
}

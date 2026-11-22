import 'package:core/core.dart';

import '../../../common/entity/image_draft.dart';
import '../../entity/cover_change.dart';
import '../../entity/created_group.dart';
import '../../entity/group_draft.dart';
import '../../policy/group_input_policy.dart';
import '../../repository/group_repository.dart';

/// 모닥 만들기 · 고치기 — [GroupInputPolicy] 로 다듬은 뒤 저장한다. 규칙에 어긋나면
/// 서버에 묻지 않는다.
///
/// 대표사진은 Storage 라 DB 트랜잭션 밖이다. 올리기 → 저장 → 정리 순서로, 저장이 실패하면
/// 방금 올린 파일을, 성공하면 이전 파일을 지운다(트레이더 아바타와 같은 보상 처리).
class SaveGroupScenario {
  const SaveGroupScenario(this._groups);

  final GroupRepository _groups;

  /// 업로드 실패는 원인을 가리지 않고 한 문구로 알린다 — 할 수 있는 일이 "다시 시도" 뿐이다.
  static const coverUploadFailure = Failure.unknown(
    message: '대표사진을 올리지 못했습니다',
    failureCode: FailureCode.groupCoverUploadFailed,
  );

  /// 만들기. [cover] 가 있으면 만든 뒤 올리고 고치기로 붙인다 — 모닥 id 를 만든 뒤에야 안다.
  /// 사진 단계가 실패해도 모닥은 남기고 [CreatedGroup.coverFailure] 로 알린다.
  Future<Result<CreatedGroup>> create(
    GroupDraft draft, {
    ImageDraft? cover,
  }) async {
    final GroupDraft value;
    switch (GroupInputPolicy.normalize(draft)) {
      case Ok(value: final normalized):
        value = normalized;
      case Err(:final failure):
        return Err(failure);
    }
    final String groupId;
    switch (await _groups.create(value)) {
      case Ok(value: final id):
        groupId = id;
      case Err(:final failure):
        return Err(failure);
    }
    if (cover == null) return Ok(CreatedGroup(groupId: groupId));
    final attached = await _replaceCover(groupId, value, cover, previous: null);
    return Ok(
      CreatedGroup(
        groupId: groupId,
        coverFailure: switch (attached) {
          Ok() => null,
          Err(:final failure) => failure,
        },
      ),
    );
  }

  /// 고치기. [coverPath] 는 **지금** 대표사진 경로, [cover] 는 바꿀 방법.
  Future<Result<void>> update(
    String groupId,
    GroupDraft draft, {
    required String? coverPath,
    CoverChange cover = const CoverChange.keep(),
  }) async {
    final GroupDraft value;
    switch (GroupInputPolicy.normalize(draft)) {
      case Ok(value: final normalized):
        value = normalized;
      case Err(:final failure):
        return Err(failure);
    }
    switch (cover) {
      case CoverKeep():
        return _groups.update(groupId, value, coverPath: coverPath);
      case CoverRemove():
        final result = await _groups.update(groupId, value, coverPath: null);
        if (result is Ok<void> && coverPath != null) {
          await _groups.removeCover(coverPath);
        }
        return result;
      case CoverReplace(:final image):
        return _replaceCover(groupId, value, image, previous: coverPath);
    }
  }

  Future<Result<void>> _replaceCover(
    String groupId,
    GroupDraft draft,
    ImageDraft image, {
    required String? previous,
  }) async {
    final String uploaded;
    switch (await _groups.uploadCover(groupId, image)) {
      case Ok(:final value):
        uploaded = value;
      case Err():
        return const Err(coverUploadFailure);
    }
    final result = await _groups.update(groupId, draft, coverPath: uploaded);
    switch (result) {
      case Ok():
        if (previous != null) await _groups.removeCover(previous);
      case Err():
        await _groups.removeCover(uploaded);
    }
    return result;
  }
}

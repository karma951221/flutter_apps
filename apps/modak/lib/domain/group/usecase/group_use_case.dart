import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../common/entity/image_draft.dart';
import '../entity/cover_change.dart';
import '../entity/created_group.dart';
import '../entity/group.dart';
import '../entity/group_draft.dart';
import '../entity/group_member.dart';
import '../entity/group_search_query.dart';
import '../repository/group_repository.dart';
import 'scenario/save_group_scenario.dart';

/// M2 groups facade(아키텍처 규칙 ③).
abstract interface class GroupUseCase {
  /// [cursor] 는 앞 페이지의 `nextCursor`.
  Future<Result<CursorPage<Group>>> search(
    GroupSearchQuery query, {
    String? cursor,
  });

  Future<Result<List<Group>>> myGroups();

  Future<Result<Group>> fetch(String groupId);

  /// [cover] 가 있으면 만든 뒤 올려 붙인다. 사진만 실패하면 [CreatedGroup.coverFailure].
  Future<Result<CreatedGroup>> create(GroupDraft draft, {ImageDraft? cover});

  /// [coverPath] 는 지금 대표사진 경로. [cover] 로 그대로 두기 · 지우기 · 바꾸기를 고른다.
  Future<Result<void>> update(
    String groupId,
    GroupDraft draft, {
    required String? coverPath,
    CoverChange cover = const CoverChange.keep(),
  });

  Future<Result<void>> close(String groupId);

  Future<Result<void>> join(String groupId);

  Future<Result<void>> leave(String groupId);

  Future<Result<void>> kick(String groupId, String userId);

  Future<Result<List<GroupMember>>> members(String groupId);
}

@LazySingleton(as: GroupUseCase)
class DefaultGroupUseCase implements GroupUseCase {
  DefaultGroupUseCase(this._groups);

  final GroupRepository _groups;

  /// 찾기 한 페이지(groups 결정 7).
  static const pageSize = 20;

  @override
  Future<Result<CursorPage<Group>>> search(
    GroupSearchQuery query, {
    String? cursor,
  }) => _groups.search(query, cursor: cursor, limit: pageSize);

  @override
  Future<Result<List<Group>>> myGroups() => _groups.myGroups();

  @override
  Future<Result<Group>> fetch(String groupId) => _groups.fetch(groupId);

  @override
  Future<Result<CreatedGroup>> create(GroupDraft draft, {ImageDraft? cover}) =>
      SaveGroupScenario(_groups).create(draft, cover: cover);

  @override
  Future<Result<void>> update(
    String groupId,
    GroupDraft draft, {
    required String? coverPath,
    CoverChange cover = const CoverChange.keep(),
  }) => SaveGroupScenario(
    _groups,
  ).update(groupId, draft, coverPath: coverPath, cover: cover);

  @override
  Future<Result<void>> close(String groupId) => _groups.close(groupId);

  @override
  Future<Result<void>> join(String groupId) => _groups.join(groupId);

  @override
  Future<Result<void>> leave(String groupId) => _groups.leave(groupId);

  @override
  Future<Result<void>> kick(String groupId, String userId) =>
      _groups.kick(groupId, userId);

  @override
  Future<Result<List<GroupMember>>> members(String groupId) =>
      _groups.members(groupId);
}

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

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

  Future<Result<String>> create(GroupDraft draft);

  Future<Result<void>> update(
    String groupId,
    GroupDraft draft, {
    required String? coverPath,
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
  Future<Result<String>> create(GroupDraft draft) =>
      SaveGroupScenario(_groups).create(draft);

  @override
  Future<Result<void>> update(
    String groupId,
    GroupDraft draft, {
    required String? coverPath,
  }) => SaveGroupScenario(_groups).update(groupId, draft, coverPath: coverPath);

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

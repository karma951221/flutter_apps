import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../domain/common/entity/image_draft.dart';
import '../../domain/group/entity/group.dart';
import '../../domain/group/entity/group_draft.dart';
import '../../domain/group/entity/group_member.dart';
import '../../domain/group/entity/group_role.dart';
import '../../domain/group/entity/group_search_query.dart';
import '../../domain/group/repository/group_repository.dart';
import '../common/keyset_cursor.dart';
import '../common/modak_error_handler.dart';
import '../common/object_name.dart';
import '../common/row_reader.dart';
import 'supabase_group_gateway.dart';

/// [GroupRepository] 의 Supabase 구현 — 읽기는 보기, 쓰기는 모두 RPC(groups plan).
@LazySingleton(as: GroupRepository)
class SupabaseGroupRepository
    with ModakErrorHandler
    implements GroupRepository {
  SupabaseGroupRepository(this._gateway);

  final SupabaseGroupGateway _gateway;

  static const _notFound = Failure.notFound(
    message: '모닥을 찾을 수 없습니다',
    failureCode: FailureCode.targetNotFound,
  );

  @override
  Future<Result<CursorPage<Group>>> search(
    GroupSearchQuery query, {
    String? cursor,
    int limit = 20,
  }) => guard(() async {
    final rows = await _gateway.searchGroups(
      interestSlug: _blankToNull(query.interestSlug),
      region: _blankToNull(query.region),
      keyword: _blankToNull(query.keyword),
      limit: limit + 1,
      before: KeysetCursor.decode(cursor),
    );
    return KeysetCursor.page(
      rows,
      limit: limit,
      map: _toGroup,
      cursorOf: (group) => KeysetCursor(at: group.createdAt, id: group.id),
    );
  });

  @override
  Future<Result<List<Group>>> myGroups() => guard(() async {
    final rows = await _gateway.fetchMyGroups();
    return rows.map(_toGroup).toList();
  });

  @override
  Future<Result<Group>> fetch(String groupId) => guard(() async {
    final row = await _gateway.fetchGroup(groupId);
    if (row == null) throw _notFound;
    return _toGroup(row);
  });

  @override
  Future<Result<String>> create(GroupDraft draft) => guard(() async {
    final id = await _gateway.rpc('modak_create_group', {
      'p_name': draft.name,
      'p_description': draft.description,
      'p_interest_slug': draft.interestSlug,
      'p_region': draft.region,
      'p_member_limit': draft.memberLimit,
    });
    return id as String;
  });

  @override
  Future<Result<void>> update(
    String groupId,
    GroupDraft draft, {
    required String? coverPath,
  }) => guard(
    () => _gateway.rpc('modak_update_group', {
      'p_group_id': groupId,
      'p_name': draft.name,
      'p_description': draft.description,
      'p_interest_slug': draft.interestSlug,
      'p_region': draft.region,
      'p_member_limit': draft.memberLimit,
      'p_cover_path': coverPath,
    }),
  );

  @override
  Future<Result<void>> close(String groupId) =>
      guard(() => _gateway.rpc('modak_close_group', {'p_group_id': groupId}));

  @override
  Future<Result<String>> uploadCover(String groupId, ImageDraft image) =>
      guard(() async {
        final path = '$groupId/${ObjectName.random(image.extension)}';
        await _gateway.uploadCover(
          path,
          image.bytes,
          contentType: image.contentType,
        );
        return path;
      });

  @override
  Future<void> removeCover(String path) async {
    try {
      await _gateway.removeCovers([path]);
    } catch (error) {
      // best-effort — 남은 파일은 어떤 모닥에도 이어지지 않아 보이지 않는다.
      debugPrint('[modak] 대표사진 $path 지우기 실패: $error');
    }
  }

  @override
  Future<Result<void>> join(String groupId) =>
      guard(() => _gateway.rpc('modak_join_group', {'p_group_id': groupId}));

  @override
  Future<Result<void>> leave(String groupId) =>
      guard(() => _gateway.rpc('modak_leave_group', {'p_group_id': groupId}));

  @override
  Future<Result<void>> kick(String groupId, String userId) => guard(
    () => _gateway.rpc('modak_kick_member', {
      'p_group_id': groupId,
      'p_user_id': userId,
    }),
  );

  @override
  Future<Result<List<GroupMember>>> members(String groupId) => guard(() async {
    final rows = await _gateway.fetchMembers(groupId);
    final members = [for (final row in rows) ?_toMember(row)];
    // 모닥지기가 먼저 — 정렬은 안정적이라 나머지는 들어온 순 그대로다.
    members.sort(
      (a, b) => (a.role == GroupRole.owner ? 0 : 1).compareTo(
        b.role == GroupRole.owner ? 0 : 1,
      ),
    );
    return members;
  });

  Group _toGroup(Map<String, dynamic> row) {
    final coverPath = row.strOrNull('cover_path');
    return Group(
      id: row.str('id'),
      name: row.str('name'),
      description: row.strOrNull('description'),
      interestSlug: row.str('interest_slug'),
      interestLabel:
          row.strOrNull('interest_label') ?? row.str('interest_slug'),
      region: row.str('region'),
      coverPath: coverPath,
      coverUrl: coverPath == null ? null : _gateway.coverUrl(coverPath),
      memberLimit: row.integer('member_limit'),
      memberCount: row.intOrNull('member_count') ?? 0,
      isMember: row.flag('is_member'),
      myRole: GroupRole.fromWire(row.strOrNull('my_role')),
      ownerNickname: row.strOrNull('owner_nickname'),
      isClosed: row['deleted_at'] != null,
      createdAt: row.time('created_at'),
    );
  }

  /// 모르는 역할의 행은 뺀다 — 한 행 때문에 목록 전체가 실패하지 않게.
  static GroupMember? _toMember(Map<String, dynamic> row) {
    final role = GroupRole.fromWire(row.strOrNull('role'));
    if (role == null) return null;
    return GroupMember(
      userId: row.str('user_id'),
      nickname: row.strOrNull('nickname') ?? '',
      avatarUrl: row.strOrNull('avatar_url'),
      role: role,
      joinedAt: row.time('joined_at'),
      blockedByMe: row.flag('blocked_by_me'),
    );
  }

  static String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

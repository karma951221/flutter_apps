import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../common/keyset_cursor.dart';

/// 모닥의 Supabase 경계. [SupabaseGroupRepository] 는 이 계약만 알아 모의 객체로 바꿔
/// 시험할 수 있다. Supabase 예외는 그대로 던진다 — 변환은 저장소의 몫이다.
abstract interface class SupabaseGroupGateway {
  /// `modak_groups_with_stats` 에서 찾기 — 닫힌 모닥 · 모닥지기 없는 모닥은 빼고
  /// `(created_at desc, id desc)` 로 [limit] 개. 빈 조건은 걸지 않는다.
  Future<List<Map<String, dynamic>>> searchGroups({
    String? interestSlug,
    String? region,
    String? keyword,
    required int limit,
    KeysetCursor? before,
  });

  /// 내가 멤버인 모닥(닫힌 것 포함), 최신순.
  Future<List<Map<String, dynamic>>> fetchMyGroups();

  /// 한 모닥. 없거나 볼 수 없으면 null.
  Future<Map<String, dynamic>?> fetchGroup(String groupId);

  /// `modak_members_with_profile` 에서 한 모닥의 멤버, 들어온 순.
  Future<List<Map<String, dynamic>>> fetchMembers(String groupId);

  /// 모닥 RPC([function] 은 `modak_*`). 반환값을 그대로 돌려준다.
  Future<Object?> rpc(String function, Map<String, dynamic> params);

  /// `modak-group-covers` 버킷의 공개 URL.
  String coverUrl(String path);

  /// `modak-group-covers` 의 [path] 에 올린다(덮어쓰지 않는다).
  Future<void> uploadCover(
    String path,
    Uint8List bytes, {
    required String contentType,
  });

  /// `modak-group-covers` 에서 지운다.
  Future<void> removeCovers(List<String> paths);
}

/// 읽기는 요청마다 `retry(enabled: false)` — pawlog `SupabaseClientCommunityGateway` 와 같은 이유.
class SupabaseClientGroupGateway implements SupabaseGroupGateway {
  SupabaseClientGroupGateway(this._client);

  final SupabaseClient _client;

  static const _view = 'modak_groups_with_stats';
  static const _members = 'modak_members_with_profile';
  static const coverBucket = 'modak-group-covers';

  @override
  Future<List<Map<String, dynamic>>> searchGroups({
    String? interestSlug,
    String? region,
    String? keyword,
    required int limit,
    KeysetCursor? before,
  }) {
    var request = _client
        .from(_view)
        .select()
        .isFilter('deleted_at', null)
        .not('owner_id', 'is', null);
    if (interestSlug != null) {
      request = request.eq('interest_slug', interestSlug);
    }
    if (region != null) {
      request = request.ilike('region', '%${LikePattern.escape(region)}%');
    }
    if (keyword != null) {
      request = request.ilike('name', '%${LikePattern.escape(keyword)}%');
    }
    if (before != null) {
      request = request.or(before.olderThanFilter('created_at'));
    }
    return request
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(limit)
        .retry(enabled: false);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchMyGroups() => _client
      .from(_view)
      .select()
      .eq('is_member', true)
      .order('created_at', ascending: false)
      .order('id', ascending: false)
      .retry(enabled: false);

  @override
  Future<Map<String, dynamic>?> fetchGroup(String groupId) => _client
      .from(_view)
      .select()
      .eq('id', groupId)
      .maybeSingle()
      .retry(enabled: false);

  @override
  Future<List<Map<String, dynamic>>> fetchMembers(String groupId) => _client
      .from(_members)
      .select()
      .eq('group_id', groupId)
      .order('joined_at')
      .retry(enabled: false);

  @override
  Future<Object?> rpc(String function, Map<String, dynamic> params) =>
      _client.rpc<Object?>(function, params: params);

  @override
  String coverUrl(String path) =>
      _client.storage.from(coverBucket).getPublicUrl(path);

  @override
  Future<void> uploadCover(
    String path,
    Uint8List bytes, {
    required String contentType,
  }) => _client.storage
      .from(coverBucket)
      .uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: contentType, upsert: false),
      );

  @override
  Future<void> removeCovers(List<String> paths) =>
      _client.storage.from(coverBucket).remove(paths);
}

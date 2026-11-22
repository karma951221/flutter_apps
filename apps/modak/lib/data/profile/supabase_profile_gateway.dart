import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// 내 정보 · 관심사의 Supabase 경계. Supabase 예외는 그대로 던진다.
abstract interface class SupabaseProfileGateway {
  String? get currentUserId;

  /// 공용 `profiles` 의 `id, nickname, avatar_url`. 없으면 null.
  Future<Map<String, dynamic>?> fetchProfile(String userId);

  /// `modak_profiles` 의 `bio, region, interests, age_confirmed_at`. 없으면 null.
  Future<Map<String, dynamic>?> fetchModakProfile(String userId);

  /// `modak_upsert_profile` RPC.
  Future<void> upsertProfile(Map<String, dynamic> params);

  /// `modak_interests` 를 `sort` 순으로.
  Future<List<Map<String, dynamic>>> fetchInterests();

  /// 공용 `avatars` 버킷의 [path] 에 올리고 공개 URL 을 돌려준다(덮어쓰지 않는다).
  Future<String> uploadAvatar(
    String path,
    Uint8List bytes, {
    required String contentType,
  });

  /// 공용 `profiles.avatar_url`(내 행만 — `profiles_update_own`).
  Future<void> updateAvatarUrl(String userId, String? url);

  /// `avatars` 에서 지운다.
  Future<void> removeAvatars(List<String> paths);
}

class SupabaseClientProfileGateway implements SupabaseProfileGateway {
  SupabaseClientProfileGateway(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<Map<String, dynamic>?> fetchProfile(String userId) => _client
      .from('profiles')
      .select('id, nickname, avatar_url')
      .eq('id', userId)
      .maybeSingle()
      .retry(enabled: false);

  @override
  Future<Map<String, dynamic>?> fetchModakProfile(String userId) => _client
      .from('modak_profiles')
      .select('bio, region, interests, age_confirmed_at')
      .eq('user_id', userId)
      .maybeSingle()
      .retry(enabled: false);

  @override
  Future<void> upsertProfile(Map<String, dynamic> params) =>
      _client.rpc<void>('modak_upsert_profile', params: params);

  static const avatarBucket = 'avatars';

  @override
  Future<String> uploadAvatar(
    String path,
    Uint8List bytes, {
    required String contentType,
  }) async {
    final bucket = _client.storage.from(avatarBucket);
    await bucket.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: false),
    );
    return bucket.getPublicUrl(path);
  }

  @override
  Future<void> updateAvatarUrl(String userId, String? url) =>
      _client.from('profiles').update({'avatar_url': url}).eq('id', userId);

  @override
  Future<void> removeAvatars(List<String> paths) =>
      _client.storage.from(avatarBucket).remove(paths);

  @override
  Future<List<Map<String, dynamic>>> fetchInterests() => _client
      .from('modak_interests')
      .select('slug, label')
      .order('sort')
      .retry(enabled: false);
}

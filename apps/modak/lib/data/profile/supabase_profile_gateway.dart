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

  @override
  Future<List<Map<String, dynamic>>> fetchInterests() => _client
      .from('modak_interests')
      .select('slug, label')
      .order('sort')
      .retry(enabled: false);
}

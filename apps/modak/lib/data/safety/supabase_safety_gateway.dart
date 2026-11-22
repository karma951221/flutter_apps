import 'package:supabase_flutter/supabase_flutter.dart';

/// 신고 · 차단의 Supabase 경계. Supabase 예외는 그대로 던진다.
abstract interface class SupabaseSafetyGateway {
  String? get currentUserId;

  /// `modak_reports` 에 `(target_type, target_id, reason, detail)` 만 넣는다(열 GRANT).
  Future<void> insertReport(Map<String, dynamic> row);

  /// `blocks` 에 `blocked_id` 만 넣는다 — `blocker_id` 는 서버 default(트레이더와 같은 표).
  Future<void> insertBlock(String blockedId);

  Future<void> deleteBlock({
    required String blockerId,
    required String blockedId,
  });

  /// 내가 차단한 사람 id.
  Future<List<String>> fetchBlockedIds(String blockerId);
}

class SupabaseClientSafetyGateway implements SupabaseSafetyGateway {
  SupabaseClientSafetyGateway(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<void> insertReport(Map<String, dynamic> row) async {
    await _client.from('modak_reports').insert(row);
  }

  @override
  Future<void> insertBlock(String blockedId) async {
    await _client.from('blocks').insert({'blocked_id': blockedId});
  }

  @override
  Future<void> deleteBlock({
    required String blockerId,
    required String blockedId,
  }) async {
    await _client
        .from('blocks')
        .delete()
        .eq('blocker_id', blockerId)
        .eq('blocked_id', blockedId);
  }

  @override
  Future<List<String>> fetchBlockedIds(String blockerId) async {
    final rows = await _client
        .from('blocks')
        .select('blocked_id')
        .eq('blocker_id', blockerId)
        .retry(enabled: false);
    return [for (final row in rows) row['blocked_id'] as String];
  }
}

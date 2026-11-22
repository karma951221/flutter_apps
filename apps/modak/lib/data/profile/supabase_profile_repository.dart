import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/profile/entity/interest.dart';
import '../../domain/profile/entity/modak_profile.dart';
import '../../domain/profile/entity/profile_draft.dart';
import '../../domain/profile/repository/profile_repository.dart';
import '../common/modak_error_handler.dart';
import '../common/row_reader.dart';
import 'supabase_profile_gateway.dart';

/// [ProfileRepository] 의 Supabase 구현 — `profiles` 와 `modak_profiles` 를 따로 읽어 합친다.
@LazySingleton(as: ProfileRepository)
class SupabaseProfileRepository
    with ModakErrorHandler
    implements ProfileRepository {
  SupabaseProfileRepository(this._gateway);

  final SupabaseProfileGateway _gateway;

  static const _notFound = Failure.notFound(
    message: '사용자를 찾을 수 없습니다',
    failureCode: FailureCode.targetNotFound,
  );

  @override
  Future<Result<ModakProfile?>> fetchMine() => guard(() async {
    final userId = _gateway.currentUserId;
    if (userId == null) return null;
    return _load(userId);
  });

  @override
  Future<Result<ModakProfile>> fetch(String userId) =>
      guard(() => _load(userId));

  Future<ModakProfile> _load(String userId) async {
    // Future.wait 는 첫 오류를 그대로 던진다(레코드 `.wait` 는 ParallelWaitError 로 감싸
    // 오류 변환이 뭉개진다).
    final rows = await Future.wait([
      _gateway.fetchProfile(userId),
      _gateway.fetchModakProfile(userId),
    ]);
    final profile = rows[0];
    final modak = rows[1];
    if (profile == null) throw _notFound;
    return ModakProfile(
      userId: userId,
      nickname: profile.strOrNull('nickname') ?? '',
      avatarUrl: profile.strOrNull('avatar_url'),
      bio: modak?.strOrNull('bio'),
      region: modak?.strOrNull('region'),
      interests: modak?.strings('interests') ?? const [],
      ageConfirmed: modak?['age_confirmed_at'] != null,
    );
  }

  @override
  Future<Result<void>> save(ProfileDraft draft) => guard(
    () => _gateway.upsertProfile({
      'p_bio': draft.bio,
      'p_region': draft.region,
      'p_interests': draft.interests,
      'p_age_confirmed': draft.ageConfirmed,
    }),
  );

  @override
  Future<Result<List<Interest>>> interests() => guard(() async {
    final rows = await _gateway.fetchInterests();
    return [
      for (final row in rows)
        Interest(slug: row.str('slug'), label: row.str('label')),
    ];
  });
}

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../domain/common/entity/image_draft.dart';
import '../../domain/profile/entity/interest.dart';
import '../../domain/profile/entity/modak_profile.dart';
import '../../domain/profile/entity/profile_draft.dart';
import '../../domain/profile/repository/profile_repository.dart';
import '../common/modak_error_handler.dart';
import '../common/object_name.dart';
import '../common/row_reader.dart';
import 'supabase_profile_gateway.dart';

/// [ProfileRepository] 의 Supabase 구현 — `profiles` 와 `modak_profiles` 를 따로 읽어 합친다.
@LazySingleton(as: ProfileRepository)
class SupabaseProfileRepository
    with ModakErrorHandler
    implements ProfileRepository {
  SupabaseProfileRepository(this._gateway);

  final SupabaseProfileGateway _gateway;

  static const _signedOut = Failure.auth(
    message: '로그인이 필요합니다',
    code: 'not_authenticated',
    failureCode: FailureCode.authenticationRequired,
  );

  /// 공개 URL 에서 경로를 뽑을 때 보는 버킷 이름(게이트웨이와 같다).
  static const _avatarBucket = SupabaseClientProfileGateway.avatarBucket;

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
  Future<Result<String>> uploadAvatar(ImageDraft image) => guard(() async {
    final userId = _gateway.currentUserId;
    if (userId == null) throw _signedOut;
    // 첫 조각이 내 id 여야 Storage 정책(`avatars_insert_own`)을 지난다.
    return _gateway.uploadAvatar(
      '$userId/${ObjectName.random(image.extension)}',
      image.bytes,
      contentType: image.contentType,
    );
  });

  @override
  Future<Result<void>> setAvatar(String? url) => guard(() async {
    final userId = _gateway.currentUserId;
    if (userId == null) throw _signedOut;
    return _gateway.updateAvatarUrl(userId, url);
  });

  @override
  Future<void> removeAvatar(String publicUrl) async {
    final path = ImageStorage.objectPathFromPublicUrl(
      bucket: _avatarBucket,
      publicUrl: publicUrl,
    );
    // 우리가 올린 적 없는 URL(다른 버킷 · 외부)은 건드리지 않는다.
    if (path == null) return;
    try {
      await _gateway.removeAvatars([path]);
    } catch (error) {
      debugPrint('[modak] 프로필 사진 $path 지우기 실패: $error');
    }
  }

  @override
  Future<Result<List<Interest>>> interests() => guard(() async {
    final rows = await _gateway.fetchInterests();
    return [
      for (final row in rows)
        Interest(slug: row.str('slug'), label: row.str('label')),
    ];
  });
}

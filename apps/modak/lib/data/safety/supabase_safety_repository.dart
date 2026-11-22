import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../domain/safety/entity/report_reason.dart';
import '../../domain/safety/entity/report_target.dart';
import '../../domain/safety/repository/safety_repository.dart';
import '../common/modak_error_handler.dart';
import 'supabase_safety_gateway.dart';

/// [SafetyRepository] 의 Supabase 구현. 결과를 바꾸지 않는 실패는 Ok 로 삼킨다 — 이미 한
/// 신고(23505, safety 결정 3) · 이미 한 차단(`blocks_pkey`). 화면은 "그 상태가 되었는가"만 알면 된다.
@LazySingleton(as: SafetyRepository)
class SupabaseSafetyRepository
    with ModakErrorHandler
    implements SafetyRepository {
  SupabaseSafetyRepository(this._gateway);

  final SupabaseSafetyGateway _gateway;

  static const _signInRequired = Failure.auth(
    message: '로그인이 필요합니다',
    code: 'sign_in_required',
    failureCode: FailureCode.authenticationRequired,
  );

  @override
  Future<Result<void>> report(
    ReportTarget target,
    ReportReason reason, {
    String? detail,
  }) async {
    final (type, id) = switch (target) {
      ReportGroup(:final id) => ('group', id),
      ReportMessage(:final id) => ('message', id),
      ReportUser(:final id) => ('user', id),
      ReportEvent(:final id) => ('event', id),
    };
    final result = await guard(
      () => _gateway.insertReport({
        'target_type': type,
        'target_id': id,
        'reason': reason.wire,
        'detail': detail,
      }),
    );
    // 유일 제약 이름에 `reports_once` 가 들어가면 core 매퍼가 reportAlreadySubmitted 로 바꾼다.
    return switch (result) {
      Err(
        failure: Failure(
          failureCode: FailureCode.duplicateValue ||
              FailureCode.reportAlreadySubmitted,
        ),
      ) =>
        const Ok(null),
      _ => result,
    };
  }

  @override
  Future<Result<void>> block(String userId) async {
    final result = await guard(() => _gateway.insertBlock(userId));
    return switch (result) {
      Err(
        failure: Failure(
          failureCode: FailureCode.blockAlreadyExists ||
              FailureCode.duplicateValue,
        ),
      ) =>
        const Ok(null),
      _ => result,
    };
  }

  @override
  Future<Result<void>> unblock(String userId) async {
    final me = _gateway.currentUserId;
    if (me == null) return const Err(_signInRequired);
    return guard(() => _gateway.deleteBlock(blockerId: me, blockedId: userId));
  }

  @override
  Future<Result<Set<String>>> blockedUserIds() async {
    final me = _gateway.currentUserId;
    if (me == null) return const Ok({});
    return guard(() async => (await _gateway.fetchBlockedIds(me)).toSet());
  }
}
